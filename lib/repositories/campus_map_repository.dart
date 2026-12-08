import 'dart:async';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tattoo/database/database.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/models/campus_map_building_aliases.dart';
import 'package:tattoo/models/campus_map_room_aliases.dart';
import 'package:tattoo/repositories/campus_map_campus_outlines.dart';
import 'package:tattoo/repositories/campus_map_first_floor_outlines.dart';
import 'package:tattoo/repositories/campus_map_search.dart';
import 'package:tattoo/services/demo_mode.dart';
import 'package:tattoo/services/map/campus_map_service.dart';

/// Provides the app-scoped public map cache, isolated from local demo data.
final campusMapRepositoryProvider = Provider<CampusMapRepository>((ref) {
  final isDemo = ref.watch(isDemoProvider);
  final database = isDemo
      ? AppDatabase(NativeDatabase.memory())
      : ref.watch(databaseProvider);
  if (isDemo) ref.onDispose(database.close);
  return CampusMapRepository(
    service: ref.watch(campusMapServiceProvider),
    database: database,
    firstFloorOutlines: isDemo ? null : campusMapFirstFloorOutlines,
  );
});

/// Caches building outlines, indoor floors, and a metadata-only search index.
///
/// A geometry request fetches exactly one building-floor layer. Search loads
/// names and numbers across published layers only when first used, preserving
/// previously downloaded polygons. All dataset changes commit atomically.
class CampusMapRepository {
  /// Creates a repository with framework-independent [service] and [database].
  ///
  /// [firstFloorOutlines] supplies prepared first-floor geometry and names.
  /// Passing `null` uses service-provided outlines for synthetic demo catalogs.
  CampusMapRepository({
    required this._service,
    required AppDatabase database,
    DateTime Function()? now,
    this._firstFloorOutlines = campusMapFirstFloorOutlines,
  }) : _db = database,
       _now = now ?? DateTime.now;

  final CampusMapService _service;
  final AppDatabase _db;
  final DateTime Function() _now;
  final Map<String, ({String name, String geometry})>? _firstFloorOutlines;
  final Map<String, Future<void>> _inFlight = {};
  final Map<String, int> _floorRevisions = {};
  static const _namespace = 'campus';
  static const _cacheTtl = Duration(days: 14);

  /// Bundled campus geometry is available offline and does not require a DB cache.
  List<CampusMapCampus> get campuses => _campuses;

  static final _campuses = List<CampusMapCampus>.unmodifiable([
    for (final entry in campusMapCampusOutlines.entries)
      CampusMapCampus(
        code: entry.key,
        name: entry.value.name,
        polygons: decodeCampusMapGeometry(entry.value.geometry),
      ),
  ]);

  static Future<MapSyncRecord?> _sync(AppDatabase db) => (db.select(
    db.campusMapSyncs,
  )..where((table) => table.namespace.equals(_namespace))).getSingleOrNull();

