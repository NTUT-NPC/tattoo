import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/components/floating_action_bar.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/repositories/campus_map_repository.dart';
import 'package:tattoo/repositories/campus_map_search.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/screens/main/map/campus_map_campus_selector.dart';
import 'package:tattoo/screens/main/map/campus_map_floor_selector.dart';
import 'package:tattoo/screens/main/map/campus_map_geometry.dart';
import 'package:tattoo/screens/main/map/campus_map_labels.dart';
import 'package:tattoo/screens/main/map/campus_map_providers.dart';
import 'package:tattoo/screens/main/map/campus_map_search_dialog.dart';
import 'package:tattoo/screens/main/map/campus_map_search_results.dart';
import 'package:tattoo/screens/main/map/campus_map_viewport.dart';
import 'package:tattoo/screens/main/map/campus_map_zoom.dart';
import 'package:tattoo/screens/main/profile/preference_providers.dart';
import 'package:tattoo/utils/auto_spacing.dart';

/// A campus overview with indoor browsing and place search.
class CampusMapScreen extends ConsumerStatefulWidget {
  /// Opens the map and optionally searches [initialQuery] after its first frame.
  ///
  /// A unique complete match is located immediately. Other matches show a
  /// result list. [tileProvider] supports offline widget tests.
  const CampusMapScreen({super.key, this.initialQuery, this.tileProvider});

  final String? initialQuery;
  final TileProvider? tileProvider;

