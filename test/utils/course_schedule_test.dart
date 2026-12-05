import 'package:flutter_test/flutter_test.dart';
import 'package:tattoo/models/course.dart';
import 'package:tattoo/repositories/course_repository.dart';
import 'package:tattoo/utils/course_schedule.dart';

void main() {
  group('period time strings', () {
    test('formats a single period while preserving its code', () {
      _expectTimeString(Period.first.timeRange, '08:10 - 09:00');
      expect(Period.first.code, '1');
      _expectTimeString(Period.nPeriod.timeRange, '12:10 - 13:00');
      _expectTimeString(Period.dPeriod.timeRange, '21:10 - 22:00');
    });

    test('sorts and deduplicates consecutive periods before merging', () {
      _expectTimeString(
        formatPeriodTimeRanges([
          Period.fourth,
          Period.third,
          Period.third,
        ]),
        '10:10 - 12:00',
      );
    });

    test('keeps separate ranges across missing periods including noon', () {
      final actual = formatPeriodTimeRanges([
        Period.fourth,
        Period.fifth,
        Period.seventh,
      ]);

      _expectTimeString(
        actual,
        '11:10 - 12:00、13:10 - 14:00、15:10 - 16:00',
      );
      expect(
        actual,
        '11\u2060:\u206010\u2060 \u2060-\u2060 \u206012\u2060:\u206000'
        '、\u200B'
        '13\u2060:\u206010\u2060 \u2060-\u2060 \u206014\u2060:\u206000'
        '、\u200B'
        '15\u2060:\u206010\u2060 \u2060-\u2060 \u206016\u2060:\u206000',
      );
    });

    test('merges noon and evening periods when present', () {
      _expectTimeString(
        formatPeriodTimeRanges([Period.fourth, Period.nPeriod, Period.fifth]),
        '11:10 - 14:00',
      );
      _expectTimeString(
        formatPeriodTimeRanges([Period.aPeriod, Period.bPeriod]),
        '18:30 - 20:10',
      );
    });

    test('handles an empty schedule and a single period', () {
      _expectTimeString(formatPeriodTimeRanges([]), '');
      _expectTimeString(
        formatPeriodTimeRanges([Period.second]),
        '09:10 - 10:00',
      );
    });
  });

  group('PeriodScheduleTime', () {
    test('maps daytime and evening periods to NTUT times', () {
      expect(Period.first.startTime, (hour: 8, minute: 10));
      expect(Period.fourth.endTime, (hour: 12, minute: 0));
      expect(Period.nPeriod.startTime, (hour: 12, minute: 10));
      expect(Period.fifth.startTime, (hour: 13, minute: 10));
      expect(Period.aPeriod.startTime, (hour: 18, minute: 30));
      expect(Period.dPeriod.endTime, (hour: 22, minute: 0));
    });
  });

  group('courseMeetingsForDate', () {
    test('returns only today and sorts meetings by start time', () {
      final mondayFirst = _course(id: 1);
      final mondayFifth = _course(id: 2, span: 2);
      final tuesday = _course(id: 3);

      final meetings = courseMeetingsForDate(
        _table({
          (day: .monday, period: .fifth): mondayFifth,
          (day: .tuesday, period: .first): tuesday,
          (day: .monday, period: .first): mondayFirst,
        }),
        date: DateTime(2026, 8, 10),
        now: DateTime(2026, 8, 10, 7),
      );

      expect(meetings.map((meeting) => meeting.course.id), [1, 2]);
      expect(meetings.first.start, DateTime(2026, 8, 10, 8, 10));
      expect(meetings.last.end, DateTime(2026, 8, 10, 15));
    });

    test('skips noon when a merged meeting crosses the noon gap', () {
      final meetings = courseMeetingsForDate(
        _table({
          (day: .monday, period: .fourth): _course(
            id: 1,
            span: 2,
            crossesNoon: true,
          ),
        }),
        date: DateTime(2026, 8, 10),
        now: DateTime(2026, 8, 10, 7),
      );

      expect(meetings.single.endPeriod, Period.fifth);
      expect(meetings.single.end, DateTime(2026, 8, 10, 14));
    });
  });
  group('semester date bounds', () {
    final dateRange = ntutSemesterDateRange(year: 114, term: 1);
    final table = _table({
      (day: .monday, period: .first): _course(id: 1),
    });

    test('does not materialize recurring slots outside the semester', () {
      expect(
        courseMeetingsForDate(
          table,
          date: DateTime(2025, 7, 28),
          now: DateTime(2025, 7, 28, 9),
          dateRange: dateRange,
        ),
        isEmpty,
      );
      expect(
        courseMeetingsForDate(
          table,
          date: DateTime(2026, 2, 2),
          now: DateTime(2026, 2, 2, 9),
          dateRange: dateRange,
        ),
        isEmpty,
      );
    });

    test('does not navigate beyond semester boundaries', () {
      expect(
        adjacentCourseDate(
          table,
          date: DateTime(2026, 1, 26),
          direction: .next,
          dateRange: dateRange,
        ),
        isNull,
      );
    });
  });

  group('adjacentCourseDate', () {
    final table = _table({
      (day: .monday, period: .first): _course(id: 1),
      (day: .thursday, period: .first): _course(id: 2),
    });

    test('skips empty dates when moving to the next course date', () {
      expect(
        adjacentCourseDate(
          table,
          date: DateTime(2026, 8, 10),
          direction: .next,
        ),
        DateTime(2026, 8, 13),
      );
    });

    test('skips empty dates and wraps when moving to the previous date', () {
      expect(
        adjacentCourseDate(
          table,
          date: DateTime(2026, 8, 10),
          direction: .previous,
        ),
        DateTime(2026, 8, 6),
      );
    });

    test('returns the following week when only the same weekday has class', () {
      final mondayOnly = _table({
        (day: .monday, period: .first): _course(id: 1),
      });

      expect(
        adjacentCourseDate(
          mondayOnly,
          date: DateTime(2026, 8, 10),
          direction: .next,
        ),
        DateTime(2026, 8, 17),
      );
    });

    test('returns null when the semester has no scheduled courses', () {
      expect(
        adjacentCourseDate(
          _table(const {}),
          date: DateTime(2026, 8, 10),
          direction: .next,
        ),
        isNull,
      );
    });
  });

  group('preferredTodayCourseIndex', () {
    test('prefers a course starting within 30 minutes over an ongoing one', () {
      final now = DateTime(2026, 8, 10, 9, 45);
      final meetings = courseMeetingsForDate(
        _table({
          (day: .monday, period: .second): _course(id: 1, span: 2),
          (day: .monday, period: .third): _course(id: 2),
        }),
        date: now,
        now: now,
      );

      expect(preferredTodayCourseIndex(meetings, now: now), 1);
    });

    test(
      'prefers the ongoing course when the next one is over 30 minutes away',
      () {
        final now = DateTime(2026, 8, 10, 9, 30);
        final meetings = courseMeetingsForDate(
          _table({
            (day: .monday, period: .second): _course(id: 1, span: 2),
            (day: .monday, period: .fifth): _course(id: 2),
          }),
          date: now,
          now: now,
        );

        expect(preferredTodayCourseIndex(meetings, now: now), 0);
      },
    );

    test('selects the next course before it enters the 30 minute window', () {
      final now = DateTime(2026, 8, 10, 7);
      final meetings = courseMeetingsForDate(
        _table({
          (day: .monday, period: .first): _course(id: 1),
          (day: .monday, period: .fifth): _course(id: 2),
        }),
        date: now,
        now: now,
      );

      expect(preferredTodayCourseIndex(meetings, now: now), 0);
    });

    test('returns null after every course today has ended', () {
      final now = DateTime(2026, 8, 10, 22);
      final meetings = courseMeetingsForDate(
        _table({
          (day: .monday, period: .first): _course(id: 1),
        }),
        date: now,
        now: now,
      );

      expect(preferredTodayCourseIndex(meetings, now: now), isNull);
    });
  });

  group('nextCourseIndex', () {
    test('selects only the first course that has not started', () {
      final now = DateTime(2026, 8, 10, 9, 30);
      final meetings = courseMeetingsForDate(
        _table({
          (day: .monday, period: .first): _course(id: 1),
          (day: .monday, period: .third): _course(id: 2),
          (day: .monday, period: .fifth): _course(id: 3),
        }),
        date: now,
        now: now,
      );

      expect(nextCourseIndex(meetings, now: now), 1);
    });

    test('returns null after every course has started', () {
      final now = DateTime(2026, 8, 10, 22);
      final meetings = courseMeetingsForDate(
        _table({
          (day: .monday, period: .first): _course(id: 1),
        }),
        date: now,
        now: now,
      );

      expect(nextCourseIndex(meetings, now: now), isNull);
    });
  });

  group('nextCourseMeetingPosition', () {
    test('selects a remaining course today before a later date', () {
      final now = DateTime(2026, 8, 10, 9, 30);
      final table = _table({
        (day: .monday, period: .first): _course(id: 1),
        (day: .monday, period: .third): _course(id: 2),
        (day: .tuesday, period: .first): _course(id: 3),
      });

      expect(
        nextCourseMeetingPosition(table, now: now),
        (date: DateTime(2026, 8, 10), index: 1),
      );
    });

    test('selects the first course on the next course date', () {
      final now = DateTime(2026, 8, 10, 22);
      final table = _table({
        (day: .monday, period: .first): _course(id: 1),
        (day: .thursday, period: .fifth): _course(id: 2),
      });

      expect(
        nextCourseMeetingPosition(table, now: now),
        (date: DateTime(2026, 8, 13), index: 0),
      );
    });

    test('returns null when the course table has no scheduled courses', () {
      expect(
        nextCourseMeetingPosition(
          _table(const {}),
          now: DateTime(2026, 8, 10, 9),
        ),
        isNull,
      );
    });
  });
}

void _expectTimeString(String actual, String expected) {
  // Ignore line-breaking controls when checking time content and range merging.
  expect(actual.replaceAll(RegExp('[\u2060\u200B]'), ''), expected);
}

CourseTableCellData _course({
  required int id,
  int span = 1,
  bool crossesNoon = false,
}) => (
  id: id,
  number: '$id',
  span: span,
  crossesNoon: crossesNoon,
  courseName: 'Course $id',
  classroomName: 'Room $id',
  teacherNames: const ['Teacher'],
  credits: 3,
  hours: 3,
);

CourseTableData _table(
  Map<({DayOfWeek day, Period period}), CourseTableCellData> scheduled,
) => (
  scheduled: scheduled,
  unscheduled: const [],
  hasWeekdayCourse: true,
  hasSaturdayCourse: false,
  hasSundayCourse: false,
  hasAMCourse: true,
  hasPMCourse: false,
  hasNoonCourse: false,
  hasEveningCourse: false,
  earliestPeriod: scheduled.keys.firstOrNull?.period,
  latestPeriod: scheduled.keys.lastOrNull?.period,
  totalCredits: 0,
  totalHours: 0,
);
