import 'package:flutter/material.dart' as legacy_material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:tattoo/database/database.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/screens/main/calendar/calendar_providers.dart';
import 'package:tattoo/utils/auto_spacing.dart';
import 'package:tattoo/utils/localized.dart';

final _dateFormatter = DateFormat('yyyy-MM-dd');

/// 依聚焦日期取得前月、當月與次月的查詢範圍，包含起點、不包含終點。
///
/// Returns a half-open [DateTimeRange] `[start, end)` covering the month
/// before [focus], the focus month, and the month after — three months total.
///
/// `start` is the first instant of the previous month; `end` is the first
/// instant of the month two months after [focus] (exclusive). The DB query
/// in [CalendarRepository] uses the same half-open convention.
DateTimeRange _threeMonthWindow(DateTime focus) {
  return DateTimeRange(
    start: DateTime(focus.year, focus.month - 1, 1),
    end: DateTime(focus.year, focus.month + 2, 1),
  );
}

/// 校園行事曆頁面，提供月曆與週曆，並列出選取日的校務事件。
class CalendarScreen extends ConsumerStatefulWidget {
  /// 建立行事曆頁面，事件資料由頁面內的 Provider 提供。
  const CalendarScreen({super.key});

  /// 為這個頁面建立獨立的日期選取與瀏覽狀態。
  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

/// 管理選取日、目前顯示的日期、月週模式及事件查詢範圍。
class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  static const _yearSpan = 5;

  // 同一批快取資料只排一次。切換日期、月週或深色模式時沿用原本的配色。
  _CalendarBars? _bars;

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = .now();
  DateTime _selectedDay = .now();
  DateTimeRange _range = _threeMonthWindow(.now());
  final DateTime _firstDay = DateTime(DateTime.now().year - _yearSpan, 1, 1);
  final DateTime _lastDay = DateTime(DateTime.now().year + _yearSpan, 12, 31);

  /// 監聽查詢範圍內的事件，組合「回到今天」按鈕與行事曆內容。
  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(calendarEventsProvider(_range));

    final badgeColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey.shade200
        : Colors.grey.shade800;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 34,
        actions: [
          IconButton(
            // 日期方框只負責顯示今天的日期，點擊範圍由 IconButton 提供。
            icon: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(
                  color: badgeColor.withValues(alpha: 0.85),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: FittedBox(
                child: Text(
                  '${DateTime.now().day}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ),
            tooltip: t.calendar.today,
            onPressed: _goToToday,
          ),
        ],
      ),
      body: eventsAsync.when(
        skipLoadingOnReload: true,
        data: _buildBody,
        loading: () => _buildBody(const {}),
        // Network errors are absorbed in CalendarRepository.watchCalendarEvents,
        // so this path only fires on rare DB failures the user can't act on.
        // Match the about_screen pattern: silently degrade to an empty calendar.
        error: (_, _) => _buildBody(const {}),
      ),
    );
  }

  /// 保留月週模式，將選取日與畫面焦點移回今天，必要時更新查詢範圍。
  void _goToToday() {
    final today = DateTime.now();
    setState(() {
      _selectedDay = today;
      _focusedDay = today;
      if (today.isBefore(_range.start) || !today.isBefore(_range.end)) {
        _range = _threeMonthWindow(today);
      }
    });
  }

