part of 'calendar_screen.dart';

/// 一週的排版結果：每天每列放的事件，以及每天因為放不下而被藏起來的事件數。
typedef _WeekLayout = ({
  List<List<CalendarEvent?>> rows,
  List<List<CalendarEvent>> dots,
  List<int> hidden,
});

/// 管理同一批校曆事件的配色、假日判斷及各週的橫條位置。
///
/// Keep each event on the same row throughout a week, without reordering
/// the provider's lists used by the agenda.
class _CalendarBars {
  /// 依校方事件 ID 去重，辨識假日與共線事件，再為重疊的事件分配顏色。
  _CalendarBars(this.events) {
    // 同一事件會出現在多天，依校方 ID 去重後，整個三個月視窗一起分色。
    // 不按週重新分色，跨週事件即使換排，上下兩區仍共用同一個顏色。
    final unique = {
      for (final list in events.values)
        for (final event in list) event.portalId: event,
    };
    final sorted = unique.values.toList()..sort(_compareBars);
    final groups = <(DateTime, DateTime, int), int>{};
    final active = <int, DateTime>{};
    for (final event in sorted) {
      final id = event.portalId;
      final start = _day(event.start);
      final end = _endDay(event);
      final title = event.title?.trim() ?? '';
      if (event.allDay && _holiday.hasMatch(title)) {
        _holidays.add(id);
        continue;
      }

      // 只合併同類、同起訖的跨日橫條。單日活動各畫一點，列表仍逐筆顯示。
      if (start != end) {
        final key = (start, end, _category(title));
        final first = groups.putIfAbsent(key, () => id);
        if (first != id) {
          _colors[id] = _colors[first]!;
          _merged.add(id);
          continue;
        }
      }

      // 結束日當天仍占用顏色，隔天才能重用。相同資料每次從相同位置找色。
      active.removeWhere((_, last) => last.isBefore(start));
      var index = _preferredColor(_duration(event));
      if (active.containsKey(index)) {
        // 只有撞色才從 ID 取餘數開始繞一圈。六色全滿就保留偏好色。
        for (var i = 0; i < _palette.length; i++) {
          final candidate = (id + i) % _palette.length;
          if (!active.containsKey(candidate)) {
            index = candidate;
            break;
          }
        }
      }
      _colors[id] = index;
      // 六色全滿時可能有兩筆共用一色，直到較晚結束的那筆結束才釋放。
      final last = active[index];
      if (last == null || end.isAfter(last)) active[index] = end;
    }
  }

  final _colors = <int, int>{};
  final _merged = <int>{};
  final _holidays = <int>{};

  // 校方沒有提供放假欄位。僅比對完整假日名稱，避免將「補行上班」、
  // 限定身分的補假或含有補課說明的校務公告一起藏掉。
  static final _holiday = RegExp(
    r'^(?:(?:開國紀念日|和平紀念日|兒童節、清明節|兒童節|清明節|端午節|中秋節|國慶日|教師節|光復節|行憲紀念日|勞動節|小年夜|除夕|春節|農曆新年)'
    r'(?:遇例假補假|補假|調整放假|放假一天)?|中秋假|調整放假|功能性調整放假|除夕前一日遇上班日調整放假)$',
  );

  /// 當天只要有一筆符合假日規則的全天事件，日期就標紅。
  bool isHoliday(DateTime day) =>
      events[_day(day)]?.any((e) => _holidays.contains(e.portalId)) ?? false;

  // 分類只用來判斷能否共用橫條，不替特定類別保留顏色。
  static final _exam = RegExp('考試|會考|鑑定考|測驗|競試');
  static final _course = RegExp('預選|選課|加選|退選|撤選');
  static final _fee = RegExp('註冊|學雜費|學費|繳費');

  /// 依標題辨識考試、選課或繳費類別，未匹配者歸入同一個其他類別。
  int _category(String title) {
    if (_exam.hasMatch(title)) return 1;
    if (_course.hasMatch(title)) return 2;
    if (_fee.hasMatch(title)) return 3;
    return 0;
  }

