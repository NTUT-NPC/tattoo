import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tattoo/screens/main/map/campus_map_facilities.dart';
import 'package:tattoo/services/map/campus_map_service.dart';
import 'package:tattoo/services/map/ntut_campus_map_service.dart';

const _runCampusMapIntegration = bool.fromEnvironment('TEST_CAMPUS_MAP');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'every facility room ID exists on its published GeoServer floor',
    () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final service = NtutCampusMapService();
        try {
          final facilities = [
            for (final category in CampusMapFacilityCategory.values)
              for (final location in category.locations)
                if (location.roomId != null) (category, location),
          ];
          expect(facilities, isNotEmpty, reason: 'no facility has a room ID');

          // A room ID is qualified by its floor layer, such as `HR_1F.47`.
          String layerOf(String roomId) =>
              'gis_room:${roomId.substring(0, roomId.lastIndexOf('.'))}';
          final layers = {
            for (final layer in await service.getLayers()) layer.name: layer,
          };
          final layerNames = {
            for (final (_, location) in facilities) layerOf(location.roomId!),
          }.where(layers.containsKey).toList();
          final rooms = <String, CampusMapRoomDto>{};
          for (var start = 0; start < layerNames.length; start += 25) {
            final end = (start + 25).clamp(0, layerNames.length);
            for (final room in await service.getRoomIndex(
              layerNames.sublist(start, end),
            )) {
              rooms[room.id] = room;
            }
          }

          final failures = [
            for (final (category, location) in facilities)
              if (switch ((
                    layers[layerOf(location.roomId!)],
                    rooms[location.roomId],
                  )) {
                    (null, _) => 'its floor layer is not published',
                    (_, null) => 'the room is not on its floor layer',
                    (final layer?, _)
                        when layer.buildingCode != location.buildingCode ||
                            layer.floor != location.floorCode =>
                      'GeoServer places it in ${layer.buildingCode} '
                          '${layer.floor}',
                    _ => null,
                  }
                  case final reason?)
                '${category.name} ${location.nameZh} '
                    '(${location.buildingCode} ${location.floorCode}, '
                    '${location.roomId}): $reason',
          ];
          expect(
            failures,
            isEmpty,
            reason: 'facility room IDs must match GeoServer',
          );
          // ignore: avoid_print
          print(
            'Campus map facility room IDs verified: ${facilities.length} '
            'across ${layerNames.length} floors',
          );
        } finally {
          service.close();
        }
      }, _RealHttpOverrides());
    },
    skip: !_runCampusMapIntegration,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

class _RealHttpOverrides extends HttpOverrides {}