  /// 讓上方日曆與下方列表共用事件配色，並依選取日整理列表。
  Widget _buildBody(Map<DateTime, List<CalendarEvent>> eventsMap) {
    final theme = Theme.of(context);
    if (!identical(_bars?.events, eventsMap)) {
      _bars = _CalendarBars(eventsMap);
    }
    final bars = _bars!;
    final selectedKey = DateTime(
      _selectedDay.year,
      _selectedDay.month,
      _selectedDay.day,
    );
    // 下方保留每一筆資料，假日與共用橫條的事件也可以在這裡查看。
    final selectedEvents = <CalendarEvent>[...?eventsMap[selectedKey]]
      ..sort(bars.compareAgenda);

    return Column(
      children: [
        // TODO: Remove with the legacy TableCalendar dependency.
        legacy_material.Material(
          type: legacy_material.MaterialType.transparency,
          child: TableCalendar<CalendarEvent>(
            firstDay: _firstDay,
            lastDay: _lastDay,
            focusedDay: _focusedDay,
            // 只標示使用者選取的日期，翻頁不會自動改選。
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            // 點選日期時同步更新選取日、畫面焦點與必要的查詢範圍。
            onDaySelected: (newSelectedDay, newFocusedDay) {
              setState(() {
                _selectedDay = newSelectedDay;
                _focusedDay = newFocusedDay;
                if (newSelectedDay.isBefore(_range.start) ||
                    !newSelectedDay.isBefore(_range.end)) {
                  _range = _threeMonthWindow(newSelectedDay);
                }
              });
            },
            // 翻頁時保留選取日，焦點超出目前範圍才切換資料訂閱。
            onPageChanged: (newFocusedDay) {
              setState(() {
                _focusedDay = newFocusedDay;
                if (newFocusedDay.isBefore(_range.start) ||
                    !newFocusedDay.isBefore(_range.end)) {
                  _range = _threeMonthWindow(newFocusedDay);
                }
              });
            },
            // 用本地午夜作為索引，取得該日所有事件。
            eventLoader: (day) =>
                eventsMap[DateTime(day.year, day.month, day.day)] ?? const [],
            calendarFormat: _calendarFormat,
            // 上下滑動直接切換月曆與週曆，略過雙週模式。
            availableCalendarFormats: const {
              CalendarFormat.month: '月',
              CalendarFormat.week: '週',
            },
            // 將日曆手勢切換的模式同步到下方面板。
            onFormatChanged: (format) {
              setState(() => _calendarFormat = format);
            },
            rowHeight: 52.5,
            daysOfWeekHeight: 18.5,
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
              weekendStyle: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: _weekendColor,
              ),
            ),
            headerStyle: const HeaderStyle(
              titleCentered: true,
              formatButtonVisible: false,
            ),
            calendarBuilders: CalendarBuilders<CalendarEvent>(
              // 自訂日期數字、假日顏色與選取框，事件標記另行繪製。
              prioritizedBuilder: (_, day, focus) => _DayCell(
                day: day,
                holiday: bars.isHoliday(day),
                outside: day.month != focus.month,
                selected: isSameDay(day, _selectedDay),
                dark: theme.brightness == Brightness.dark,
              ),
              // 有事件的日期才需要查找當週排版並繪製標記。
              markerBuilder: (_, day, events) => events.isEmpty
                  ? const SizedBox.shrink()
                  : bars.render(day, dark: theme.brightness == Brightness.dark),
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Expanded(child: _agenda(selectedEvents, bars)),
      ],
    );
  }

  /// 下方事件面板：月曆往上滑收成週曆，週曆的列表滑到頂再下拉才展開。
  Widget _agenda(List<CalendarEvent> events, _CalendarBars bars) {
    final theme = Theme.of(context);
    final month = _calendarFormat == CalendarFormat.month;
    final locale = Localizations.localeOf(context).toString();

    var drag = 0.0;
    return legacy_material.GestureDetector(
      behavior: legacy_material.HitTestBehavior.opaque,
      // 月模式由面板接手手勢；週模式有事件時，讓列表先處理捲動。
      onVerticalDragStart: (_) => drag = 0,
      // 累積這次拖曳的垂直位移，向上為負、向下為正。
      onVerticalDragUpdate: (details) => drag += details.delta.dy,
      // 放開手指時依位移或甩動速度判斷是否切換月週模式。
      onVerticalDragEnd: (details) {
        final speed = details.primaryVelocity ?? 0;
        if (month && (drag < -32 || speed < -50)) {
          setState(() => _calendarFormat = CalendarFormat.week);
        } else if (!month && (drag > 32 || speed > 50)) {
          setState(() => _calendarFormat = CalendarFormat.month);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child:
              legacy_material.NotificationListener<
                legacy_material.ScrollNotification
              >(
                // Android 會送出超出邊界的通知，iOS 則允許捲動位置暫時小於 0。
                // 只處理手指下拉，避免列表慣性回彈時誤切回月曆。
                onNotification: (n) {
                  if (month || n.depth != 0) return false;
                  final pull =
                      n is legacy_material.OverscrollNotification &&
                      n.dragDetails != null &&
                      n.overscroll < -10;
                  final bounce =
                      n is legacy_material.ScrollUpdateNotification &&
                      n.dragDetails != null &&
                      n.metrics.pixels < n.metrics.minScrollExtent - 10;
                  if (pull || bounce) {
                    setState(() => _calendarFormat = CalendarFormat.month);
                  }
                  return false;
                },
                child: legacy_material.ListView.builder(
                  key: ValueKey((_selectedDay, month)),
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                  physics: month || events.isEmpty
                      ? const legacy_material.NeverScrollableScrollPhysics()
                      : null,
                  itemCount: events.length + 1,
                  // 第一列顯示選取日期，其餘列依序顯示事件卡片。
                  itemBuilder: (context, index) {
                    // 日期標題跟列表一起捲動，螢幕高度不足時也不會擠壓事件卡片。
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_selectedDay.day}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              DateFormat.E(locale).format(_selectedDay),
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      );
                    }
                    final event = events[index - 1];
                    return _eventRow(
                      event,
                      bars.eventColor(
                        event,
                        theme.brightness == Brightness.dark,
                      ),
                    );
                  },
                ),
              ),
        ),
      ),
    );
  }

  /// 唯讀校曆：左側色條對應上方標記，右側保留完整標題、起訖時間與地點。
  Widget _eventRow(CalendarEvent event, Color color) {
    final theme = Theme.of(context);
    final start = event.start;
    final end = event.displayEndDate.isBefore(start)
        ? start
        : event.displayEndDate;
    final first = _dateFormatter.format(start);
    final last = _dateFormatter.format(end);
    final time = DateFormat.Hm();
    final timeLabel = event.allDay
        ? '${localized("全天", "All day")} · ${first == last ? first : "$first – $last"}'
        : first == last
        ? '$first · ${time.format(start)} – ${time.format(end)}'
        : '$first ${time.format(start)} – $last ${time.format(end)}';
    final place = event.place?.trim();
    final title = event.title?.trim();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
      ),
      child: Stack(
        children: [
          // 色條上下各留 14，長標題換行時跟著卡片高度延伸。
          Positioned(
            left: 14,
            top: 14,
            bottom: 14,
            width: 3.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 16, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (title == null || title.isEmpty ? t.general.unknown : title)
                      .spaced,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  place == null || place.isEmpty
                      ? timeLabel
                      : '$timeLabel · ${place.spaced}',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _weekendColor = Color(0xFFE85A5A);

/// 行事曆日期格子：日期數字 + 最多 5 個事件標記。
class _DayCell extends StatelessWidget {
  /// 接收單日的顯示狀態，讓日期格不必自行查詢事件。
  const _DayCell({
    required this.day,
    required this.outside,
    required this.holiday,
    required this.selected,
    required this.dark,
  });

  final DateTime day;
  final bool outside;
  final bool holiday;
  final bool selected;
  final bool dark;

  /// 繪製日期數字與選取框，週末和假日的紅色優先於今日的藍色。
  @override
  Widget build(BuildContext context) {
    final today = isSameDay(day, DateTime.now());
    final weekend = day.weekday >= DateTime.saturday;
    return Container(
      alignment: Alignment.topCenter,
      padding: const EdgeInsets.only(top: 2.5),
      // 選中框（依深色模式用不同灰）
      foregroundDecoration: selected
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: dark ? Colors.grey.shade600 : Colors.grey.shade400,
                width: 1.5,
              ),
            )
          : null,
      child: Opacity(
        // 月外日淡化
        opacity: outside ? 0.4 : 1,
        child: SizedBox(
          height: 19,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 13.125,
                // 選中 / 今日加粗
                fontWeight: selected || today
                    ? FontWeight.w600
                    : FontWeight.w500,
                // 今日藍色，週末與假日紅色
                color: weekend || holiday
                    ? _weekendColor
                    : (today ? Colors.blue : null),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 一週的排版結果：每天每列放的事件，以及每天因為放不下而被藏起來的事件數。
typedef _WeekLayout = ({List<List<CalendarEvent?>> rows, List<int> hidden});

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
    // 每天最多 5 個標記，避免格子塞爆。
    final rows = List.generate(7, (_) => List<CalendarEvent?>.filled(5, null));
    // 放不下的事件不畫橫條，改在它跨過的每一天記一筆，用來顯示提示點。
    final hidden = List.filled(7, 0);
    for (final event in sorted) {
      // 找出事件開始日與結束日，超出本週的部分截到週首或週末。
      final first = days.indexWhere((d) => isSameDay(d, event.start));
      final end = _endDay(event);
      final last = days.indexWhere((d) => isSameDay(d, end));
      final from = first < 0 ? 0 : first;
      final to = last < 0 ? 7 : last + 1;
      final cells = rows.sublist(from, to);
      var placed = false;
      for (var row = 0; row < 5; row++) {
        if (cells.any((cell) => cell[row] != null)) continue;
        for (final cell in cells) {
          cell[row] = event;
        }
        placed = true;
        break;
      }
      if (!placed) {
        for (var i = from; i < to; i++) {
          hidden[i]++;
        }
      }
    }
    return (rows: rows, hidden: hidden);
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
    return Positioned.fill(
      top: 23,
      child: Column(
        children: [
          for (final event in week.rows[column])
            if (event == null)
              const SizedBox(height: 5)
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
                // 開始日與單日事件畫實心，只有跨日事件的結束日畫空心。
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