  @override
  ConsumerState<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends ConsumerState<CampusMapScreen>
    with SingleTickerProviderStateMixin {
  final _controller = MapController();
  late final AnimationController _cameraAnimation;
  ({MapCamera start, MapCamera target})? _cameraMove;
  String _query = '';
  String? _buildingCode;
  String? _campusCode;
  int _campusFocusRequest = 0;
  CampusMapFloor? _floor;
  CampusMapRoom? _selectedRoom;
  bool _mapReady = false;
  bool _busy = false;
  int _operation = 0;
  List<CampusMapPolygon>? _pendingFocus;
  Timer? _autoSelectTimer;
  bool _loadFailed = false;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _loadFailedBar;

  @override
  void initState() {
    super.initState();
    _cameraAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..addListener(_tickCamera);
    if (widget.initialQuery case final query? when query.trim().isNotEmpty) {
      _query = query;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _search(query);
      });
    }
  }

  @override
  void dispose() {
    _operation++;
    _autoSelectTimer?.cancel();
    _cameraAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _focus(List<CampusMapPolygon> polygons) {
    if (!_mapReady) {
      _pendingFocus = polygons;
      return;
    }
    final points = [
      for (final polygon in polygons)
        for (final point in polygon.rings.first)
          LatLng(point.latitude, point.longitude),
    ];
    if (points.isEmpty) return;
    _animateCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const .all(48),
        maxZoom: 21,
      ).fit(_controller.camera),
    );
  }

  /// Eases programmatic focus changes in projected map coordinates.
  ///
  /// A new target starts from the current camera. User gestures cancel the
  /// transition, and the system's reduced-motion preference skips it entirely.
  void _animateCamera(MapCamera target) {
    _cameraAnimation.stop();
    _autoSelectTimer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.moveAndRotate(target.center, target.zoom, target.rotation);
      return;
    }
    _cameraMove = (start: _controller.camera, target: target);
    _cameraAnimation.forward(from: 0);
  }

  void _tickCamera() {
    if (_cameraMove case final move?) {
      final progress = Curves.easeInOutCubic.transform(_cameraAnimation.value);
      if (progress == 0) return;
      if (progress == 1) {
        _controller.moveAndRotate(
          move.target.center,
          move.target.zoom,
          move.target.rotation,
        );
        return;
      }
      final center = Offset.lerp(
        move.start.projectAtZoom(move.start.center),
        move.start.projectAtZoom(move.target.center),
        progress,
      )!;
      final rotationDelta =
          (move.target.rotation - move.start.rotation + 540) % 360 - 180;
      _controller.moveAndRotate(
        move.start.unprojectAtZoom(center),
        move.start.zoom + (move.target.zoom - move.start.zoom) * progress,
        move.start.rotation + rotationDelta * progress,
      );
    }
  }

  void _selectCampus(CampusMapCampus campus) {
    _clearSelection();
    setState(() {
      _campusCode = campus.code;
      _campusFocusRequest++;
    });
    _focus(campus.polygons);
  }

  void _selectBuilding(CampusMapBuilding building, {bool focus = true}) {
    _operation++;
    setState(() {
      _busy = false;
      _buildingCode = building.code;
      _floor =
          building.floors.where((floor) => floor.code == '1F').firstOrNull ??
          building.floors.firstOrNull;
      _selectedRoom = null;
    });
    if (focus) _focus(building.polygons);
  }

  void _onUserCameraChanged(MapCamera camera) {
    _cameraAnimation.stop();
    _autoSelectTimer?.cancel();
    // Programmatic search/focus changes are excluded by the viewport callback.
    // A zoomed-in camera center identifies the building under the user's view.
    if (_buildingCode != null && camera.zoom < campusMapBuildingDeselectZoom) {
      final operation = _operation;
      _autoSelectTimer = Timer(const Duration(milliseconds: 450), () {
        if (mounted &&
            operation == _operation &&
            _controller.camera.zoom < campusMapBuildingDeselectZoom) {
          _clearSelection();
        }
      });
      return;
    }
    if (camera.zoom < campusMapBuildingAutoSelectZoom || _busy) return;
    final point = (
      latitude: camera.center.latitude,
      longitude: camera.center.longitude,
    );
    CampusMapBuilding? candidate() => campusMapBuildingAt(
      point: point,
      buildings: [
        ...?ref
            .read(campusMapBuildingsProvider)
            .value
            ?.where((building) => building.shownOnMap),
      ],
      selectedBuildingCode: _buildingCode,
      visibleRooms: switch (_floor) {
        final floor? =>
          ref.read(campusMapFloorProvider(floor.layerName)).value?.rooms ?? [],
        null => [],
      },
    );
    final building = candidate();
    if (building == null) return;
    final operation = _operation;
    _autoSelectTimer = Timer(const Duration(milliseconds: 160), () {
      if (mounted &&
          !_busy &&
          operation == _operation &&
          _buildingCode != building.code &&
          candidate()?.code == building.code) {
        _selectBuilding(building, focus: false);
      }
    });
  }

  void _selectFloor(CampusMapFloor floor) {
    _operation++;
    setState(() {
      _busy = false;
      _floor = floor;
      _selectedRoom = null;
    });
  }

  void _selectRoom(CampusMapRoom room) {
    _cameraAnimation.stop();
    _autoSelectTimer?.cancel();
    _operation++;
    setState(() {
      _busy = false;
      _selectedRoom = room;
    });
  }

  void _showRoomDetails(CampusMapRoom room) {
    final details =
        'ID: ${room.id}\n'
        'Building: ${room.buildingCode} (${room.buildingName})\n'
        'Floor: ${room.floor.code}\n'
        'Layer: ${room.floor.layerName}\n'
        'Name (zh): ${room.nameZh}\n'
        'Name (en): ${room.nameEn}\n'
        'Number: ${room.number}';
    String dartString(String value) {
      final encoded = jsonEncode(value);
      final contents = encoded.substring(1, encoded.length - 1);
      return "'${contents.replaceAll(r'\"', '"').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'";
    }

    final dart =
        'CampusMapFacility(\n'
        '  nameZh: ${dartString(room.nameZh)},\n'
        '  nameEn: ${dartString(room.nameEn)},\n'
        '  buildingCode: ${dartString(room.buildingCode)},\n'
        '  floorCode: ${dartString(room.floor.code)},\n'
        '  roomId: ${dartString(room.id)},\n'
        '),';

    Future<void> copy(String text) async {
      try {
        await Clipboard.setData(ClipboardData(text: text));
        if (mounted) _showMessage(t.general.copiedToClipboard);
      } catch (_) {
        if (mounted) _showMessage(t.general.copyToClipboardFailed);
      }
    }

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.campusMap.roomDetails),
        content: SingleChildScrollView(
          child: SelectableText(details),
        ),
        actions: [
          TextButton(
            onPressed: () => copy(room.id),
            child: Text(t.campusMap.copyId.spaced),
          ),
          TextButton(
            onPressed: () => copy(details),
            child: Text(t.campusMap.copyDetails),
          ),
          TextButton(
            onPressed: () => copy(dart),
            child: Text(t.campusMap.copyDart.spaced),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.campusMap.close),
          ),
        ],
      ),
    );
  }

  void _clearSelection() {
    _cameraAnimation.stop();
    _autoSelectTimer?.cancel();
    _pendingFocus = null;
    _operation++;
    setState(() {
      _busy = false;
      _buildingCode = null;
      _floor = null;
      _selectedRoom = null;
    });
  }

  void _overview() {
    _clearSelection();
    _animateCamera(
      _controller.camera.withPosition(
        center: const LatLng(25.0436, 121.5350),
        zoom: 17.5,
      ),
    );
  }

  Future<void> _search(String query) async {
    if (normalizeCampusMapSearchText(query).isEmpty) return;
    final operation = ++_operation;
    setState(() => _busy = true);
    try {
      final repository = ref.read(campusMapRepositoryProvider);
      final results = await repository.searchPlaces(query);
      if (!mounted || operation != _operation) return;
      if (results.matches.isEmpty) {
        _showMessage(t.campusMap.noResults);
        return;
      }
      var result = results.uniqueExactMatch;
      if (result == null) {
        setState(() => _busy = false);
        result = await showModalBottomSheet<CampusMapSearchMatch>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (context) => CampusMapSearchResults(results: results),
        );
      }
      if (!mounted || operation != _operation || result == null) return;
      setState(() => _busy = true);
      final (:buildingCode, room: roomMatch, buildingName: _) = result;
      if (roomMatch == null) {
        final buildings = await ref.read(campusMapBuildingsProvider.future);
        if (!mounted || operation != _operation) return;
        final building = buildings
            .where((building) => building.code == buildingCode)
            .firstOrNull;
        if (building == null) {
          _showMessage(t.campusMap.locationUnavailable);
          return;
        }
        _selectBuilding(building);
        return;
      }
      final room = await repository.locateRoom(roomMatch);
      if (!mounted || operation != _operation) return;
      if (room == null) {
        _showMessage(t.campusMap.locationUnavailable);
        return;
      }
      setState(() {
        _buildingCode = room.buildingCode;
        _floor = room.floor;
        _selectedRoom = room;
      });
      _focus(room.polygons);
    } catch (_) {
      if (mounted && operation == _operation) {
        _showMessage(t.campusMap.searchFailed);
      }
    } finally {
      if (mounted && operation == _operation) setState(() => _busy = false);
    }
  }

  Future<void> _openSearch() async {
    if (_busy) return;
    final query = await showDialog<String>(
      context: context,
      builder: (context) => CampusMapSearchDialog(initialQuery: _query),
    );
    if (!mounted || query == null) return;
    _query = query;
    await _search(query);
  }

  /// Replaces the visible message so repeated failures do not queue up.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> _showMessage(
    String message, {
    SnackBarAction? action,
  }) {
    return (ScaffoldMessenger.of(context)..hideCurrentSnackBar()).showSnackBar(
      SnackBar(content: Text(message), action: action),
    );
  }

  void _showLoadFailed() {
    final bar = _showMessage(
      t.campusMap.loadFailed,
      action: SnackBarAction(label: t.general.retry, onPressed: _refresh),
    );
    _loadFailedBar = bar;
    bar.closed.then((_) {
      if (identical(_loadFailedBar, bar)) _loadFailedBar = null;
    });
  }

  /// Shows or dismisses the retry message when the load state changes.
  void _syncLoadFailed(bool failed) {
    if (failed == _loadFailed) return;
    _loadFailed = failed;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || failed != _loadFailed) return;
      if (failed) {
        _showLoadFailed();
      } else if (_loadFailedBar != null) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
    });
  }

  Future<void> _refresh() async {
    if (_busy) return;
    final operation = ++_operation;
    setState(() => _busy = true);
    try {
      final repository = ref.read(campusMapRepositoryProvider);
      if (_floor case final floor?) {
        await repository.refreshFloor(floor.layerName);
      } else {
        await repository.refreshBuildings();
      }
    } catch (_) {
      if (mounted && operation == _operation) {
        _showLoadFailed();
      }
    } finally {
      if (mounted && operation == _operation) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(campusMapBuildingsProvider, (_, next) {
      final buildings = next.value;
      if (buildings == null || _buildingCode == null) return;
      final building = buildings
          .where((item) => item.code == _buildingCode)
          .firstOrNull;
      if (building == null) {
        _overview();
      } else if (_floor case final floor?
          when !building.floors.any(
            (item) => item.layerName == floor.layerName,
          )) {
        _selectBuilding(building);
      }
    });
    final catalog = ref.watch(campusMapBuildingsProvider);
    final allBuildings = catalog.value ?? const <CampusMapBuilding>[];
    final buildings = allBuildings
        .where((building) => building.shownOnMap)
        .toList();
    final menuBuildings = ref.pref(PrefKey.showAllCampusMapBuildings)
        ? allBuildings
        : buildings;
    final campuses = ref.watch(campusMapCampusesProvider);
    final building = allBuildings
        .where((building) => building.code == _buildingCode)
        .firstOrNull;
    final floorData = _floor == null
        ? null
        : ref.watch(campusMapFloorProvider(_floor!.layerName));
    final rooms = floorData?.value?.rooms ?? const <CampusMapRoom>[];
    if (_floor case final floor?) {
      ref.listen(campusMapFloorProvider(floor.layerName), (_, next) {
        if (next.value case final data?
            when data.hasCache && _selectedRoom != null) {
          setState(() {
            _selectedRoom = data.rooms
                .where((room) => room.id == _selectedRoom!.id)
                .firstOrNull;
          });
        }
        if (building?.polygons.isEmpty == true &&
            _selectedRoom == null &&
            next.value?.rooms.isNotEmpty == true) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _floor?.layerName == floor.layerName) {
              _focus(
                next.value!.rooms.expand((room) => room.polygons).toList(),
              );
            }
          });
        }
      });
    }
    final failed =
        catalog.hasError ||
        (!catalog.isLoading && buildings.isEmpty) ||
        floorData?.hasError == true ||
        floorData?.value?.hasCache == false;
    _syncLoadFailed(failed);
    final loading = catalog.isLoading || floorData?.isLoading == true || _busy;
    final indoor = building != null && building.floors.isNotEmpty;
    final actions = [
      FloatingActionBarActionButton(
        icon: Icons.search,
        tooltip: t.campusMap.search,
        onTap: _openSearch,
      ),
      FloatingActionBarMenuButton<CampusMapBuilding>(
        icon: Icons.apartment_outlined,
        tooltip: t.campusMap.selectBuilding,
        enabled: menuBuildings.isNotEmpty,
        items: [
          for (final item in menuBuildings)
            CheckedPopupMenuItem(
              value: item,
              checked: item.code == _buildingCode,
              child: Text(
                campusMapBuildingMenuLabel(
                  item.code,
                  fallbackName: item.name,
                ).spaced,
              ),
            ),
        ],
        onSelected: _selectBuilding,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          indoor
              ? campusMapBuildingName(
                  building.code,
                  fallbackName: building.name,
                ).spaced
              : t.campusMap.title,
        ),
        actions: [
          IconButton(
            tooltip: t.campusMap.resetOrientation,
            onPressed: () {
              if (_mapReady) {
                _animateCamera(_controller.camera.withRotation(0));
              }
            },
            icon: const Icon(Icons.explore_outlined),
          ),
          IconButton(
            tooltip: t.campusMap.refresh,
            onPressed: _busy ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      // The floating action button slot keeps snack bars clear of the bar.
      floatingActionButtonLocation: .centerFloat,
      floatingActionButton: Padding(
        padding: const .symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 4,
          children: [
            const Align(
              alignment: .centerLeft,
              child: CampusMapAttribution(),
            ),
            if (indoor)
              FloatingActionBar(
                actions: actions,
                child: CampusMapFloorSelector(
                  key: ValueKey(building.code),
                  floors: building.floors,
                  selectedFloor: _floor,
                  onSelected: _selectFloor,
                ),
              )
            else if (campuses.isNotEmpty)
              FloatingActionBar(
                actions: actions,
                child: CampusMapCampusSelector(
                  campuses: campuses,
                  selectedCampusCode: _campusCode,
                  onSelected: _selectCampus,
                ),
              )
            else
              Row(mainAxisAlignment: .end, spacing: 8, children: actions),
          ],
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            CampusMapViewport(
              controller: _controller,
              buildings: buildings,
              campuses: campuses,
              focusedCampusCode: _campusCode,
              campusFocusRequest: _campusFocusRequest,
              rooms: rooms.isEmpty && _selectedRoom != null
                  ? [_selectedRoom!]
                  : rooms,
              selectedBuildingCode: _buildingCode,
              selectedRoomId: _selectedRoom?.id,
              onBuildingSelected: _selectBuilding,
              onRoomSelected: _selectRoom,
              onSelectedRoomLongPress:
                  ref.pref(PrefKey.showCampusMapRoomDetails)
                  ? _showRoomDetails
                  : null,
              onReady: () {
                _mapReady = true;
                if (_pendingFocus case final polygons?) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _focus(polygons);
                  });
                  _pendingFocus = null;
                }
              },
              onUserCameraChanged: _onUserCameraChanged,
              onSelectionCleared: _clearSelection,
              tileProvider: widget.tileProvider,
            ),
            if (loading)
              const Align(
                alignment: .topCenter,
                child: LinearProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}
