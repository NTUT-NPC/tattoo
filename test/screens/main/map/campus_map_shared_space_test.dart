import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/repositories/campus_map_repository.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/screens/main/map/campus_map_screen.dart';
import 'package:tattoo/screens/main/map/campus_map_viewport.dart';
import 'package:tattoo/screens/main/profile/preference_providers.dart';

const _floor = CampusMapFloor(layerName: 'gis_room:TEST_1F', code: '1F');
final _building = CampusMapBuilding(
  code: 'TEST',
  name: 'Test Hall',
  polygons: [
    CampusMapPolygon(const [
      [
        (latitude: 25.0435, longitude: 121.5349),
        (latitude: 25.0435, longitude: 121.5351),
        (latitude: 25.0437, longitude: 121.5351),
        (latitude: 25.0437, longitude: 121.5349),
        (latitude: 25.0435, longitude: 121.5349),
      ],
    ]),
  ],
  floors: [_floor],
  shownOnMap: true,
);
const _room = CampusMapRoom(
  id: 'TEST_1F.1',
  buildingCode: 'TEST',
  buildingName: 'Test Hall',
  floor: _floor,
  nameZh: '',
  nameEn: 'Test room',
  number: '101',
);

void main() {
  testWidgets('retry opens the shared space after connectivity recovers', (
    tester,
  ) async {
    final repository = _Repository();
    await _openLink(tester, repository);
    expect(find.text(t.campusMap.searchFailed), findsOneWidget);
    expect(find.byTooltip(t.campusMap.shareSpace), findsNothing);

    repository.online = true;
    await tester.tap(find.text(t.general.retry));
    await tester.pumpAndSettle();

    expect(find.byTooltip(t.campusMap.shareSpace), findsOneWidget);
  });

  testWidgets('choosing a building cancels the shared-space retry', (
    tester,
  ) async {
    final repository = _Repository();
    await _openLink(tester, repository);
    expect(find.text(t.campusMap.searchFailed), findsOneWidget);

    repository.online = true;
    await tester.tap(find.byType(CampusMapViewport));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.campusMap.refresh));
    await tester.pumpAndSettle();

    expect(find.text('Test Hall'), findsOneWidget);
    expect(find.byTooltip(t.campusMap.shareSpace), findsNothing);
  });
}

Future<void> _openLink(WidgetTester tester, _Repository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        campusMapRepositoryProvider.overrideWithValue(repository),
        preferenceValueProvider(
          PrefKey.showAllCampusMapBuildings,
        ).overrideWithValue(false),
      ],
      child: TranslationProvider(
        child: MaterialApp(
          home: CampusMapScreen(
            initialSpace: _room.id,
            tileProvider: _OfflineTiles(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Repository extends Fake implements CampusMapRepository {
  bool online = false;

  @override
  List<CampusMapCampus> get campuses => [];

  @override
  Stream<List<CampusMapBuilding>> watchBuildings() => Stream.value([_building]);

  @override
  Stream<CampusMapFloorData> watchFloor(String layerName) =>
      Stream.value(const CampusMapFloorData(rooms: [_room], hasCache: true));

  @override
  Future<void> refreshFloor(String layerName) async {}

  @override
  Future<CampusMapRoom?> locateSharedSpace(String id) async {
    if (!online) throw StateError('Offline');
    return id == _room.id ? _room : null;
  }
}

class _OfflineTiles extends TileProvider {
  static final _image = MemoryImage(TileProvider.transparentImage);

  @override
  MemoryImage getImage(TileCoordinates coordinates, TileLayer options) =>
      _image;
}
