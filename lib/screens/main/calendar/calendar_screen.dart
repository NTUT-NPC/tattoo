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

part 'calendar_event_markers.dart';

final _dateFormatter = DateFormat('yyyy-MM-dd');
final _monthDayFormatter = DateFormat('MM-dd');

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
  // 事件列表下拉展開月曆的距離門檻。
  static const double _expandThreshold = 15;

  // Android 列表到頂後，手指在這次拖曳中繼續下拉的距離。
  double _pullDistance = 0;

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
        title: Text(t.nav.calendar),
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
            // 年月標題與星期列跟隨 App 的語言設定。
            locale: Localizations.localeOf(context).toString(),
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
                  final bounce =
                      n is legacy_material.ScrollUpdateNotification &&
                      n.dragDetails != null &&
                      n.metrics.pixels <
                          n.metrics.minScrollExtent - _expandThreshold;
                  if (_pullDistance > _expandThreshold || bounce) {
                    _pullDistance = 0;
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
    // 同一年內的事件省略年份，跨年才顯示。
    final dateFormatter = start.year == end.year
        ? _monthDayFormatter
        : _dateFormatter;
    final first = dateFormatter.format(start);
    final last = dateFormatter.format(end);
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
