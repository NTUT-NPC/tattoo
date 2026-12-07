import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/utils/auto_spacing.dart';
import 'package:tattoo/utils/localized.dart';

class CampusMapFacility {
  const CampusMapFacility({
    required this.nameZh,
    this.nameEn,
    this.roomId,
    this.searchQuery,
    required this.buildingCode,
    required this.floorCode,
  });

  final String nameZh;
  final String? nameEn;
  final String buildingCode;
  final String floorCode;
  final String? roomId;
  final String? searchQuery;

  String get label => localized(nameZh, nameEn).spaced;

  CampusMapFloor? floorIn(CampusMapBuilding? building) {
    final floors = building?.floors.where((floor) => floor.code == floorCode);
    return floors != null && floors.length == 1 ? floors.single : null;
  }

  CampusMapRoom? exactRoom(CampusMapSearchResult result) {
    if (!result.isExact) return null;
    final candidates = result.matches
        .map((match) => match.room)
        .nonNulls
        .where(
          (room) =>
              room.buildingCode == buildingCode && room.floor.code == floorCode,
        );
    return candidates.length == 1 ? candidates.single : null;
  }

  CampusMapRoom? resolveRoom(
    CampusMapRoom? identified,
    CampusMapSearchResult? result,
  ) {
    if (identified != null &&
        identified.id == roomId &&
        identified.buildingCode == buildingCode &&
        identified.floor.code == floorCode) {
      return identified;
    }
    return searchQuery == null || result == null ? null : exactRoom(result);
  }
}
