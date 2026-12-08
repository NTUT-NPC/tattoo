import 'package:tattoo/models/campus_map.dart';

typedef CampusMapSearchBuilding = ({String name, Iterable<String> aliases});

/// Matches complete building and room references before offering name fragments.
CampusMapSearchResult matchCampusMapPlaces(
  String query, {
  required Map<String, CampusMapSearchBuilding> buildings,
  required Iterable<CampusMapRoom> rooms,
  Map<({String building, String floor, String number}), List<String>>
      roomAliases =
      const {},
}) {
  // Preserve a separator between a numeric room and a following floor, e.g.
  // `701 7F` or `B205 B2F`; otherwise whitespace folding makes them ambiguous.
  final normalized = normalizeCampusMapSearchText(
    query.replaceAll(
      RegExp(
        r'(?<=[0-9０-９])\s+(?=(?:[bBｂＢ][0-9０-９]+[fFｆＦ樓]|[rRｒＲ][0-9０-９]+|[0-9０-９]+[fFｆＦ樓mMｍＭ]))',
      ),
      '/',
    ),
  );
  if (normalized.isEmpty) return const CampusMapSearchResult([]);

  final exact = <(String, String?), CampusMapSearchMatch>{};
  final zeroPaddingFallback = <(String, String?), CampusMapSearchMatch>{};
  final subrooms = <(String, String?), CampusMapSearchMatch>{};
  final suggestions = <(String, String?), CampusMapSearchMatch>{};
  final qualified = <String, Set<String>>{};
  for (final entry in buildings.entries) {
    final code = entry.key;
    final building = entry.value;
    final names = _searchTerms([code, building.name, ...building.aliases]);
    final match = (buildingCode: code, buildingName: building.name, room: null);
    if (names.contains(normalized)) {
      exact[(code, null)] = match;
    } else if (names.any((name) => name.contains(normalized))) {
      suggestions[(code, null)] = match;
    }

    qualified[code] = {
      for (final name in names)
        if (normalized.startsWith(name) && normalized.length > name.length)
          _unwrap(
            normalized
                .substring(name.length)
                .replaceFirst(_leadingSeparator, ''),
          ),
      for (final name in names)
        if (normalized.endsWith(name) && normalized.length > name.length)
          _unwrap(
            normalized
                .substring(0, normalized.length - name.length)
                .replaceFirst(_trailingSeparator, ''),
          ),
    }..remove('');
  }

  for (final room in rooms) {
    final qualifiedParts = qualified[room.buildingCode];
    if (qualifiedParts == null) continue;
    final parts = <String>{};
    for (final part in qualifiedParts) {
      final floorQuery = _floorQuery(part);
      if (floorQuery == null) {
        parts.add(part);
      } else if (floorQuery.floor == room.floor.code.toLowerCase()) {
        parts.add(floorQuery.term);
      }
    }
    final aliases =
        roomAliases[(
          building: room.buildingCode,
          floor: room.floor.code,
          number: room.number,
        )];
    final names = _searchTerms([room.nameZh, room.nameEn, ...?aliases]);
    final number = normalizeCampusMapSearchText(room.number);
    final mainNumber = _subroomNumber.firstMatch(number)?.group(1);
    final match = (
      buildingCode: room.buildingCode,
      buildingName: room.buildingName,
      room: room,
    );
    final key = (room.buildingCode, room.id);
    if (names.contains(normalized) ||
        parts.any(names.contains) ||
        _matchesNumber(normalized, number) ||
        parts.any((part) => _matchesNumber(part, number))) {
      exact[key] = match;
    } else if (parts.any(
      (part) => _matchesZeroPaddedNumber(part, number),
    )) {
      zeroPaddingFallback[key] = match;
    } else if (mainNumber != null &&
        parts.any((part) => _matchesNumber(part, mainNumber))) {
      subrooms[key] = match;
    } else if (names.any(
      (name) =>
          _isNameFragment(normalized, name) ||
          parts.any((part) => _isNameFragment(part, name)),
    )) {
      suggestions[key] = match;
    }
  }

  final complete = exact.isNotEmpty ? exact : zeroPaddingFallback;
  final partial = subrooms.isNotEmpty ? subrooms : suggestions;
  final matches = (complete.isNotEmpty ? complete : partial).values.toList()
    ..sort(_compareMatches);
  return CampusMapSearchResult(matches, isExact: complete.isNotEmpty);
}

