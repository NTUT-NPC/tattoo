import 'package:flutter_test/flutter_test.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/screens/main/map/campus_map_facilities.dart';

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
}
