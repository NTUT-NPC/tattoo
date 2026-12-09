import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/repositories/campus_map_repository.dart';
import 'package:tattoo/screens/main/map/campus_map_facilities.dart';

class _FakeCampusMapRepository implements CampusMapRepository {
  _FakeCampusMapRepository(this.rooms, {this.searchError});

  final Map<String, CampusMapRoom> rooms;
  final Object? searchError;
  final searchedQueries = <List<String>>[];

  @override
  Future<Map<String, CampusMapRoom>> findRoomsById(Set<String> ids) async => {
    for (final id in ids) id: ?rooms[id],
  };

  @override
  Future<List<CampusMapSearchResult>> searchPlaceQueries(
    List<String> queries,
  ) async {
    searchedQueries.add(queries);
    if (searchError case final error?) throw error;
    return [for (final _ in queries) const CampusMapSearchResult([])];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const facility = CampusMapFacility(
    nameZh: '辦公室',
    buildingCode: 'A1T',
    floorCode: '2F',
    roomId: 'A1T_2F.10',
    searchQuery: '第一教學大樓 辦公室',
  );
  CampusMapRoom room(
    String id, {
    String building = 'A1T',
    String number = '205',
  }) => CampusMapRoom(
    id: id,
    buildingCode: building,
    buildingName: '',
    floor: const CampusMapFloor(layerName: 'gis_room:A1T_2F', code: '2F'),
    nameZh: '辦公室',
    nameEn: '',
    number: number,
  );
  CampusMapSearchResult result(
    List<CampusMapRoom> rooms, {
    bool exact = true,
  }) => CampusMapSearchResult([
    for (final room in rooms)
      (buildingCode: room.buildingCode, buildingName: '', room: room),
  ], isExact: exact);

  test('prefers the configured room ID to a different search match', () {
    final identified = room('A1T_2F.10');
    expect(
      facility.resolveRoom(identified, result([room('A1T_2F.11')])),
      same(identified),
    );
  });

  test('falls back to a unique exact room when the ID is missing', () {
    final fallback = room('A1T_2F.11');
    expect(facility.resolveRoom(null, result([fallback])), same(fallback));
    expect(
      facility.resolveRoom(null, result([fallback], exact: false)),
      isNull,
    );
    expect(
      facility.resolveRoom(null, result([fallback, room('A1T_2F.12')])),
      isNull,
    );
  });

  test(
    'rejects an ID and fallback in the wrong building',
    () {
      final wrong = room('A1T_2F.10', building: 'A2T');
      expect(
        facility.resolveRoom(
          wrong,
          result([room('A2T_2F.11', building: 'A2T')]),
        ),
        isNull,
      );
    },
  );

  group('campusMapFacilityRoomsProvider', () {
    Future<Map<CampusMapFacility, CampusMapRoom>> resolve(
      _FakeCampusMapRepository repository,
    ) {
      final container = ProviderContainer(
        overrides: [campusMapRepositoryProvider.overrideWithValue(repository)],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      final category = CampusMapFacilityCategory.periodProducts;
      // Keep the auto-dispose provider alive until its future completes.
      container.listen(campusMapFacilityRoomsProvider(category), (_, _) {});
      return container.read(campusMapFacilityRoomsProvider(category).future);
    }

    test('resolves cached room IDs when the search index fails', () async {
      final locations = CampusMapFacilityCategory.periodProducts.locations
          .where((location) => location.roomId != null)
          .toList();
      final cached = {
        for (final location in locations)
          location.roomId!: CampusMapRoom(
            id: location.roomId!,
            buildingCode: location.buildingCode,
            buildingName: '',
            floor: CampusMapFloor(
              layerName: 'gis_room:${location.buildingCode}',
              code: location.floorCode,
            ),
            nameZh: location.nameZh,
            nameEn: '',
            number: '',
          ),
      };
      final repository = _FakeCampusMapRepository(
        {cached.keys.first: cached.values.first},
        searchError: Exception('index unavailable'),
      );

      final rooms = await resolve(repository);

      expect(rooms, {locations.first: same(cached.values.first)});
      expect(
        repository.searchedQueries.single,
        hasLength(
          CampusMapFacilityCategory.periodProducts.locations
                  .where(
                    (location) =>
                        location.roomId != null || location.searchQuery != null,
                  )
                  .length -
              1,
        ),
      );
    });

    test('reports a search failure when no room ID is cached', () async {
      final repository = _FakeCampusMapRepository(
        const {},
        searchError: Exception('index unavailable'),
      );
      await expectLater(resolve(repository), throwsException);
    });
  });
}
