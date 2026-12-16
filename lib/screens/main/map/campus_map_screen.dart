import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smooth_sheets/smooth_sheets.dart';
import 'package:tattoo/components/floating_action_bar.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/repositories/campus_map_repository.dart';
import 'package:tattoo/repositories/campus_map_search.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/router/app_links.dart';
import 'package:tattoo/screens/main/map/campus_map_campus_selector.dart';
import 'package:tattoo/screens/main/map/campus_map_facilities.dart';
import 'package:tattoo/screens/main/map/campus_map_floor_selector.dart';
import 'package:tattoo/screens/main/map/campus_map_geometry.dart';
import 'package:tattoo/screens/main/map/campus_map_labels.dart';
import 'package:tattoo/screens/main/map/campus_map_providers.dart';
import 'package:tattoo/screens/main/map/campus_map_search_results.dart';
import 'package:tattoo/screens/main/map/campus_map_sheet.dart';
import 'package:tattoo/screens/main/map/campus_map_viewport.dart';
import 'package:tattoo/screens/main/map/campus_map_zoom.dart';
import 'package:tattoo/screens/main/profile/preference_providers.dart';
import 'package:tattoo/services/demo_mode.dart';
import 'package:tattoo/utils/auto_spacing.dart';

typedef _MapSheet = ({CampusMapFacilityCategory? facilityCategory});

const _MapSheet _searchSheet = (facilityCategory: null);

/// A campus overview with indoor browsing and place search.
class CampusMapScreen extends ConsumerStatefulWidget {
  /// Opens the map at [initialSpace] or searches [initialQuery].
  ///
  /// A unique complete match is located immediately. Other matches show a
  /// result list. [tileProvider] supports offline widget tests.
  const CampusMapScreen({
    super.key,
    this.initialQuery,
    this.initialSpace,
    this.onExit,
    this.tileProvider,
  });

  final String? initialQuery;
  final String? initialSpace;
  final VoidCallback? onExit;
  final TileProvider? tileProvider;