  /// Watches building outlines with their own available floors from Drift.
  ///
  /// Cached data emits immediately. A missing or 14-day-old catalog refreshes
  /// once per subscription; failures retain stale data or emit an empty catalog
  /// for the screen's retry state.
  /// Bundled first-floor outlines replace upstream outlines, including existing
  /// caches. Buildings without usable first-floor outlines are not
  /// [CampusMapBuilding.shownOnMap].
  Stream<List<CampusMapBuilding>> watchBuildings() async* {
    var attempted = false;
    final query = _db.select(_db.campusMapBuildings).join([
      leftOuterJoin(
        _db.campusMapFloors,
        _db.campusMapFloors.building.equalsExp(_db.campusMapBuildings.code),
      ),
    ]);
    await for (final rows in query.watch()) {
      final stamp = (await _sync(_db))?.catalogFetchedAt;
      if (stamp == null && !attempted) {
        attempted = true;
        try {
          await refreshBuildings();
          continue;
        } catch (_) {
          // An empty snapshot exposes the cold-load retry UI.
        }
      }
      final floors = <String, List<CampusMapFloor>>{};
      final buildings = <String, MapBuildingRecord>{};
      for (final row in rows) {
        final building = row.readTable(_db.campusMapBuildings);
        buildings[building.code] = building;
        if (row.readTableOrNull(_db.campusMapFloors) case final floor?) {
          floors
              .putIfAbsent(building.code, () => [])
              .add(
                CampusMapFloor(layerName: floor.layerName, code: floor.code),
              );
        }
      }
      yield [
        for (final building in buildings.values)
          CampusMapBuilding(
            code: building.code,
            name: _firstFloorOutlines?[building.code]?.name ?? building.name,
            polygons: decodeCampusMapGeometry(
              _firstFloorOutlines?[building.code]?.geometry ??
                  building.geometry,
            ),
            floors: (floors[building.code] ?? [])
              ..sort((a, b) => a.order.compareTo(b.order)),
            shownOnMap:
                (_firstFloorOutlines == null ||
                    _firstFloorOutlines.containsKey(building.code)) &&
                (floors[building.code]?.any((floor) => floor.code == '1F') ??
                    false),
          ),
      ]..sort((a, b) => a.name.compareTo(b.name));
      if (!attempted &&
          (stamp == null || _now().difference(stamp) >= _cacheTtl)) {
        attempted = true;
        try {
          await refreshBuildings();
        } catch (_) {
          // Keep the catalog already emitted above.
        }
      }
    }
  }

