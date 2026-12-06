import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/repositories/campus_map_repository.dart';
import 'package:tattoo/screens/main/map/campus_map_labels.dart';
import 'package:tattoo/utils/auto_spacing.dart';
import 'package:tattoo/utils/launch_url.dart';

typedef CampusMapFacilityColors = ({
  Color accent,
  Color onAccent,
  Color roomFill,
});

// dart format off
enum CampusMapFacilityCategory {
  periodProducts(
    icon: Icons.water_drop_outlined,
    locations: _periodProductLocations,
    announcement: 'https://www.google.com/search?q=%E7%94%9F%E7%90%86%E7%94%A8%E5%93%81+site%3Aosa.ntut.edu.tw',
    lightColors: (
      accent: Color(0xFFA32960),
      onAccent: Colors.white,
      roomFill: Color(0xFFF9D5E5),
    ),
    darkColors: (
      accent: Color(0xFFFF9BC3),
      onAccent: Color(0xFF421026),
      roomFill: Color(0xFF57233B),
    ),
  );
  // dart format on

  const CampusMapFacilityCategory({
    required this.icon,
    required this.locations,
    required this._announcement,
    required this._lightColors,
    required this._darkColors,
  });

  final IconData icon;
  final List<CampusMapFacility> locations;
  final String _announcement;
  final CampusMapFacilityColors _lightColors;
  final CampusMapFacilityColors _darkColors;

  ({
    String label,
    TextSpan Function({required InlineSpan Function(String) announcement})
    notice,
  })
  get _localizedCopy {
    final facility = t.campusMap.facility;
    return switch (this) {
      .periodProducts => (
        label: facility.periodProducts,
        notice: facility.periodProductsNotice,
      ),
    };
  }

  String get label => _localizedCopy.label;

  TextSpan notice(InlineSpan Function(String) announcement) =>
      _localizedCopy.notice(announcement: announcement);

  Uri get announcementUrl => Uri.parse(_announcement);

  CampusMapFacilityColors colors(Brightness brightness) =>
      brightness == .light ? _lightColors : _darkColors;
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

// Room names use the matching GeoServer labels. Some offices share a room
// number with other features, so the name and published number must agree.
const _periodProductLocations = [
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
      Stack(
        alignment: .center,
        children: [
          Container(
            alignment: .center,
            constraints: const BoxConstraints(minHeight: 56),
            padding: EdgeInsets.symmetric(
              horizontal: onClearGroup == null
                  ? 16
                  : 16 + kMinInteractiveDimension,
              vertical: 4,
            ),
            child: Text(
              switch (group) {
                final building? => campusMapBuildingName(
                  building.code,
                  fallbackName: building.name,
                ).spaced,
                null => category.label,
              },
              textAlign: .center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (onClearGroup case final onClearGroup?)
            PositionedDirectional(
              start: 16,
              child: BackButton(onPressed: onClearGroup),
            ),
        ],
      ),
      if (group == null) _FacilityNotice(category: category),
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

class _FacilityNotice extends StatefulWidget {
  const _FacilityNotice({required this.category});

  final CampusMapFacilityCategory category;

  @override
  State<_FacilityNotice> createState() => _FacilityNoticeState();
}

class _FacilityNoticeState extends State<_FacilityNotice> {
  late final _announcementTap = TapGestureRecognizer()
    ..onTap = () => launchUrl(widget.category.announcementUrl);

  @override
  void dispose() {
    _announcementTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 12),
      child: Text.rich(
        widget.category.notice(
          (label) => TextSpan(
            text: label,
            style: const TextStyle(decoration: .underline),
            recognizer: _announcementTap,
          ),
        ),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          height: 1.6,
        ),
        textAlign: .justify,
      ),
    );
  }
}
