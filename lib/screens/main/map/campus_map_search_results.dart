import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_map.dart';
import 'package:tattoo/screens/main/map/campus_map_labels.dart';
import 'package:tattoo/utils/auto_spacing.dart';

class CampusMapSearchResults extends StatelessWidget {
  const CampusMapSearchResults({
    super.key,
    required this.buildings,
    required this.selectedBuildingCode,
    required this.results,
    required this.onBuildingSelected,
    required this.onMatchSelected,
    required this.onRetry,
  });

  final List<CampusMapBuilding> buildings;
  final String? selectedBuildingCode;
  final AsyncValue<CampusMapSearchResult>? results;
  final ValueChanged<CampusMapBuilding> onBuildingSelected;
  final ValueChanged<CampusMapSearchMatch> onMatchSelected;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final results = this.results;
    if (results == null) {
      return SliverList.builder(
        itemCount: buildings.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return ListTile(
              title: Text(
                t.campusMap.selectBuilding,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            );
          }
          final building = buildings[index - 1];
          return ListTile(
            leading: const Icon(Icons.apartment_outlined),
            title: Text(
              campusMapBuildingMenuLabel(
                building.code,
                fallbackName: building.name,
              ).spaced,
            ),
            selected: building.code == selectedBuildingCode,
            onTap: () => onBuildingSelected(building),
          );
        },
      );
    }

    return switch (results) {
      AsyncData(:final value) when value.matches.isNotEmpty =>
        SliverList.builder(
          itemCount: value.matches.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return ListTile(
                title: Text(
                  (value.isExact
                          ? t.campusMap.searchResults(
                              count: value.matches.length,
                            )
                          : t.campusMap.searchSuggestions)
                      .spaced,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              );
            }
            final match = value.matches[index - 1];
            final room = match.room;
            final buildingName = campusMapBuildingName(
              match.buildingCode,
              fallbackName: match.buildingName,
            );
            return ListTile(
              leading: Icon(
                room == null ? Icons.apartment_outlined : Icons.room_outlined,
              ),
              title: Text(
                (room == null ? buildingName : campusMapRoomTitle(room)).spaced,
              ),
              subtitle: Text(
                (room == null
                        ? t.campusMap.searchBuilding(code: match.buildingCode)
                        : '$buildingName · ${room.floor.code}')
                    .spaced,
              ),
              onTap: () => onMatchSelected(match),
            );
          },
        ),
      AsyncData() => SliverToBoxAdapter(
        child: ListTile(title: Text(t.campusMap.noResults.spaced)),
      ),
      AsyncError() => SliverToBoxAdapter(
        child: ListTile(
          title: Text(t.campusMap.searchFailed.spaced),
          subtitle: Text(t.general.retry),
          onTap: onRetry,
        ),
      ),
      _ => const SliverToBoxAdapter(child: LinearProgressIndicator()),
    };
  }
}
