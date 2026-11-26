import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/screens/main/map/campus_map_building_labels.dart';
import 'package:tattoo/screens/main/map/campus_map_campus_layer.dart';
import 'package:tattoo/screens/main/map/campus_map_facilities.dart';
import 'package:tattoo/screens/main/map/campus_map_room_labels.dart';
import 'package:tattoo/screens/main/map/campus_map_space_style.dart';
import 'package:tattoo/screens/main/map/campus_map_tile_provider.dart';
import 'package:tattoo/utils/launch_url.dart';

typedef CampusMapFacilityPin = ({
  List<CampusMapPolygon> polygons,
  String label,
  int count,
  IconData icon,
  VoidCallback onTap,
});

/// Renders campus outlines and the currently selected building-floor only.
///
/// The renderer owns projection, polygon hit testing, viewport culling, and
/// zoom-dependent tile loading. Selection and data fetching belong to the screen.
class CampusMapViewport extends StatefulWidget {
  /// Creates a map with optional [tileProvider] injection for widget tests.
  const CampusMapViewport({
    super.key,
    required this.controller,
    required this.buildings,
    required this.rooms,
    required this.selectedBuildingCode,
    required this.selectedRoomId,
    required this.onBuildingSelected,
    required this.onRoomSelected,
    this.onSelectedRoomLongPress,
    required this.onReady,
    required this.onBackgroundTap,
    required this.onUserCameraChanged,
    this.tileProvider,
    this.campuses = const [],
    this.focusedCampusCode,
    this.campusFocusRequest = 0,
    this.facilityRoomIds = const {},
    this.facilityPins = const [],
    this.facilityCategory,
  });

  final MapController controller;
  final List<CampusMapBuilding> buildings;
  final List<CampusMapCampus> campuses;
  final String? focusedCampusCode;
  final int campusFocusRequest;
  final List<CampusMapRoom> rooms;
  final String? selectedBuildingCode;
  final String? selectedRoomId;
  final Set<String> facilityRoomIds;
  final List<CampusMapFacilityPin> facilityPins;
  final CampusMapFacilityCategory? facilityCategory;
  final ValueChanged<CampusMapBuilding> onBuildingSelected;
  final ValueChanged<CampusMapRoom> onRoomSelected;
  final ValueChanged<CampusMapRoom>? onSelectedRoomLongPress;
  final VoidCallback onReady;
  final VoidCallback onBackgroundTap;
  final ValueChanged<MapCamera> onUserCameraChanged;
  final TileProvider? tileProvider;

  @override
  State<CampusMapViewport> createState() => _CampusMapViewportState();
}

class _CampusMapViewportState extends State<CampusMapViewport> {
  final LayerHitNotifier<CampusMapBuilding> _buildingHits = ValueNotifier(null);
  final LayerHitNotifier<CampusMapRoom> _roomHits = ValueNotifier(null);
  late final TileProvider _tiles =
      widget.tileProvider ?? CampusMapTileProvider();