final _leadingSeparator = RegExp(r'^[_/-]+');
final _trailingSeparator = RegExp(r'[_/-]+$');
final _roomNumber = RegExp(r'^[a-z0-9-]*[0-9][a-z0-9-]*室?$');
final _numericRoomNumber = RegExp(r'^0*([0-9]+)$');
final _subroomNumber = RegExp(r'^([0-9]+)-[0-9]+$');
final _whitespace = RegExp(r'\s+');
final _floorPrefix = RegExp(r'^((?:b\d+(?:f|樓)|r\d+|\d+(?:f|樓|m)))[_/-]*(.+)$');
final _floorSuffix = RegExp(
  r'^(.+?)(?:[_/-]+|(?<=[^0-9]))((?:b\d+(?:f|樓)|r\d+|\d+(?:f|樓|m)))$',
);

({String floor, String term})? _floorQuery(String part) {
  final prefix = _floorPrefix.firstMatch(part);
  final suffix = prefix == null ? _floorSuffix.firstMatch(part) : null;
  if (prefix == null && suffix == null) return null;
  final floor = prefix?.group(1) ?? suffix!.group(2)!;
  final term = prefix?.group(2) ?? suffix!.group(1)!;
  final code = floor.endsWith('樓')
      ? floor.startsWith('b')
            ? floor.substring(0, floor.length - 1)
            : '${floor.substring(0, floor.length - 1)}f'
      : floor.startsWith('b') && floor.endsWith('f')
      ? floor.substring(0, floor.length - 1)
      : floor;
  return (floor: code, term: _unwrap(term));
}

Set<String> _searchTerms(Iterable<String> values) => {
  for (final value in values) normalizeCampusMapSearchText(value),
}..remove('');

bool _matchesNumber(String query, String number) =>
    number.isNotEmpty && (query == number || query == '$number室');

bool _matchesZeroPaddedNumber(String query, String number) {
  final digits = query.endsWith('室')
      ? query.substring(0, query.length - 1)
      : query;
  final numericQuery = _numericRoomNumber.firstMatch(digits)?.group(1);
  return numericQuery != null &&
      numericQuery == _numericRoomNumber.firstMatch(number)?.group(1);
}

bool _isNameFragment(String query, String name) =>
    !_roomNumber.hasMatch(query) && name.contains(query);

int _compareMatches(CampusMapSearchMatch a, CampusMapSearchMatch b) {
  final byBuilding = a.buildingName.compareTo(b.buildingName);
  if (byBuilding != 0) return byBuilding;
  final byCode = a.buildingCode.compareTo(b.buildingCode);
  if (byCode != 0) return byCode;
  final byFloor = (a.room?.floor.order ?? 0).compareTo(
    b.room?.floor.order ?? 0,
  );
  if (byFloor != 0) return byFloor;
  final byNumber = (a.room?.number ?? '').compareTo(b.room?.number ?? '');
  return byNumber == 0
      ? (a.room?.id ?? '').compareTo(b.room?.id ?? '')
      : byNumber;
}

/// Folds full-width ASCII and case while preserving punctuation inside fields.
String normalizeCampusMapSearchText(String value) => _unwrap(
  String.fromCharCodes(
    value.runes.map(
      (rune) => switch (rune) {
        >= 0xff01 && <= 0xff5e => rune - 0xfee0,
        0x3000 => 0x20,
        _ => rune,
      },
    ),
  ).toLowerCase().replaceAll(_whitespace, ''),
);

String _unwrap(String value) {
  while (value.startsWith('(') && value.endsWith(')')) {
    var depth = 1;
    var end = 1;
    for (; end < value.length; end++) {
      if (value[end] == '(') depth++;
      if (value[end] == ')') depth--;
      if (depth == 0) break;
    }
    if (end != value.length - 1) break;
    value = value.substring(1, end);
  }
  return value;
}
