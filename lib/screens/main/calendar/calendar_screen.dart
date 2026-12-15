import 'package:flutter/material.dart' as legacy_material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:tattoo/database/database.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/screens/main/calendar/calendar_providers.dart';
import 'package:tattoo/utils/auto_spacing.dart';

final _dateFormatter = DateFormat('yyyy-MM-dd');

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

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  static const _yearSpan = 5;

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = .now();
  DateTime _selectedDay = .now();
  DateTimeRange _range = _threeMonthWindow(.now());
  final DateTime _firstDay = DateTime(DateTime.now().year - _yearSpan, 1, 1);
  final DateTime _lastDay = DateTime(DateTime.now().year + _yearSpan, 12, 31);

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
            onPressed: _isOnToday() ? null : _goToToday,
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

  bool _isOnToday() {
    final today = DateTime.now();
    return _focusedDay.year == today.year &&
        _focusedDay.month == today.month &&
        isSameDay(_selectedDay, today);
  }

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

  Widget _buildBody(Map<DateTime, List<CalendarEvent>> eventsMap) {
    final theme = Theme.of(context);
    final bars = _CalendarBars(eventsMap);
    final selectedKey = DateTime(
      _selectedDay.year,
      _selectedDay.month,
      _selectedDay.day,
    );
    final selectedEvents = eventsMap[selectedKey] ?? const [];

    return Column(
      children: [
        // TODO: Remove with the legacy TableCalendar dependency.
        legacy_material.Material(
          type: legacy_material.MaterialType.transparency,
          child: TableCalendar<CalendarEvent>(
            firstDay: _firstDay,
            lastDay: _lastDay,
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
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
            onPageChanged: (newFocusedDay) {
              setState(() {
                _focusedDay = newFocusedDay;
                if (newFocusedDay.isBefore(_range.start) ||
                    !newFocusedDay.isBefore(_range.end)) {
                  _range = _threeMonthWindow(newFocusedDay);
                }
              });
            },
            eventLoader: (day) =>
                eventsMap[DateTime(day.year, day.month, day.day)] ?? const [],
            calendarFormat: _calendarFormat,
            // 上下滑動直接切換月曆與週曆，略過雙週模式。
            availableCalendarFormats: const {
              CalendarFormat.month: '月',
              CalendarFormat.week: '週',
            },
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
              prioritizedBuilder: (_, day, focus) => _DayCell(
                day: day,
                outside: day.month != focus.month,
                selected: isSameDay(day, _selectedDay),
                dark: theme.brightness == Brightness.dark,
              ),
              markerBuilder: (_, day, events) => events.isEmpty
                  ? const SizedBox.shrink()
                  : bars.render(day, theme.colorScheme.primary),
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Expanded(
          child: ListView.builder(
            itemCount: selectedEvents.length,
            itemBuilder: (context, index) {
              final event = selectedEvents[index];
              final start = _dateFormatter.format(event.start);
              final end = _dateFormatter.format(event.displayEndDate);
              final subtitle = start == end ? start : '$start – $end';

              return ListTile(
                title: Text((event.title ?? t.general.unknown).spaced),
                subtitle: Text(subtitle),
                trailing: switch (event.place) {
                  final place? => ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: Text(
                      place.spaced,
                      overflow: .ellipsis,
                      textAlign: .end,
                    ),
                  ),
                  _ => null,
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

const _weekendColor = Color(0xFFE85A5A);

/// 行事曆日期格子：日期數字 + 最多 5 個事件膠囊。
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.outside,
    required this.selected,
    required this.dark,
  });

  final DateTime day;
  final bool outside;
  final bool selected;
  final bool dark;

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
                // 今日藍色，週末紅色
                color: weekend ? _weekendColor : (today ? Colors.blue : null),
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

/// Keep each event on the same row throughout a week, without reordering
/// the provider's lists used by the agenda.
class _CalendarBars {
  _CalendarBars(this.events);

  final Map<DateTime, List<CalendarEvent>> events;
  final _weeks = <DateTime, _WeekLayout>{};

  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  // 與 Provider 的分日規則一致：結束日早於開始日時，只顯示在開始日。
  DateTime _endDay(CalendarEvent event) {
    final start = _day(event.start);
    final end = _day(event.displayEndDate);
    return end.isBefore(start) ? start : end;
  }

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
    // 先開始的事件先佔位，同日起始時優先排列跨日較長的事件。
    // 起訖日相同時用 portalId 固定順序，避免重新載入後換排。
    final sorted = unique.values.toList()
      ..sort((a, b) {
        final start = _day(a.start).compareTo(_day(b.start));
        if (start != 0) return start;
        final end = _endDay(b).compareTo(_endDay(a));
        return end != 0 ? end : a.portalId.compareTo(b.portalId);
      });
    // 每天最多 5 個膠囊，避免格子塞爆。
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

  Widget render(DateTime day, Color color) {
    // 週日為週首（第 0 欄），週六為週末（第 6 欄）。
    final column = day.weekday % 7;
    final sunday = DateTime(day.year, day.month, day.day - column);
    final week = _weeks.putIfAbsent(sunday, () => _layout(sunday));
    return Positioned.fill(
      top: 24,
      child: Column(
        children: [
          for (final event in week.rows[column])
            if (event == null)
              const SizedBox(height: 4.2)
            else
              _bar(
                color,
                column == 0 || isSameDay(day, event.start),
                column == 6 || isSameDay(day, _endDay(event)),
              ),
          // 這天有事件放不下時，在橫條下方畫一個灰點提示。
          if (week.hidden[column] > 0)
            Container(
              width: 4,
              height: 4,
              margin: const EdgeInsets.only(top: 1),
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  /// 事件膠囊：支援跨日連貫顯示。
  Widget _bar(Color color, bool start, bool end) {
    // 單日事件：兩側都圓。
    // 開始日或週首：左圓，往右延伸。
    // 結束日或週末：右圓，往左延伸。
    // 中間段：無圓角，左右延伸（看起來像一條連續條）。
    const round = Radius.circular(2.1);
    return Container(
      height: 3.15,
      margin: EdgeInsets.only(
        left: start ? 4 : 0,
        right: end ? 4 : 0,
        bottom: 1.05,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.horizontal(
          left: start ? round : Radius.zero,
          right: end ? round : Radius.zero,
        ),
      ),
    );
  }
}
