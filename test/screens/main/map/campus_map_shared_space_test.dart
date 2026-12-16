import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/repositories/campus_map_repository.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/screens/main/map/campus_map_screen.dart';
import 'package:tattoo/screens/main/map/campus_map_sheet.dart';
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

  testWidgets('opening search cancels an in-flight shared-space lookup', (
    tester,
  ) async {
    final lookup = Completer<CampusMapRoom?>();
    final repository = _Repository()..pendingLookup = lookup.future;
    await _openLink(tester, repository, settle: false);

    await tester.tap(find.byTooltip(t.campusMap.search));
    await tester.pump();
    lookup.complete(_room);
    await tester.pumpAndSettle();

    expect(find.byType(CampusMapSheet), findsOneWidget);
    expect(find.byTooltip(t.campusMap.shareSpace), findsNothing);
  });

  testWidgets('opening search cancels the shared-space retry', (tester) async {
    final repository = _Repository();
    await _openLink(tester, repository);
    expect(find.text(t.campusMap.searchFailed), findsOneWidget);

    await tester.drag(find.byType(SnackBar), const Offset(0, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.campusMap.search));
    await tester.pumpAndSettle();
    repository.online = true;
    await tester.tap(find.byTooltip(t.campusMap.refresh));
    await tester.pumpAndSettle();

    expect(find.byType(CampusMapSheet), findsOneWidget);
    expect(find.byTooltip(t.campusMap.shareSpace), findsNothing);
  });
}

Future<void> _openLink(
  WidgetTester tester,
  _Repository repository, {
  bool settle = true,
}) async {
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
  if (settle) await tester.pumpAndSettle();
}

class _Repository extends Fake implements CampusMapRepository {
  bool online = false;
  Future<CampusMapRoom?>? pendingLookup;

  @override
  List<CampusMapCampus> get campuses => [];

  @override
  Stream<List<CampusMapBuilding>> watchBuildings() => Stream.value([_building]);

  @override
  Stream<CampusMapFloorData> watchFloor(String layerName) =>
      Stream.value(const CampusMapFloorData(rooms: [_room], hasCache: true));

  @override
  Future<void> refreshBuildings() async {}

  @override
  Future<void> refreshFloor(String layerName) async {}

  @override
  Future<CampusMapRoom?> locateSharedSpace(String id) async {
    if (pendingLookup case final lookup?) return lookup;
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