  /// 起訖日都算一天。只用年月日換算，避免日光節約時間讓一天少算一小時。
  int _duration(CalendarEvent event) {
    final start = event.start;
    final end = _endDay(event);
    return DateTime.utc(
          end.year,
          end.month,
          end.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
        1;
  }

  /// 依歷年校曆常重疊的天數分組，讓長度相近的事件優先使用相同色系。
  int _preferredColor(int days) => switch (days) {
    1 => 0,
    <= 9 => 1,
    <= 12 => 2,
    <= 14 => 3,
    <= 18 => 4,
    _ => 5,
  };

  /// 下方列表：跨日較長的排前面，再依全天、開始時間、校方 ID 排序。
  int compareAgenda(CalendarEvent a, CalendarEvent b) {
    final span = _duration(b).compareTo(_duration(a));
    if (span != 0) return span;
    if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
    final start = a.start.compareTo(b.start);
    return start != 0 ? start : a.portalId.compareTo(b.portalId);
  }

  // 先開始的事件先佔位，同日起始時優先排列跨日較長的事件。
  /// 起訖日相同時用 portalId 固定順序，避免重新載入後換排。
  int _compareBars(CalendarEvent a, CalendarEvent b) {
    final start = _day(a.start).compareTo(_day(b.start));
    if (start != 0) return start;
    final end = _endDay(b).compareTo(_endDay(a));
    return end != 0 ? end : a.portalId.compareTo(b.portalId);
  }

  final Map<DateTime, List<CalendarEvent>> events;
  final _weeks = <DateTime, _WeekLayout>{};

  /// 去除時分秒，讓日期與事件資料表的本地午夜索引一致。
  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  /// 與 Provider 的分日規則一致：結束日早於開始日時，只顯示在開始日。
  DateTime _endDay(CalendarEvent event) {
    final start = _day(event.start);
    final end = _day(event.displayEndDate);
    return end.isBefore(start) ? start : end;
  }

  /// 從週日開始安排七天的標記，跨日事件固定在同一排，放不下時逐日記錄。
  _WeekLayout _layout(DateTime sunday) {
    final days = List.generate(
      7,
      (i) => DateTime(sunday.year, sunday.month, sunday.day + i),
    );
    // 去重複：同一個跨日事件會出現在多天，用 portalId 只排一次。
    final unique = {
      for (final day in days)
        for (final event in events[day] ?? const <CalendarEvent>[])
          event.portalId: event,
    };
    final sorted =
        unique.values
            .where(
              (e) =>
                  !_holidays.contains(e.portalId) &&
                  !_merged.contains(e.portalId),
            )
            .toList()
          ..sort(_compareBars);
    // 每天共用 5 排，單日事件由第一筆占一排，其餘圓點排在同一列。
    final rows = List.generate(7, (_) => List<CalendarEvent?>.filled(5, null));
    final dots = List.generate(7, (_) => <CalendarEvent>[]);
    // 放不下的事件不畫橫條，改在它跨過的每一天記一筆，用來顯示提示點。
    final hidden = List.filled(7, 0);
    for (final event in sorted) {
      // 找出事件開始日與結束日，超出本週的部分截到週首或週末。
      final first = days.indexWhere((d) => isSameDay(d, event.start));
      final end = _endDay(event);
      final last = days.indexWhere((d) => isSameDay(d, end));
      // 用實際起訖日判斷，避免把本週只露出一天的跨日橫條當成圓點。
      final singleDay = first >= 0 && first == last;
      if (singleDay && dots[first].isNotEmpty) {
        if (dots[first].length < 5) {
          dots[first].add(event);
        } else {
          hidden[first]++;
        }
        continue;
      }
      final from = first < 0 ? 0 : first;
      final to = last < 0 ? 7 : last + 1;
      final cells = rows.sublist(from, to);
      var placed = false;
      for (var row = 0; row < 5; row++) {
        if (cells.any((cell) => cell[row] != null)) continue;
        for (final cell in cells) {
          cell[row] = event;
        }
        if (singleDay) dots[first].add(event);
        placed = true;
        break;
      }
      if (!placed) {
        for (var i = from; i < to; i++) {
          hidden[i]++;
        }
      }
    }
    return (rows: rows, dots: dots, hidden: hidden);
  }

  static const _palette = [
    Color(0xFF4385E5),
    Color(0xFF38B779),
    Color(0xFFF39A38),
    Color(0xFF9870DC),
    Color(0xFFEF6370),
    Color(0xFF27B5C8),
  ];

  /// 取得橫條和列表共用的顏色，假日固定用紅色，其餘顏色在深色模式下提亮。
  Color eventColor(CalendarEvent event, bool dark) {
    if (_holidays.contains(event.portalId)) return _weekendColor;
    final color = _palette[_colors[event.portalId]!];
    return dark ? Color.lerp(color, Colors.white, 0.24)! : color;
  }

  /// 依日期取得當週排版，繪製當天最多五排標記及超量提示點。
  Widget render(DateTime day, {required bool dark}) {
    // 週日為週首（第 0 欄），週六為週末（第 6 欄）。
    final column = day.weekday % 7;
    final sunday = DateTime(day.year, day.month, day.day - column);
    final week = _weeks.putIfAbsent(sunday, () => _layout(sunday));
    final dots = week.dots[column];
    return Positioned.fill(
      top: 23,
      child: Column(
        children: [
          for (final event in week.rows[column])
            if (event == null)
              const SizedBox(height: 5)
            else if (event == dots.firstOrNull)
              // 單日圓點水平置中，每筆沿用下方事件卡片的顏色。
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 3,
                children: [
                  for (final dot in dots)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: eventColor(dot, dark),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              )
            else
              _bar(
                eventColor(event, dark),
                isSameDay(day, event.start),
                isSameDay(day, _endDay(event)),
              ),
          // 這天有事件放不下時，在橫條下方畫一個灰點提示。
          if (week.hidden[column] > 0)
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  /// 日期格中央是事件的真正起訖點，跨週時線段延伸到格子邊緣，不補畫端點。
  Widget _bar(Color color, bool start, bool end) {
    return SizedBox(
      height: 5,
      child: Row(
        children: [
          Expanded(child: Container(height: 2, color: start ? null : color)),
          if (start || end)
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // 跨日事件的開始日畫實心，結束日畫空心。
                color: start ? color : null,
                border: Border.all(color: color, width: 1.3),
              ),
            ),
          Expanded(child: Container(height: 2, color: end ? null : color)),
        ],
      ),
    );
  }
}
