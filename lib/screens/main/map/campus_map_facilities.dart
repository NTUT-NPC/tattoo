import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/repositories/campus_map_repository.dart';
import 'package:tattoo/screens/main/map/campus_map_labels.dart';
import 'package:tattoo/utils/auto_spacing.dart';

typedef CampusMapFacilityColors = ({
  Color accent,
  Color onAccent,
  Color roomFill,
});

enum CampusMapFacilityCategory {
  periodProducts;

  IconData get icon => switch (this) {
    .periodProducts => Icons.water_drop_outlined,
  };

  String get label => switch (this) {
    .periodProducts => t.campusMap.facility.periodProducts,
  };

  List<CampusMapFacility> get locations => switch (this) {
    .periodProducts => periodProductLocations,
  };

  CampusMapFacilityColors colors(Brightness brightness) =>
      switch ((this, brightness)) {
        (.periodProducts, .light) => (
          accent: const Color(0xFFA32960),
          onAccent: Colors.white,
          roomFill: const Color(0xFFF9D5E5),
        ),
        (.periodProducts, .dark) => (
          accent: const Color(0xFFFF9BC3),
          onAccent: const Color(0xFF421026),
          roomFill: const Color(0xFF57233B),
        ),
      };
}

class CampusMapFacility {
  const CampusMapFacility(
    this.nameKey,
    this.buildingCode,
    this.floorCode, {
    this.roomName,
    this.roomNumber,
  });

  final String nameKey;
  final String buildingCode;
  final String floorCode;
  final String? roomName;
  final String? roomNumber;

  String get label => t.campusMap.facility.locations[nameKey]!.spaced;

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
              room.buildingCode == buildingCode &&
              room.floor.code == floorCode &&
              (roomNumber == null || room.number == roomNumber),
        );
    return candidates.length == 1 ? candidates.single : null;
  }
}

// Official pickup locations: https://osa.ntut.edu.tw/p/404-1041-156119.php?Lang=zh-tw
// Room names use the matching GeoServer labels. Some offices share a room
// number with other features, so the name and published number must agree.
const periodProductLocations = [
  CampusMapFacility('healthCenter', 'A2T', '1F', roomName: '衛保組辦公室'),
  CampusMapFacility(
    'engineeringOffice',
    'A1T',
    '2F',
    roomName: '工程學院辦公室',
    roomNumber: '205',
  ),
  CampusMapFacility(
    'industrialManagementOffice',
    'HR',
    '8F',
    roomName: '工業工程與管理系辦公室',
    roomNumber: '840',
  ),
  CampusMapFacility(
    'industrialDesignOffice',
    'DB',
    '1F',
    roomName: '工設系辦公室',
    roomNumber: '101',
  ),
  CampusMapFacility('designLobby', 'DB', '7F', roomName: '門廳'),
  CampusMapFacility('culturalVocationsPantry', 'GB', '7F', roomName: '茶水間'),
  CampusMapFacility(
    'innovationOffice',
    'AM',
    '13F',
    roomName: '創新前瞻科技研究學院',
    roomNumber: '1323',
  ),
  CampusMapFacility(
    'mechanicalEngineeringOffice',
    'CB',
    '7F',
    roomName: '機電學院辦公室',
    roomNumber: '703',
  ),
  CampusMapFacility(
    'electricalEngineeringOffice',
    'CB',
    '1F',
    roomName: '電資學院辦公室',
    roomNumber: '108',
  ),
  // The library floor plan does not identify the public service desk.
  CampusMapFacility('libraryDesk', 'LB', '1F'),
];

final campusMapFacilityRoomsProvider = FutureProvider.autoDispose
    .family<Map<CampusMapFacility, CampusMapRoom>, CampusMapFacilityCategory>((
      ref,
      category,
    ) async {
      final locations = category.locations
          .where((location) => location.roomName != null)
          .toList();
      final results = await ref
          .watch(campusMapRepositoryProvider)
          .searchPlaceQueries([
            for (final location in locations)
              '${location.buildingCode} ${location.roomName}',
          ]);
      return {
        for (var i = 0; i < locations.length; i++)
          locations[i]: ?locations[i].exactRoom(results[i]),
      };
    });

class CampusMapFacilityList extends StatelessWidget {
  const CampusMapFacilityList({
    super.key,
    required this.category,
    required this.buildings,
    required this.roomMatches,
    required this.selectedLocation,
    required this.selectedRow,
    required this.onSelected,
    required this.onRetry,
    this.group,
    this.onClearGroup,
  });

  final CampusMapFacilityCategory category;
  final Map<String, CampusMapBuilding> buildings;
  final AsyncValue<Map<CampusMapFacility, CampusMapRoom>> roomMatches;
  final CampusMapFacility? selectedLocation;
  final GlobalKey? selectedRow;
  final ValueChanged<CampusMapFacility> onSelected;
  final VoidCallback onRetry;
  final CampusMapBuilding? group;
  final VoidCallback? onClearGroup;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        leading: onClearGroup == null
            ? null
            : BackButton(onPressed: onClearGroup),
        title: Text(
          switch (group) {
            final building? => campusMapBuildingName(
              building.code,
              fallbackName: building.name,
            ).spaced,
            null => category.label,
          },
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      if (roomMatches.isLoading) const LinearProgressIndicator(),
      if (roomMatches.hasError && !roomMatches.isLoading)
        ListTile(
          title: Text(t.campusMap.searchFailed.spaced),
          subtitle: Text(t.general.retry),
          onTap: onRetry,
        ),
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
    final room = roomMatches.value?[location];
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
      ?location.roomNumber,
    ].join(' · ').spaced;
    return ListTile(
      key: location == selectedLocation ? selectedRow : null,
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
