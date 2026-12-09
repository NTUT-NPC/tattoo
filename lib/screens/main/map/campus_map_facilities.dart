import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/repositories/campus_map_repository.dart';
import 'package:tattoo/screens/main/map/campus_map_facility.dart';
import 'package:tattoo/screens/main/map/campus_map_facility_locations.dart';
import 'package:tattoo/screens/main/map/campus_map_labels.dart';
import 'package:tattoo/utils/auto_spacing.dart';
import 'package:tattoo/utils/launch_url.dart';

export 'package:tattoo/screens/main/map/campus_map_facility.dart';

typedef CampusMapFacilityColors = ({
  Color accent,
  Color onAccent,
  Color roomFill,
});

// dart format off
enum CampusMapFacilityCategory {
  periodProducts(
    icon: Icons.water_drop_outlined,
    locations: periodProductLocations,
    announcement: 'https://www.google.com/search?q=%E7%94%9F%E7%90%86%E7%94%A8%E5%93%81+site%3Aosa.ntut.edu.tw',
    lightColors: (
      accent: Color(0xFFA32960),
      onAccent: Colors.white,
      roomFill: Color(0xFFF9D5E5),
    ),
    darkColors: (
      accent: Color(0xFFFF9BC3),
      onAccent: Color(0xFF421026),
      roomFill: Color(0xFF57233B),
    ),
  ),
  aed(
    icon: Icons.monitor_heart_outlined,
    locations: aedLocations,
    announcement: 'https://www.google.com/search?q=AED+site%3Aosa.ntut.edu.tw',
    lightColors: (
      accent: Color(0xFFB3261E),
      onAccent: Colors.white,
      roomFill: Color(0xFFF9DEDC),
    ),
    darkColors: (
      accent: Color(0xFFF2B8B5),
      onAccent: Color(0xFF601410),
      roomFill: Color(0xFF8C1D18),
    ),
  );
  // dart format on

  const CampusMapFacilityCategory({
    required this.icon,
    required this.locations,
    required this._announcement,
    required this._lightColors,
    required this._darkColors,
  });

  final IconData icon;
  final List<CampusMapFacility> locations;
  final String _announcement;
  final CampusMapFacilityColors _lightColors;
  final CampusMapFacilityColors _darkColors;

  ({
    String label,
    TextSpan Function({required InlineSpan Function(String) announcement})
    notice,
    String Function({required String building, required int count}) pinGroup,
  })
  get _localizedCopy {
    final facility = t.campusMap.facility;
    return switch (this) {
      .periodProducts => (
        label: facility.periodProducts,
        notice: facility.periodProductsNotice,
        pinGroup: facility.pinGroup,
      ),
      .aed => (
        label: facility.aed,
        notice: facility.aedNotice,
        pinGroup: facility.aedPinGroup,
      ),
    };
  }

  String get label => _localizedCopy.label;

  TextSpan notice(InlineSpan Function(String) announcement) =>
      _localizedCopy.notice(announcement: announcement);

  String pinGroupLabel({required String building, required int count}) =>
      _localizedCopy.pinGroup(building: building, count: count).spaced;

  Uri get announcementUrl => Uri.parse(_announcement);

  CampusMapFacilityColors colors(Brightness brightness) =>
      brightness == .light ? _lightColors : _darkColors;
}

final campusMapFacilityRoomsProvider = FutureProvider.autoDispose
    .family<Map<CampusMapFacility, CampusMapRoom>, CampusMapFacilityCategory>((
      ref,
      category,
    ) async {
      final repository = ref.watch(campusMapRepositoryProvider);
      final locations = category.locations
          .where(
            (location) =>
                location.searchQuery != null || location.roomId != null,
          )
          .toList();
      // Cached rooms resolve verified IDs without a complete search index.
      final cached = await repository.findRoomsById({
        for (final location in locations) ?location.roomId,
      });
      final rooms = <CampusMapFacility, CampusMapRoom>{
        for (final location in locations)
          location: ?location.resolveRoom(cached[location.roomId], null),
      };
      final unresolved = [
        for (final location in locations)
          if (!rooms.containsKey(location)) location,
      ];
      if (unresolved.isEmpty) return rooms;
      final List<CampusMapSearchResult> results;
      try {
        results = await repository.searchPlaceQueries([
          for (final location in unresolved) location.searchQuery ?? '',
        ]);
      } catch (_) {
        if (rooms.isEmpty) rethrow;
        return rooms;
      }
      // The search may have refreshed the index with the remaining IDs.
      final roomsById = await repository.findRoomsById({
        for (final location in unresolved) ?location.roomId,
      });
      for (final (i, location) in unresolved.indexed) {
        if (location.resolveRoom(roomsById[location.roomId], results[i])
            case final room?) {
          rooms[location] = room;
        }
      }
      return rooms;
    });