  @override
  ConsumerState<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends ConsumerState<CampusMapScreen>
    with SingleTickerProviderStateMixin {
  final _controller = MapController();
  final _sheetController = SheetController();
  final _facilityRowKeys = <CampusMapFacility, GlobalKey>{};
  final _searchFocus = FocusNode();
  late final TextEditingController _searchText;
  late final AnimationController _cameraAnimation;
  ({MapCamera start, MapCamera target})? _cameraMove;
  _MapSheet? _sheet;
  bool _sheetClosing = false;
  bool _animateSheetIn = true;
  int _sheetRevision = 0;
  int _sheetMove = 0;
  double? _followedSheetOffset;
  double? _sidePanelWidth;
  int? _sheetLocationOperation;
  Timer? _searchTimer;
  int _searchRequest = 0;
  AsyncValue<CampusMapSearchResult>? _searchResults;
  String? _buildingCode;
  String? _campusCode;
  int _campusFocusRequest = 0;
  CampusMapFloor? _floor;
  CampusMapRoom? _selectedRoom;
  CampusMapFacility? _selectedFacility;
  CampusMapBuilding? _facilityGroup;
  bool _mapReady = false;
  bool _busy = false;
  int _operation = 0;
  int? _failedSpaceLookupOperation;
  List<CampusMapPolygon>? _pendingFocus;
  Timer? _autoSelectTimer;
  bool _loadFailed = false;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _loadFailedBar;

  @override
  void initState() {
    super.initState();
    _sheetController.addListener(_followSheet);
    _searchText = TextEditingController(text: widget.initialQuery ?? '');
    _cameraAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..addListener(_tickCamera);
    if (widget.initialSpace case final id?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openSharedSpace(id);
      });
    } else if (widget.initialQuery case final query?
        when query.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startSearch(query, selectExact: true, fromRoute: true);
      });
    }
  }

  @override
  void dispose() {
    _operation++;
    _searchTimer?.cancel();
    _autoSelectTimer?.cancel();
    _searchFocus.dispose();
    _searchText.dispose();
    _sheetController.dispose();
    _cameraAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Width of the map covered by the left side panel on wide screens.
  double _panelCover() =>
      _sheet == null || _sheetClosing ? 0 : _sidePanelWidth ?? 0;

  double _sheetCover(double mapHeight, {SheetOffset? target}) {
    if (_sheet == null || _sheetClosing || _sidePanelWidth != null) return 0;
    final metrics = _sheetController.metrics;
    if (metrics == null) return mapHeight / 2;
    final sheetOffset = target?.resolve(metrics) ?? metrics.offset;
    return sheetOffset + math.max(0, mapHeight - metrics.viewportSize.height);
  }

  void _focus(List<CampusMapPolygon> polygons, {SheetOffset? sheetTarget}) {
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
    final height = _controller.camera.nonRotatedSize.height;
    final covered = _sheetCover(
      height,
      target: sheetTarget,
    ).clamp(0, height * 0.95);
    final verticalPadding = math.min(48.0, (height - covered) / 4);
    final target = CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(points),
      padding: EdgeInsets.fromLTRB(
        48 + _panelCover(),
        verticalPadding,
        48,
        verticalPadding + covered,
      ),
      maxZoom: 21,
    ).fit(_controller.camera);
    final offset = _followedSheetOffset;
    final metrics = _sheetController.metrics;
    final targetOffset = _sheetClosing
        ? 0.0
        : metrics == null || sheetTarget == null
        ? null
        : sheetTarget.resolve(metrics);
    // Fit to the destination viewport. The sheet will supply the remaining pan.
    _animateCamera(
      offset == null || targetOffset == null
          ? target
          : _offsetCamera(
              target,
              (offset.clamp(0, height) - targetOffset.clamp(0, height)) / 2,
            ),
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
      _selectedFacility = null;
    });
    if (focus) _focus(building.polygons);
  }

  void _onUserCameraChanged(MapCamera camera) {
    _cameraAnimation.stop();
    _autoSelectTimer?.cancel();
    if (_sheet == null && _searchResults?.isLoading == true) _searchRequest++;
    if (_sheetLocationOperation == _operation) {
      setState(_cancelSheetLocation);
    }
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
    final size = camera.nonRotatedSize;
    final sheetCover = _sheetCover(size.height);
    final panelCover = _panelCover();
    final center = sheetCover <= 0 && panelCover <= 0
        ? camera.center
        : camera.screenOffsetToLatLng(
            Offset(
              panelCover + math.max(0, size.width - panelCover) / 2,
              math.max(0, size.height - sheetCover) / 2,
            ),
          );
    final point = (latitude: center.latitude, longitude: center.longitude);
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
      _selectedFacility = null;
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

  void _selectRoom(CampusMapRoom room) {
    _cameraAnimation.stop();
    _autoSelectTimer?.cancel();
    _operation++;
    setState(() {
      _busy = false;
      _selectedRoom = room;
      _selectedFacility = null;
    });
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
      _selectedFacility = null;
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

  void _cancelSheetLocation() {
    if (_sheetLocationOperation != _operation) return;
    _sheetLocationOperation = null;
    _operation++;
    _busy = false;
  }

  void _setSheet(_MapSheet? sheet) {
    final previousOffset = _sheetController.metrics?.offset ?? 0.0;
    _sheetMove++;
    _followedSheetOffset = null;
    _searchTimer?.cancel();
    _searchRequest++;
    final revision = ++_sheetRevision;
    if (sheet != _searchSheet) _searchFocus.unfocus();
    setState(() {
      _cancelSheetLocation();
      if (sheet != null) _failedSpaceLookupOperation = null;
      _animateSheetIn = _sheet == null || _sheetClosing;
      _sheetClosing = false;
      _sheet = sheet;
      _facilityGroup = null;
    });
    if (sheet != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && revision == _sheetRevision) {
          _moveSheetTo(CampusMapSheet.choices, previousOffset: previousOffset);
        }
      });
    }
  }

  Future<void> _moveSheetTo(
    SheetOffset offset, {
    double? previousOffset,
  }) async {
    final move = ++_sheetMove;
    // A side sheet leaves the map beside it uncovered, so the map stays put.
    _followedSheetOffset = _sidePanelWidth != null
        ? null
        : previousOffset ?? _sheetController.metrics?.offset;
    _followSheet();
    try {
      await CampusMapSheet.moveTo(
        _sheetController,
        offset,
        animate: !MediaQuery.disableAnimationsOf(context),
      );
    } finally {
      if (mounted && move == _sheetMove) {
        _followSheet();
        _followedSheetOffset = null;
      }
    }
  }

  void _followSheet() {
    final previous = _followedSheetOffset;
    final offset = _sheetController.metrics?.offset;
    if (previous == null || offset == null || !_mapReady) return;
    _followedSheetOffset = offset;

    final camera = _controller.camera;
    final height = camera.nonRotatedSize.height;
    // The center of the uncovered map shifts by half the sheet's displacement.
    final dy = (offset.clamp(0, height) - previous.clamp(0, height)) / 2;
    if (dy == 0) return;

    if (_cameraMove case final move? when _cameraAnimation.isAnimating) {
      _cameraMove = (
        start: _offsetCamera(move.start, dy),
        target: _offsetCamera(move.target, dy),
      );
    }
    _controller.move(_offsetCamera(camera, dy).center, camera.zoom);
  }

  MapCamera _offsetCamera(MapCamera camera, double dy) => camera.withPosition(
    center: camera.screenOffsetToLatLng(
      camera.nonRotatedSize.center(Offset(0, dy)),
    ),
  );

  Future<void> _dismissSheet() async {
    if (_sheet == null || _sheetClosing) return;
    final revision = ++_sheetRevision;
    _searchTimer?.cancel();
    _searchRequest++;
    _searchFocus.unfocus();
    setState(() {
      _cancelSheetLocation();
      _sheetClosing = true;
    });
    await _moveSheetTo(CampusMapSheet.closed);
    if (mounted && revision == _sheetRevision) _setSheet(null);
  }

  void _onMapBackgroundTap() {
    if (_sheet == null) {
      _clearSelection();
    } else {
      _dismissSheet();
    }
  }

  void _openSearch() {
    if (_sheet == _searchSheet && !_sheetClosing) {
      _dismissSheet();
      return;
    }
    _setSheet(_searchSheet);
    if (_searchResults?.hasValue != true) _startSearch(_searchText.text);
  }

  void _openFacilities(CampusMapFacilityCategory category) {
    if (_sheet?.facilityCategory == category && !_sheetClosing) {
      _moveSheetTo(CampusMapSheet.choices);
    } else {
      _setSheet((facilityCategory: category));
    }
  }

  void _startSearch(
    String query, {
    bool selectExact = false,
    bool fromRoute = false,
  }) {
    final request = ++_searchRequest;
    _searchTimer?.cancel();
    if (selectExact) _searchFocus.unfocus();
    if (normalizeCampusMapSearchText(query).isEmpty) {
      setState(() {
        _cancelSheetLocation();
        _searchResults = null;
      });
      return;
    }
    if (_searchResults case AsyncData(:final value) when selectExact) {
      if (value.uniqueExactMatch case final match?) _locateSearchMatch(match);
      return;
    }
    setState(() {
      _cancelSheetLocation();
      _searchResults = const AsyncLoading();
    });
    if (selectExact) {
      _search(query, request, selectExact: true, fromRoute: fromRoute);
    } else {
      _searchTimer = Timer(const Duration(milliseconds: 250), () {
        _search(query, request);
      });
    }
  }

  Future<void> _search(
    String query,
    int request, {
    bool selectExact = false,
    bool fromRoute = false,
  }) async {
    final operation = _operation;
    bool isCurrent() =>
        mounted &&
        request == _searchRequest &&
        (!fromRoute || operation == _operation);
    try {
      final results = await ref
          .read(campusMapRepositoryProvider)
          .searchPlaces(query);
      if (!isCurrent()) return;
      setState(() => _searchResults = AsyncData(results));
      if (results.uniqueExactMatch case final match? when selectExact) {
        await _locateSearchMatch(match);
      } else if (fromRoute) {
        _setSheet(_searchSheet);
      }
    } catch (error, stack) {
      if (!isCurrent()) return;
      setState(() => _searchResults = AsyncError(error, stack));
      if (fromRoute) _setSheet(_searchSheet);
    }
  }

  Future<void> _locateSearchMatch(CampusMapSearchMatch result) async {
    final operation = ++_operation;
    _sheetLocationOperation = operation;
    setState(() => _busy = true);
    try {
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
        _selectSearchBuilding(building);
        return;
      }
      final room = await ref
          .read(campusMapRepositoryProvider)
          .locateRoom(roomMatch);
      if (!mounted || operation != _operation) return;
      if (room == null) {
        _showMessage(t.campusMap.locationUnavailable);
        return;
      }
      _focusRoom(room);
    } catch (_) {
      if (mounted && operation == _operation) {
        _showMessage(t.campusMap.searchFailed);
      }
    } finally {
      if (mounted && operation == _operation) {
        setState(() {
          _sheetLocationOperation = null;
          _busy = false;
        });
      }
    }
  }

  Future<void> _openSharedSpace(String id) async {
    final operation = ++_operation;
    _sheetLocationOperation = operation;
    _failedSpaceLookupOperation = null;
    setState(() => _busy = true);
    try {
      final room = await ref
          .read(campusMapRepositoryProvider)
          .locateSharedSpace(id);
      if (!mounted || operation != _operation) return;
      if (room == null) {
        _showMessage(t.campusMap.locationUnavailable);
      } else {
        _focusRoom(room);
      }
    } catch (_) {
      if (mounted && operation == _operation) {
        _failedSpaceLookupOperation = operation;
        _showMessage(
          t.campusMap.searchFailed,
          action: SnackBarAction(
            label: t.general.retry,
            onPressed: () {
              if (_operation == operation &&
                  _failedSpaceLookupOperation == operation) {
                _refresh();
              }
            },
          ),
        );
      }
    } finally {
      if (mounted && operation == _operation) {
        setState(() {
          _sheetLocationOperation = null;
          _busy = false;
        });
      }
    }
  }

  void _focusRoom(CampusMapRoom room) {
    setState(() {
      _sheetLocationOperation = null;
      _buildingCode = room.buildingCode;
      _floor = room.floor;
      _selectedRoom = room;
      _selectedFacility = null;
    });
    _dismissSheet();
    _focus(room.polygons);
  }

  void _selectSearchBuilding(CampusMapBuilding building) {
    _sheetLocationOperation = null;
    _dismissSheet();
    _selectBuilding(building);
  }

  Future<void> _locateFacility(
    CampusMapFacility facility,
    CampusMapBuilding building,
  ) async {
    final category = _sheet?.facilityCategory;
    if (category == null || _sheetClosing) return;
    final operation = ++_operation;
    _sheetLocationOperation = operation;
    setState(() => _busy = true);
    CampusMapRoom? match;
    CampusMapRoom? room;
    if (facility.searchQuery != null || facility.roomId != null) {
      try {
        final repository = ref.read(campusMapRepositoryProvider);
        if (facility.roomId case final id?) {
          final cached = await repository.findRoomsById({id});
          if (!mounted || operation != _operation) return;
          match = facility.resolveRoom(cached[id], null);
        }
        // A verified cache hit doesn't need to wait for other locations.
        if (match == null) {
          final matches = await ref.read(
            campusMapFacilityRoomsProvider(category).future,
          );
          if (!mounted || operation != _operation) return;
          match = matches[facility];
        }
        if (match != null) {
          try {
            room = await repository.locateRoom(match);
          } catch (_) {
            // An exact search match may still have cached room geometry.
          }
          if (!mounted || operation != _operation) return;
        }
        if (room == null &&
            facility.roomId != null &&
            match?.id == facility.roomId &&
            facility.searchQuery != null) {
          final result = await repository.searchPlaces(
            facility.searchQuery!,
          );
          if (!mounted || operation != _operation) return;
          final fallback = facility.exactRoom(result);
          if (fallback != null && fallback.id != match?.id) {
            room = await repository.locateRoom(fallback);
          }
        }
      } catch (_) {
        // The published building and floor remain useful without room geometry.
      }
    }
    if (!mounted || operation != _operation) return;
    final floor = room?.floor ?? facility.floorIn(building);
    setState(() {
      _sheetLocationOperation = null;
      _busy = false;
      _buildingCode = building.code;
      _floor = floor;
      _selectedRoom = room;
      _selectedFacility = facility;
    });
    if (room == null && match != null) {
      _showMessage(
        floor == null
            ? t.campusMap.facility.buildingOnly
            : t.campusMap.facility.floorOnly,
      );
    }
    _focusFacility(room?.polygons ?? building.polygons);
  }

  void _focusFacility(List<CampusMapPolygon> polygons) {
    final target = switch (_sheetController.metrics) {
      final metrics? when CampusMapSheet.isCompact(metrics) =>
        CampusMapSheet.compact,
      _ => CampusMapSheet.browse,
    };
    _moveSheetTo(target);
    _focus(polygons, sheetTarget: target);
  }

  void _showFacilityGroup(CampusMapBuilding? building) {
    setState(() {
      _cancelSheetLocation();
      _facilityGroup = building;
    });
    _moveSheetTo(CampusMapSheet.choices);
  }

  void _selectFacilityOnFloor(CampusMapRoom room) {
    if (_selectedRoom != null || _busy) return;
    final operation = _operation;
    final revision = _sheetRevision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _sheetRevision == revision &&
          !_sheetClosing &&
          _operation == operation &&
          _selectedRoom == null &&
          _floor?.layerName == room.floor.layerName) {
        setState(() => _selectedRoom = room);
      }
    });
  }

  List<CampusMapFacilityPin> _facilityPins(
    CampusMapFacilityCategory category,
    Map<String, CampusMapBuilding> buildings, {
    required bool showingRooms,
  }) {
    final byBuilding = <String, List<CampusMapFacility>>{};
    for (final facility in category.locations) {
      if (showingRooms && facility.buildingCode == _buildingCode) continue;
      (byBuilding[facility.buildingCode] ??= []).add(facility);
    }
    return [
      for (final entry in byBuilding.entries)
        if (buildings[entry.key] case final building?)
          if (entry.value.length == 1)
            (
              polygons: building.polygons,
              label: entry.value.single.label,
              count: 1,
              icon: category.icon,
              onTap: () => _locateFacility(entry.value.single, building),
            )
          else
            (
              polygons: building.polygons,
              label: category.pinGroupLabel(
                building: campusMapBuildingName(
                  building.code,
                  fallbackName: building.name,
                ),
                count: entry.value.length,
              ),
              count: entry.value.length,
              icon: category.icon,
              onTap: () => _showFacilityGroup(building),
            ),
    ];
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
    // A new search or selection invalidates a failed link's retry.
    if (widget.initialSpace case final id?
        when _failedSpaceLookupOperation == _operation) {
      await _openSharedSpace(id);
      return;
    }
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

  List<Widget> _searchSlivers(List<CampusMapBuilding> buildings) => [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      sliver: SliverToBoxAdapter(
        child: TextField(
          controller: _searchText,
          focusNode: _searchFocus,
          textInputAction: .search,
          onChanged: _startSearch,
          onSubmitted: (query) => _startSearch(query, selectExact: true),
          decoration: InputDecoration(
            hintText: t.campusMap.searchHint.spaced,
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            isDense: true,
            suffixIcon: _searchText.text.isEmpty
                ? null
                : IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchText.clear();
                      _startSearch('');
                    },
                  ),
          ),
        ),
      ),
    ),
    CampusMapSearchResults(
      buildings: buildings,
      selectedBuildingCode: _buildingCode,
      results: _searchResults,
      onBuildingSelected: _selectSearchBuilding,
      onMatchSelected: _locateSearchMatch,
      onRetry: () => _startSearch(_searchText.text, selectExact: true),
    ),
  ];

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
    final buildingsByCode = {
      for (final building in allBuildings) building.code: building,
    };
    final campuses = ref.watch(campusMapCampusesProvider);
    final building = buildingsByCode[_buildingCode];
    final floorData = _floor == null
        ? null
        : ref.watch(campusMapFloorProvider(_floor!.layerName));
    final loadedRooms = floorData?.value?.rooms ?? const <CampusMapRoom>[];
    final rooms = loadedRooms.isEmpty && _selectedRoom != null
        ? [_selectedRoom!]
        : loadedRooms;
    if (_floor case final floor?) {
      ref.listen(campusMapFloorProvider(floor.layerName), (_, next) {
        if (_floor?.layerName != floor.layerName) return;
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
    final sheet = _sheet;
    final revision = _sheetRevision;
    final category = sheet?.facilityCategory;
    final facilityRooms = category == null
        ? null
        : ref.watch(campusMapFacilityRoomsProvider(category));
    final exploring = facilityRooms != null && !_sheetClosing;
    final matches =
        facilityRooms?.value ?? const <CampusMapFacility, CampusMapRoom>{};
    final floorFacilities = exploring && category != null
        ? category.locations
              .where(
                (facility) =>
                    facility.buildingCode == _buildingCode &&
                    facility.floorCode == _floor?.code,
              )
              .toList()
        : const <CampusMapFacility>[];
    final roomsById = floorFacilities.isEmpty
        ? const <String, CampusMapRoom>{}
        : {for (final room in rooms) room.id: room};
    final visibleMatches = <CampusMapFacility, CampusMapRoom>{
      for (final facility in floorFacilities)
        facility:
            ?(facility.resolveRoom(roomsById[facility.roomId], null) ??
            roomsById[matches[facility]?.id]),
    };
    if (visibleMatches[floorFacilities.singleOrNull] case final room?) {
      _selectFacilityOnFloor(room);
    }
    final selectedFacility = switch (category) {
      final category? when category.locations.contains(_selectedFacility) =>
        _selectedFacility,
      _ =>
        visibleMatches.entries
            .where((entry) => entry.value.id == _selectedRoom?.id)
            .map((entry) => entry.key)
            .singleOrNull,
    };
    final selectedRow = switch (selectedFacility) {
      final facility?
          when _facilityGroup == null ||
              _facilityGroup?.code == facility.buildingCode =>
        _facilityRowKeys.putIfAbsent(facility, GlobalKey.new),
      _ => null,
    };
    final facilityList = category == null || facilityRooms == null
        ? null
        : CampusMapFacilityList(
            category: category,
            buildings: buildingsByCode,
            roomMatches: facilityRooms,
            visibleRoomMatches: visibleMatches,
            group: _facilityGroup,
            onClearGroup: _facilityGroup == null
                ? null
                : () => _showFacilityGroup(null),
            rowKeyOf: (facility) =>
                _facilityRowKeys.putIfAbsent(facility, GlobalKey.new),
            selectedLocation: selectedFacility,
            onSelected: (facility) {
              if (buildingsByCode[facility.buildingCode] case final building?) {
                _locateFacility(facility, building);
              }
            },
            onRetry: () =>
                ref.invalidate(campusMapFacilityRoomsProvider(category)),
          );
    final actions = [
      FloatingActionBarActionButton(
        icon: Icons.search,
        tooltip: t.campusMap.search,
        onTap: _openSearch,
      ),
    ];
    final bar = indoor
        ? FloatingActionBar(
            actions: actions,
            child: CampusMapFloorSelector(
              key: ValueKey(building.code),
              floors: building.floors,
              selectedFloor: _floor,
              onSelected: _selectFloor,
            ),
          )
        : campuses.isNotEmpty
        ? FloatingActionBar(
            actions: actions,
            child: CampusMapCampusSelector(
              campuses: campuses,
              selectedCampusCode: _campusCode,
              onSelected: _selectCampus,
            ),
          )
        : Row(mainAxisAlignment: .end, children: actions);
    final mediaQuery = MediaQuery.of(context);
    final keyboardOverlap = math.max(
      0.0,
      mediaQuery.viewInsets.bottom - mediaQuery.padding.bottom,
    );
    return PopScope<void>(
      canPop: sheet == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _dismissSheet();
      },
      child: Scaffold(
        // The keyboard inset is applied below with an animation, so the sheet
        // glides with the shrinking map instead of jumping to a shorter stop.
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          leading: !Navigator.canPop(context) && widget.onExit != null
              ? BackButton(
                  onPressed: sheet == null ? widget.onExit : _dismissSheet,
                )
              : null,
          title: Text(
            indoor
                ? campusMapBuildingName(
                    building.code,
                    fallbackName: building.name,
                  ).spaced
                : t.campusMap.title,
          ),
          actions: [
            if (_selectedRoom case final room? when !ref.watch(isDemoProvider))
              Builder(
                builder: (context) => IconButton(
                  tooltip: t.campusMap.shareSpace,
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () {
                    final box = context.findRenderObject()! as RenderBox;
                    unawaited(
                      SharePlus.instance.share(
                        ShareParams(
                          uri: AppLinks.campusMapSpace(room.id),
                          sharePositionOrigin:
                              box.localToGlobal(Offset.zero) & box.size,
                        ),
                      ),
                    );
                  },
                ),
              ),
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
        body: SafeArea(
          child: AnimatedPadding(
            padding: EdgeInsets.only(bottom: keyboardOverlap),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final panelWidth = CampusMapControls.sidePanelWidthFor(
                  constraints.maxWidth,
                );
                _sidePanelWidth = panelWidth;
                return Stack(
                  fit: .expand,
                  children: [
                    CampusMapViewport(
                      controller: _controller,
                      buildings: buildings,
                      campuses: campuses,
                      focusedCampusCode: _campusCode,
                      campusFocusRequest: _campusFocusRequest,
                      rooms: rooms,
                      selectedBuildingCode: _buildingCode,
                      selectedRoomId: _selectedRoom?.id,
                      facilityRoomIds: {
                        for (final room in visibleMatches.values) room.id,
                      },
                      facilityCategory: exploring ? category : null,
                      facilityPins: exploring && category != null
                          ? _facilityPins(
                              category,
                              buildingsByCode,
                              showingRooms: rooms.isNotEmpty,
                            )
                          : const [],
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
                      onBackgroundTap: _onMapBackgroundTap,
                      tileProvider: widget.tileProvider,
                    ),
                    AnimatedPositioned(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 280),
                      curve: Curves.easeOutSine,
                      top: 4,
                      left: 12 + _panelCover(),
                      child: const CampusMapAttribution(),
                    ),
                    if (loading)
                      const Align(
                        alignment: .topCenter,
                        child: LinearProgressIndicator(),
                      ),
                    CampusMapControls(
                      controller: _sheetController,
                      bar: bar,
                      sidePanelWidth: panelWidth,
                      sheet: sheet == null
                          ? null
                          : IgnorePointer(
                              ignoring: _sheetClosing,
                              child: CampusMapSheet(
                                // Keep the same sheet mounted during its closing animation.
                                key: ValueKey((
                                  sheet,
                                  revision - (_sheetClosing ? 1 : 0),
                                )),
                                controller: _sheetController,
                                initialOffset:
                                    _animateSheetIn &&
                                        !MediaQuery.disableAnimationsOf(
                                          context,
                                        )
                                    ? CampusMapSheet.closed
                                    : CampusMapSheet.choices,
                                onDragStart: () {
                                  _followedSheetOffset = null;
                                  // Only map gestures may select a building.
                                  _autoSelectTimer?.cancel();
                                },
                                onDismissed: () {
                                  if (revision == _sheetRevision) {
                                    _setSheet(null);
                                  }
                                },
                                facilityList: facilityList,
                                selectedRow: selectedRow,
                                listScope: _facilityGroup?.code,
                                slivers: facilityList == null
                                    ? _searchSlivers(menuBuildings)
                                    : const [],
                              ),
                            ),
                      shortcuts: Align(
                        alignment: panelWidth == null
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: .horizontal,
                          child: Row(
                            mainAxisSize: .min,
                            spacing: 8,
                            children: [
                              for (final category
                                  in CampusMapFacilityCategory.values)
                                FloatingActionBarChip(
                                  onTap: () => _openFacilities(category),
                                  icon: category.icon,
                                  label: category.label,
                                  foregroundColor: category
                                      .colors(Theme.of(context).brightness)
                                      .accent,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
