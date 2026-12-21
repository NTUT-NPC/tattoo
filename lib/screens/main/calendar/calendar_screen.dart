// TableCalendar's ink effects require a legacy Material ancestor.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy_material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:tattoo/database/database.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/screens/main/calendar/calendar_providers.dart';
import 'package:tattoo/utils/auto_spacing.dart';

part 'calendar_event_markers.dart';

final _dateFormatter = DateFormat('yyyy-MM-dd');
final _monthDayFormatter = DateFormat('MM-dd');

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
  static const double _expandThreshold = 15;

  // Android 列表到頂後，手指在這次拖曳中繼續下拉的距離。
  double _pullDistance = 0;

  static const _yearSpan = 5;

  // 同一批快取資料只排一次。切換日期、月週或深色模式時沿用原本的配色。
  _CalendarBars? _bars;

  CalendarFormat _calendarFormat = .month;
  DateTime _focusedDay = .now();
  DateTime _selectedDay = .now();
  DateTimeRange _range = _threeMonthWindow(.now());
  final DateTime _firstDay = DateTime(DateTime.now().year - _yearSpan, 1, 1);
  final DateTime _lastDay = DateTime(DateTime.now().year + _yearSpan, 12, 31);

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(calendarEventsProvider(_range));

    final badgeColor = Theme.of(context).brightness == .dark
        ? Colors.grey.shade200
        : Colors.grey.shade800;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.nav.calendar),
        actions: [
          IconButton(
            icon: Container(
              width: 20,
              height: 20,
              alignment: .center,
              decoration: BoxDecoration(
                border: .all(
                  color: badgeColor.withValues(alpha: 0.85),
                  width: 1.5,
                ),
                borderRadius: .circular(5),
              ),
              child: FittedBox(
                child: Text(
                  '${DateTime.now().day}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: .w700,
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
          type: .transparency,
          child: TableCalendar<CalendarEvent>(
            locale: Localizations.localeOf(context).toString(),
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
            availableCalendarFormats: const {.month: '月', .week: '週'},
            onFormatChanged: (format) {
              setState(() => _calendarFormat = format);
            },
            rowHeight: 52.5,
            daysOfWeekHeight: 18.5,
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(fontSize: 11.5, fontWeight: .w600),
              weekendStyle: TextStyle(
                fontSize: 11.5,
                fontWeight: .w600,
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
                isHoliday: bars.isHoliday(day),
                isOutside: day.month != focus.month,
                isSelected: isSameDay(day, _selectedDay),
                isDark: theme.brightness == .dark,
              ),
              markerBuilder: (_, day, events) => events.isEmpty
                  ? const SizedBox.shrink()
                  : bars.render(day, isDark: theme.brightness == .dark),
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
    final isMonth = _calendarFormat == .month;
    final locale = Localizations.localeOf(context).toString();

    var drag = 0.0;
    return legacy_material.GestureDetector(
      behavior: .opaque,
      // 月模式由面板接手手勢；週模式有事件時，讓列表先處理捲動。
      onVerticalDragStart: (_) => drag = 0,
      onVerticalDragUpdate: (details) => drag += details.delta.dy,
      onVerticalDragEnd: (details) {
        final speed = details.primaryVelocity ?? 0;
        if (isMonth && (drag < -32 || speed < -50)) {
          setState(() => _calendarFormat = .week);
        } else if (!isMonth && (drag > 32 || speed > 50)) {
          setState(() => _calendarFormat = .month);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const .vertical(top: .circular(24)),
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
                  if (isMonth || n.depth != 0) return false;
                  // 每次拖曳分開計算，往回捲離頂端時也要歸零。
                  if (n is legacy_material.ScrollStartNotification ||
                      n is legacy_material.ScrollEndNotification ||
                      n.metrics.pixels > n.metrics.minScrollExtent) {
                    _pullDistance = 0;
                    return false;
                  }

                  // Android 每次只回報當下超出邊界的距離，慢慢下拉也要累計。
                  if (n is legacy_material.OverscrollNotification &&
                      n.dragDetails != null &&
                      n.overscroll < 0) {
                    _pullDistance -= n.overscroll;
                  }

                  // iOS 直接用列表超出頂端的彈性位移判斷。
                  final isBouncing =
                      n is legacy_material.ScrollUpdateNotification &&
                      n.dragDetails != null &&
                      n.metrics.pixels <
                          n.metrics.minScrollExtent - _expandThreshold;
                  if (_pullDistance > _expandThreshold || isBouncing) {
                    _pullDistance = 0;
                    setState(() => _calendarFormat = .month);
                  }
                  return false;
                },
                child: legacy_material.ListView.builder(
                  key: ValueKey((_selectedDay, isMonth)),
                  padding: const .fromLTRB(24, 20, 24, 16),
                  physics: isMonth || events.isEmpty
                      ? const legacy_material.NeverScrollableScrollPhysics()
                      : null,
                  itemCount: events.length + 1,
                  itemBuilder: (context, index) {
                    // 日期標題跟列表一起捲動，螢幕高度不足時也不會擠壓事件卡片。
                    if (index == 0) {
                      return Padding(
                        padding: const .only(bottom: 20),
                        child: Row(
                          mainAxisAlignment: .spaceBetween,
                          children: [
                            Text(
                              '${_selectedDay.day}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: .bold,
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
                      bars.eventColor(event, theme.brightness == .dark),
                    );
                  },
                ),
              ),
        ),
      ),
    );
  }

  Widget _eventRow(CalendarEvent event, Color color) {
    final theme = Theme.of(context);
    final start = event.start;
    final end = event.displayEndDate.isBefore(start)
        ? start
        : event.displayEndDate;
    // 同一年內的事件省略年份，跨年才顯示。
    final dateFormatter = start.year == end.year
        ? _monthDayFormatter
        : _dateFormatter;
    final first = dateFormatter.format(start);
    final last = dateFormatter.format(end);
    final time = DateFormat.Hm();
    final timeLabel = event.allDay
        ? '全天 · ${first == last ? first : "$first – $last"}'
        : first == last
        ? '$first · ${time.format(start)} – ${time.format(end)}'
        : '$first ${time.format(start)} – $last ${time.format(end)}';
    final place = event.place?.trim();
    final title = event.title?.trim();
    return Container(
      margin: const .only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: .circular(16),
        border: .all(color: Colors.grey.withValues(alpha: 0.12)),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 14,
            bottom: 14,
            width: 3.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: .circular(2),
              ),
            ),
          ),
          Padding(
            padding: const .fromLTRB(30, 16, 12, 16),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  (title == null || title.isEmpty ? t.general.unknown : title)
                      .spaced,
                  style: const TextStyle(
                    fontWeight: .w600,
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

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isOutside,
    required this.isHoliday,
    required this.isSelected,
    required this.isDark,
  });

  final DateTime day;
  final bool isOutside;
  final bool isHoliday;
  final bool isSelected;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(day, .now());
    final isWeekend = day.weekday >= DateTime.saturday;
    return Container(
      alignment: .topCenter,
      padding: const .only(top: 2.5),
      foregroundDecoration: isSelected
          ? BoxDecoration(
              borderRadius: .circular(10),
              border: .all(
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                width: 1.5,
              ),
            )
          : null,
      child: Opacity(
        opacity: isOutside ? 0.4 : 1,
        child: SizedBox(
          height: 19,
          child: FittedBox(
            fit: .scaleDown,
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 13.125,
                fontWeight: isSelected || isToday ? .w600 : .w500,
                // 週末與假日的紅色優先於今日的藍色。
                color: isWeekend || isHoliday
                    ? _weekendColor
                    : (isToday ? Colors.blue : null),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