  /// Fetches building and layer catalogs atomically without deleting room cache.
  ///
  /// Layers removed upstream are deleted with their dependent rooms. A changed
  /// layer catalog invalidates search completeness until the next search.
  /// Network errors propagate and leave the previous catalog intact.
  Future<void> refreshBuildings() => _coalesce('catalog', () async {
    final outlines = await _service.getBuildings();
    final layers = await _service.getLayers();
    if (outlines.isEmpty || layers.isEmpty) {
      throw const FormatException('Empty campus map catalog');
    }
    final previous = await _db.select(_db.campusMapFloors).get();
    final before = previous.map((floor) => floor.layerName).toSet();
    final after = layers.map((layer) => layer.name).toSet();
    final catalogChanged =
        before.length != after.length || !before.containsAll(after);
    final buildings = <String, CampusMapBuildingsCompanion>{};
    for (final outline in outlines) {
      final code = outline.code.isEmpty ? outline.id : outline.code;
      buildings[code] = CampusMapBuildingsCompanion.insert(
        code: code,
        name: outline.name.isEmpty ? code : outline.name,
        geometry: encodeCampusMapGeometry(_polygons(outline.polygons)),
      );
    }
    // Some published layers belong to buildings absent from the outline layer.
    // They stay selectable and searchable instead of silently disappearing.
    for (final layer in layers) {
      buildings.putIfAbsent(
        layer.buildingCode,
        () => CampusMapBuildingsCompanion.insert(
          code: layer.buildingCode,
          name: layer.buildingCode,
          geometry: '[]',
        ),
      );
    }
    await _db.transaction(() async {
      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          _db.campusMapBuildings,
          buildings.values.toList(),
        );
        batch.insertAllOnConflictUpdate(_db.campusMapFloors, [
          for (final layer in layers)
            CampusMapFloorsCompanion.insert(
              layerName: layer.name,
              building: layer.buildingCode,
              code: layer.floor,
            ),
        ]);
      });
      await (_db.delete(
        _db.campusMapFloors,
      )..where((floor) => floor.layerName.isNotIn(after))).go();
      await (_db.delete(
        _db.campusMapBuildings,
      )..where((building) => building.code.isNotIn(buildings.keys))).go();
      await _db
          .into(_db.campusMapSyncs)
          .insertOnConflictUpdate(
            CampusMapSyncsCompanion.insert(
              namespace: _namespace,
              catalogFetchedAt: Value(_now()),
              indexFetchedAt: catalogChanged
                  ? const Value(null)
                  : const Value.absent(),
            ),
          );
    });
  });

  /// Watches cached geometry for one published [layerName].
  ///
  /// A missing or 14-day-old floor refreshes once per subscription. Errors retain
  /// cached spaces; [CampusMapFloorData.hasCache] distinguishes an empty floor
  /// from a failed first load. Other buildings and floors are never fetched.
  Stream<CampusMapFloorData> watchFloor(String layerName) {
    var attempted = false;
    final query = _db.select(_db.campusMapFloors).join([
      innerJoin(
        _db.campusMapBuildings,
        _db.campusMapBuildings.code.equalsExp(_db.campusMapFloors.building),
      ),
      leftOuterJoin(
        _db.campusMapRooms,
        _db.campusMapRooms.layerName.equalsExp(_db.campusMapFloors.layerName),
      ),
    ])..where(_db.campusMapFloors.layerName.equals(layerName));
    List<(MapFloorRecord, MapBuildingRecord, MapRoomRecord?)> snapshot(
      List<TypedResult> rows,
    ) => [
      for (final row in rows)
        (
          row.readTable(_db.campusMapFloors),
          row.readTable(_db.campusMapBuildings),
          row.readTableOrNull(_db.campusMapRooms),
        ),
    ];
    // Stream transforms propagate cancellation to Drift even while idle.
    // Filtering inside async* would leave an idle await-for waiting forever
    // after an unrelated-floor update was discarded.
    return query
        .watch()
        .asyncMap((rows) async {
          final floor = rows.firstOrNull?.readTable(_db.campusMapFloors);
          if (floor?.fetchedAt == null && !attempted) {
            attempted = true;
            try {
              await refreshFloor(layerName);
              return await query.get();
            } catch (_) {
              // Retain hasCache=false so the screen offers a retry.
            }
          }
          final stamp = floor?.fetchedAt;
          if (!attempted &&
              (stamp == null || _now().difference(stamp) >= _cacheTtl)) {
            attempted = true;
            unawaited(
              refreshFloor(layerName).catchError((Object _) {
                // Retain stale geometry already in this snapshot.
              }),
            );
          }
          return rows;
        })
        .distinct(
          (previous, next) =>
              const ListEquality().equals(snapshot(previous), snapshot(next)),
        )
        .map(
          (rows) => CampusMapFloorData(
            rooms: [
              for (final row in rows)
                if (row.readTableOrNull(_db.campusMapRooms)?.geometry != null)
                  _room(row),
            ],
            hasCache:
                rows.firstOrNull?.readTable(_db.campusMapFloors).fetchedAt !=
                null,
          ),
        );
  }

  /// Fetches and replaces geometry for only [layerName] in one transaction.
  ///
  /// Concurrent requests for the same layer share a future, including searches
  /// that navigate to that floor. Successful empty responses are cached.
  Future<void> refreshFloor(
    String layerName,
  ) => _coalesce('floor:$layerName', () async {
    final floor = await (_db.select(
      _db.campusMapFloors,
    )..where((floor) => floor.layerName.equals(layerName))).getSingleOrNull();
    if (floor == null) {
      throw ArgumentError.value(layerName, 'layerName', 'Unknown floor');
    }
    final rooms = await _service.getRooms(layerName);
    if (rooms.any((room) => room.layerName != layerName)) {
      throw const FormatException('Response contains rooms from another floor');
    }
    await _db.transaction(() async {
      await (_db.delete(
        _db.campusMapRooms,
      )..where((room) => room.layerName.equals(layerName))).go();
      await _db.batch(
        (batch) => batch.insertAll(_db.campusMapRooms, [
          for (final room in rooms) _companion(room, includeGeometry: true),
        ]),
      );
      await (_db.update(
        _db.campusMapFloors,
      )..where((floor) => floor.layerName.equals(layerName))).write(
        CampusMapFloorsCompanion(fetchedAt: Value(_now())),
      );
      _floorRevisions.update(
        layerName,
        (revision) => revision + 1,
        ifAbsent: () => 1,
      );
    });
  });

  JoinedSelectStatement _roomQuery() => _db.select(_db.campusMapRooms).join([
    innerJoin(
      _db.campusMapFloors,
      _db.campusMapFloors.layerName.equalsExp(_db.campusMapRooms.layerName),
    ),
    innerJoin(
      _db.campusMapBuildings,
      _db.campusMapBuildings.code.equalsExp(_db.campusMapFloors.building),
    ),
  ]);

  /// Finds indexed indoor spaces by their GeoServer feature IDs.
  Future<Map<String, CampusMapRoom>> findRoomsById(Set<String> ids) async {
    if (ids.isEmpty) return {};
    final rows = await (_roomQuery()..where(_db.campusMapRooms.id.isIn(ids)))
        .get();
    return {for (final row in rows) _room(row).id: _room(row)};
  }

  CampusMapRoom _room(TypedResult result) {
    final room = result.readTable(_db.campusMapRooms);
    final floor = result.readTable(_db.campusMapFloors);
    final building = result.readTable(_db.campusMapBuildings);
    return CampusMapRoom(
      id: room.id,
      buildingCode: building.code,
      buildingName: _firstFloorOutlines?[building.code]?.name ?? building.name,
      floor: CampusMapFloor(layerName: floor.layerName, code: floor.code),
      nameZh: room.nameZh,
      nameEn: room.nameEn,
      number: room.number,
      polygons: room.geometry == null
          ? const []
          : decodeCampusMapGeometry(room.geometry!),
    );
  }

  /// Searches buildings, room names, and building-qualified room references.
  ///
  /// The complete metadata index loads on first search and expires after 14 days.
  /// Existing complete data remains usable offline. Without a complete index,
  /// network failure propagates so a partial match cannot cause a wrong unique
  /// navigation. Both supported building-name locales are searched together.
  /// Only overview buildings with an advertised first floor are searchable;
  /// their rooms on other floors remain eligible.
  Future<CampusMapSearchResult> searchPlaces(String query) async {
    if (normalizeCampusMapSearchText(query).isEmpty) {
      return const CampusMapSearchResult([]);
    }
    return (await searchPlaceQueries([query])).single;
  }

  /// Matches several queries against one complete metadata snapshot.
  Future<List<CampusMapSearchResult>> searchPlaceQueries(
    List<String> queries,
  ) async {
    if (queries.isEmpty) return [];
    final namesZh = AppLocale.zhTw.translations.campusMap.buildingNames;
    // English translations are deferred. Build them directly if needed, since
    // Slang can return the base locale while another caller is loading English.
    final english = LocaleSettings.instance.isLocaleLoaded(.enUs)
        ? AppLocale.enUs.translations
        : await AppLocale.enUs.build();
    final namesEn = english.campusMap.buildingNames;
    var stamp = (await _sync(_db))?.indexFetchedAt;
    if (stamp == null || _now().difference(stamp) >= _cacheTtl) {
      try {
        await _refreshRoomIndex();
      } catch (_) {
        stamp = (await _sync(_db))?.indexFetchedAt;
        if (stamp == null) rethrow;
      }
    }
    final outlineNames = _firstFloorOutlines?.map(
      (code, outline) => MapEntry(code, outline.name),
    );
    return _db.computeWithDatabase(
      connect: AppDatabase.new,
      computation: (db) =>
          _searchSnapshot(db, queries, namesZh, namesEn, outlineNames),
    );
  }

  static Future<List<CampusMapSearchResult>> _searchSnapshot(
    AppDatabase db,
    List<String> queries,
    Map<String, String> namesZh,
    Map<String, String> namesEn,
    Map<String, String>? outlineNames,
  ) async {
    // Do not select geometry when searching thousands of lightweight rows.
    final table = db.campusMapRooms;
    final floors = db.campusMapFloors;
    final buildings = db.campusMapBuildings;
    final browsableBuildings = db.selectOnly(floors)
      ..addColumns([floors.building])
      ..where(floors.code.equals('1F'));
    final searchQuery = db.selectOnly(buildings)
      ..addColumns([
        table.id,
        table.layerName,
        table.nameZh,
        table.nameEn,
        table.number,
        floors.code,
        buildings.code,
        buildings.name,
      ])
      ..join([
        leftOuterJoin(floors, floors.building.equalsExp(buildings.code)),
        leftOuterJoin(table, table.layerName.equalsExp(floors.layerName)),
      ])
      ..where(buildings.code.isInQuery(browsableBuildings));
    if (outlineNames != null) {
      searchQuery.where(buildings.code.isIn(outlineNames.keys));
    }
    final rows = await db.transaction(() async {
      // A concurrent catalog refresh may have invalidated the index since the
      // initial check. Validate completeness in the same snapshot as the rows.
      if ((await _sync(db))?.indexFetchedAt == null) {
        throw StateError('Campus map catalog changed before search');
      }
      return searchQuery.get();
    });
    final searchableBuildings = <String, CampusMapSearchBuilding>{};
    final rooms = <CampusMapRoom>[];
    for (final row in rows) {
      final code = row.read(buildings.code)!;
      final sourceName = row.read(buildings.name)!;
      final name = outlineNames?[code] ?? sourceName;
      searchableBuildings.putIfAbsent(
        code,
        () => (
          name: name,
          aliases: [
            sourceName,
            ?namesZh[code],
            ?namesEn[code],
            ...?campusMapBuildingAliases[code],
          ],
        ),
      );
      if (row.read(table.id) case final id?) {
        rooms.add(
          CampusMapRoom(
            id: id,
            buildingCode: code,
            buildingName: name,
            floor: CampusMapFloor(
              layerName: row.read(table.layerName)!,
              code: row.read(floors.code)!,
            ),
            nameZh: row.read(table.nameZh)!,
            nameEn: row.read(table.nameEn)!,
            number: row.read(table.number)!,
          ),
        );
      }
    }
    return [
      for (final query in queries)
        matchCampusMapPlaces(
          query,
          buildings: searchableBuildings,
          rooms: rooms,
          roomAliases: campusMapRoomAliases,
        ),
    ];
  }

  Future<void> _refreshRoomIndex() => _coalesce('index', () async {
    if ((await _sync(_db))?.catalogFetchedAt == null) await refreshBuildings();
    final layers = await _db.select(_db.campusMapFloors).get();
    final names = layers.map((floor) => floor.layerName).toSet();
    final revisions = Map<String, int>.of(_floorRevisions);
    final rooms = await _service.getRoomIndex(names.toList());
    if (rooms.any((room) => !names.contains(room.layerName))) {
      throw const FormatException('Search response contains an unknown floor');
    }
    await _db.transaction(() async {
      final currentFloors = await _db.select(_db.campusMapFloors).get();
      final current = currentFloors.map((floor) => floor.layerName).toSet();
      if (current.length != names.length || !current.containsAll(names)) {
        throw StateError(
          'Campus map catalog changed during search index fetch',
        );
      }
      // A floor downloaded while the metadata request was running has newer
      // room membership. Keep that complete floor instead of merging an older
      // index response over it or deleting newly discovered geometry.
      final stamps = {
        for (final floor in layers) floor.layerName: floor.fetchedAt,
      };
      final changed = {
        for (final floor in currentFloors)
          if (floor.fetchedAt != stamps[floor.layerName] ||
              _floorRevisions[floor.layerName] != revisions[floor.layerName])
            floor.layerName,
      };
      await _db.batch(
        (batch) => batch.insertAllOnConflictUpdate(_db.campusMapRooms, [
          for (final room in rooms)
            if (!changed.contains(room.layerName))
              _companion(room, includeGeometry: false),
        ]),
      );
      final idsByLayer = <String, List<String>>{};
      for (final room in rooms) {
        idsByLayer.putIfAbsent(room.layerName, () => []).add(room.id);
      }
      await _db.batch((batch) {
        for (final name in names.difference(changed)) {
          batch.deleteWhere(
            _db.campusMapRooms,
            (room) =>
                room.layerName.equals(name) &
                room.id.isNotIn(idsByLayer[name] ?? const []),
          );
        }
      });
      await _db
          .into(_db.campusMapSyncs)
          .insertOnConflictUpdate(
            CampusMapSyncsCompanion.insert(
              namespace: _namespace,
              indexFetchedAt: Value(_now()),
            ),
          );
    });
  });

  /// Fetches the owning floor if needed and resolves a search result's geometry.
  ///
  /// Returns `null` if the space disappeared upstream or has no drawable outline.
  Future<CampusMapRoom?> locateRoom(CampusMapRoom result) async {
    final floor = await _floorRecord(result.floor.layerName);
    return floor == null ? null : _locateRoom(result.id, floor);
  }

  /// Locates a shared space without downloading the campus-wide room index.
  Future<CampusMapRoom?> locateSharedSpace(String id) async {
    final separator = id.indexOf('.');
    if (separator <= 0 || separator == id.length - 1) return null;
    final layerName = 'gis_room:${id.substring(0, separator)}';
    var floor = await _floorRecord(layerName);
    if (floor == null) {
      final stamp = (await _sync())?.catalogFetchedAt;
      if (stamp == null || _now().difference(stamp) >= _cacheTtl) {
        await refreshBuildings();
        floor = await _floorRecord(layerName);
      }
    }
    return floor == null ? null : _locateRoom(id, floor);
  }

  Future<MapFloorRecord?> _floorRecord(String layerName) => (_db.select(
    _db.campusMapFloors,
  )..where((floor) => floor.layerName.equals(layerName))).getSingleOrNull();

  Future<CampusMapRoom?> _locateRoom(String id, MapFloorRecord floor) async {
    Future<CampusMapRoom?> cachedRoom() async {
      final row = await (_roomQuery()..where(_db.campusMapRooms.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return null;
      final room = _room(row);
      return room.polygons.isEmpty ? null : room;
    }

    final cached = await cachedRoom();
    final stamp = floor.fetchedAt;
    if (cached == null ||
        stamp == null ||
        _now().difference(stamp) >= _cacheTtl) {
      try {
        await refreshFloor(floor.layerName);
      } catch (_) {
        if (cached == null) rethrow;
        return cached;
      }
    }
    return cachedRoom();
  }

  CampusMapRoomsCompanion _companion(
    CampusMapRoomDto room, {
    required bool includeGeometry,
  }) => CampusMapRoomsCompanion.insert(
    id: room.id,
    layerName: room.layerName,
    nameZh: room.nameZh,
    nameEn: room.nameEn,
    number: room.number,
    geometry: includeGeometry
        ? Value(encodeCampusMapGeometry(_polygons(room.polygons)))
        : const Value.absent(),
  );

  List<CampusMapPolygon> _polygons(CampusMapGeometryDto geometry) => [
    for (final rings in geometry)
      CampusMapPolygon([
        for (final ring in rings)
          [
            for (final point in ring)
              (latitude: point.latitude, longitude: point.longitude),
          ],
      ]),
  ];

  Future<void> _coalesce(String key, Future<void> Function() action) {
    if (_inFlight[key] case final existing?) return existing;
    final future = Future<void>.sync(action).whenComplete(() {
      _inFlight.remove(key);
    });
    _inFlight[key] = future;
    return future;
  }
}