  @override
  void dispose() {
    _buildingHits.dispose();
    _roomHits.dispose();
    // TileLayer owns and disposes its TileProvider.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final facilityColors = widget.facilityCategory?.colors(colors.brightness);
    return FlutterMap(
      mapController: widget.controller,
      options: MapOptions(
        initialCenter: const LatLng(25.0436, 121.5350),
        initialZoom: 17.5,
        minZoom: 12,
        maxZoom: 22,
        backgroundColor: colors.surfaceContainer,
        interactionOptions: const InteractionOptions(
          enableMultiFingerGestureRace: true,
          rotationThreshold: 12,
          pinchZoomThreshold: 0.15,
        ),
        onMapReady: widget.onReady,
        // Polygon gesture detectors consume building and room taps first.
        onTap: (_, _) => widget.onBackgroundTap(),
        onPositionChanged: (camera, hasGesture) {
          if (hasGesture) widget.onUserCameraChanged(camera);
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'club.ntut.tattoo',
          maxNativeZoom: 19,
          panBuffer: 0,
          tileProvider: _tiles,
        ),
        GestureDetector(
          onTap: () {
            if (_buildingHits.value?.hitValues.firstOrNull
                case final building?) {
              widget.onBuildingSelected(building);
            }
          },
          child: PolygonLayer<CampusMapBuilding>(
            hitNotifier: _buildingHits,
            polygons: [
              for (final building in widget.buildings)
                for (final polygon in building.polygons)
                  _polygon(
                    polygon,
                    hitValue: building,
                    fill: building.code == widget.selectedBuildingCode
                        ? colors.primaryContainer
                        : colors.surfaceContainerHighest,
                    border: building.code == widget.selectedBuildingCode
                        ? colors.primary
                        : colors.outline,
                  ),
            ],
          ),
        ),
        CampusMapCampusLayer(
          campuses: widget.campuses,
          focusedCampusCode: widget.focusedCampusCode,
          campusFocusRequest: widget.campusFocusRequest,
          buildingLabels: CampusMapBuildingLabels(
            buildings: widget.buildings,
            selectedBuildingCode: widget.selectedBuildingCode,
          ),
        ),
        GestureDetector(
          onTap: () {
            if (_roomHits.value?.hitValues.firstOrNull case final room?) {
              widget.onRoomSelected(room);
            }
          },
          onLongPress: widget.onSelectedRoomLongPress == null
              ? null
              : () {
                  if (_roomHits.value?.hitValues.firstOrNull case final room?
                      when room.id == widget.selectedRoomId) {
                    widget.onSelectedRoomLongPress?.call(room);
                  }
                },
          child: PolygonLayer<CampusMapRoom>(
            hitNotifier: _roomHits,
            polygons: [
              for (final room in widget.rooms)
                ..._roomPolygons(room, colors, facilityColors),
            ],
          ),
        ),
        CampusMapRoomLabels(
          rooms: widget.rooms,
          selectedRoomId: widget.selectedRoomId,
        ),
        if (widget.facilityPins.isNotEmpty)
          MarkerLayer(
            rotate: true,
            markers: widget.facilityPins
                .map((pin) => _marker(pin, colors, facilityColors))
                .nonNulls
                .toList(),
          ),
      ],
    );
  }

  Iterable<Polygon<CampusMapRoom>> _roomPolygons(
    CampusMapRoom room,
    ColorScheme colors,
    CampusMapFacilityColors? facilityColors,
  ) {
    final selected = room.id == widget.selectedRoomId;
    final facility = widget.facilityRoomIds.contains(room.id)
        ? facilityColors
        : null;
    final fill =
        facility?.roomFill ??
        (selected
            ? colors.tertiaryContainer
            : campusMapSpaceFill(campusMapSpaceKind(room), colors));
    final border =
        facility?.accent ??
        (selected ? colors.tertiary : colors.outlineVariant);
    return room.polygons.map(
      (polygon) => _polygon(
        polygon,
        hitValue: room,
        fill: fill,
        border: border,
        strokeWidth: selected ? 2.5 : 1,
      ),
    );
  }

  Marker? _marker(
    CampusMapFacilityPin pin,
    ColorScheme colors,
    CampusMapFacilityColors? facilityColors,
  ) {
    final points = [
      for (final polygon in pin.polygons) ...polygon.rings.first.map(_point),
    ];
    if (points.isEmpty) return null;
    return Marker(
      point: LatLngBounds.fromPoints(points).center,
      width: 44,
      height: 44,
      child: IconButton.filled(
        tooltip: pin.label,
        onPressed: pin.onTap,
        style: IconButton.styleFrom(
          foregroundColor: facilityColors?.onAccent ?? colors.onSecondary,
          backgroundColor: facilityColors?.accent ?? colors.secondary,
        ),
        icon: Badge.count(
          isLabelVisible: pin.count > 1,
          count: pin.count,
          backgroundColor: facilityColors?.onAccent,
          textColor: facilityColors?.accent,
          child: Icon(pin.icon, size: 20),
        ),
      ),
    );
  }

  Polygon<T> _polygon<T extends Object>(
    CampusMapPolygon polygon, {
    required T hitValue,
    required Color fill,
    required Color border,
    double strokeWidth = 1,
  }) => Polygon<T>(
    points: polygon.rings.first.map(_point).toList(),
    holePointsList: polygon.rings
        .skip(1)
        .map((ring) => ring.map(_point).toList())
        .toList(),
    color: fill,
    borderColor: border,
    borderStrokeWidth: strokeWidth,
    hitValue: hitValue,
  );

  LatLng _point(CampusMapPoint point) =>
      LatLng(point.latitude, point.longitude);
}

/// Tile and data attribution drawn without a backdrop over the map.
class CampusMapAttribution extends StatelessWidget {
  const CampusMapAttribution({super.key});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () =>
        launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')),
    child: Padding(
      padding: const .all(4),
      child: Text(
        '© OpenStreetMap contributors · NTUT',
        style: Theme.of(context).textTheme.labelSmall,
      ),
    ),
  );
}