class CampusMapFacilityList extends StatelessWidget {
  const CampusMapFacilityList({
    super.key,
    required this.category,
    required this.buildings,
    required this.roomMatches,
    required this.visibleRoomMatches,
    required this.selectedLocation,
    required this.rowKeyOf,
    required this.onSelected,
    required this.onRetry,
    this.group,
    this.onClearGroup,
  });

  final CampusMapFacilityCategory category;
  final Map<String, CampusMapBuilding> buildings;
  final AsyncValue<Map<CampusMapFacility, CampusMapRoom>> roomMatches;
  final Map<CampusMapFacility, CampusMapRoom> visibleRoomMatches;
  final CampusMapFacility? selectedLocation;
  // Every row keeps its own key so selecting one doesn't recreate its
  // ListTile and cancel the tap splash.
  final GlobalKey Function(CampusMapFacility) rowKeyOf;
  final ValueChanged<CampusMapFacility> onSelected;
  final VoidCallback onRetry;
  final CampusMapBuilding? group;
  final VoidCallback? onClearGroup;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Stack(
        alignment: .center,
        children: [
          Container(
            alignment: .center,
            constraints: const BoxConstraints(minHeight: 56),
            padding: EdgeInsets.symmetric(
              horizontal: 16 + kMinInteractiveDimension,
              vertical: 4,
            ),
            child: Text(
              switch (group) {
                final building? => campusMapBuildingName(
                  building.code,
                  fallbackName: building.name,
                ).spaced,
                null => category.label,
              },
              textAlign: .center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (onClearGroup case final onClearGroup?)
            PositionedDirectional(
              start: 16,
              child: BackButton(onPressed: onClearGroup),
            ),
          PositionedDirectional(
            end: 16,
            child: IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: t.general.retry,
              onPressed: roomMatches.isLoading ? null : onRetry,
            ),
          ),
        ],
      ),
      if (group == null) _FacilityNotice(category: category),
      if (roomMatches.isLoading) const LinearProgressIndicator(),
      if (roomMatches.hasError && !roomMatches.isLoading)
        ListTile(title: Text(t.campusMap.searchFailed.spaced)),
      for (final location in category.locations)
        if (group == null || location.buildingCode == group?.code)
          _buildLocation(context, location),
    ],
  );

  Widget _buildLocation(
    BuildContext context,
    CampusMapFacility location,
  ) {
    final building = buildings[location.buildingCode];
    final room = visibleRoomMatches[location] ?? roomMatches.value?[location];
    final mapDetail = switch ((building, location.floorIn(building), room)) {
      (null, _, _) => t.campusMap.locationUnavailable,
      (_, null, _) => t.campusMap.facility.buildingOnly,
      (_, _, null) when !roomMatches.isLoading =>
        t.campusMap.facility.floorOnly,
      _ => null,
    };
    final address = [
      campusMapBuildingName(
        location.buildingCode,
        fallbackName: building?.name ?? location.buildingCode,
      ),
      location.floorCode,
    ].join(' · ').spaced;
    return ListTile(
      key: rowKeyOf(location),
      leading: const Icon(Icons.location_on_outlined),
      title: Text(location.label),
      subtitle: Text(mapDetail == null ? address : '$address\n$mapDetail'),
      selected: location == selectedLocation,
      selectedColor: category.colors(Theme.of(context).brightness).accent,
      enabled: building != null,
      onTap: () => onSelected(location),
    );
  }
}

class _FacilityNotice extends StatefulWidget {
  const _FacilityNotice({required this.category});

  final CampusMapFacilityCategory category;

  @override
  State<_FacilityNotice> createState() => _FacilityNoticeState();
}

class _FacilityNoticeState extends State<_FacilityNotice> {
  late final _announcementTap = TapGestureRecognizer()
    ..onTap = () => launchUrl(widget.category.announcementUrl);

  @override
  void dispose() {
    _announcementTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notice = widget.category.notice(
      (label) => TextSpan(
        text: label.spaced,
        style: const TextStyle(decoration: .underline),
        recognizer: _announcementTap,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 12),
      child: Text.rich(
        TextSpan(
          children: [
            for (final span in notice.children ?? const <InlineSpan>[])
              switch (span) {
                TextSpan(:final text?, style: null, recognizer: null) =>
                  TextSpan(text: text.spaced),
                _ => span,
              },
          ],
        ),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          height: 1.6,
        ),
        textAlign: .justify,
      ),
    );
  }
}
