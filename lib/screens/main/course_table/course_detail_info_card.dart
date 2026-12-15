import 'package:flutter/widget_previews.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/components/anchored_popup_menu.dart';
import 'package:tattoo/components/tap_to_copy.dart';
import 'package:tattoo/components/widget_preview_frame.dart';
import 'package:tattoo/database/database.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/course.dart';
import 'package:tattoo/repositories/course_repository.dart';
import 'package:tattoo/router/app_router.dart';
import 'package:tattoo/utils/auto_spacing.dart';
import 'package:tattoo/utils/course_schedule.dart';
import 'package:tattoo/utils/localized.dart';

class CourseDetailInfoCard extends StatelessWidget {
  const CourseDetailInfoCard({
    super.key,
    required this.detail,
  });

  final CourseOfferingDetail detail;

  @override
  Widget build(BuildContext context) {
    final overview = detail.overview;
    final teachers = detail.teachers
        .map(
          (teacher) => _normalizedText(
            localized(teacher.nameZh.spaced, teacher.nameEn?.spaced),
          ),
        )
        .nonNulls
        .map((name) => name.characters.join('\u2060'))
        .join('、\u200B'); // Prevent line breaks within teacher names.
    final classes = detail.classes
        .map(
          (courseClass) => _normalizedText(
            localized(courseClass.nameZh, courseClass.nameEn),
          ),
        )
        .nonNulls
        .join('\n');
    // Display follows the locale, but map search always uses the Chinese name
    // (falling back to English only when it is missing), because the school's
    // English room names are inconsistent.
    final classroomsByQuery = <String, String>{};
    for (final slot in detail.schedule) {
      final label = _normalizedText(
        localized(slot.classroomNameZh, slot.classroomNameEn),
      );
      final query =
          _normalizedText(slot.classroomNameZh) ??
          _normalizedText(slot.classroomNameEn);
      if (label == null || query == null) continue;
      classroomsByQuery.putIfAbsent(query, () => label);
    }
    final classrooms = [
      for (final entry in classroomsByQuery.entries)
        (query: entry.key, label: entry.value),
    ];
    final periodsByDay = <DayOfWeek, List<Period>>{};
    for (final slot in detail.schedule) {
      (periodsByDay[slot.day] ??= []).add(slot.period);
    }
    final periods = periodsByDay.entries
        .map(
          (entry) =>
              '${entry.key.shortLabel} ${formatPeriodTimeRanges(entry.value)}',
        )
        .join('\n');
    final credits = _formatDecimal(overview.credits);
    final hours = overview.hours?.toString() ?? '-';
    final phase = overview.phase;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: .fromLTRB(0, 4, 0, 8),
      child: Card(
        margin: const .all(8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(12),
          side: BorderSide(color: colors.outlineVariant),
        ),
        color: colors.surfaceContainer,
        child: Padding(
          padding: const .all(16),
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 8,
            children: [
              _InfoField(
                label: t.courseDetail.infoCard.teacher,
                value: teachers,
              ),
              _InfoField(
                label: t.courseDetail.infoCard.classes,
                value: classes,
              ),
              _InfoField(
                label: t.courseDetail.infoCard.period,
                value: periods,
              ),
              _InfoField(
                label: t.courseDetail.infoCard.classroom,
                value: classrooms.map((e) => e.label).join('\n'),
                actions: [
                  ?_buildClassroomAction(context, classrooms),
                ],
              ),
              Wrap(
                alignment: .spaceBetween,
                spacing: 12,
                runSpacing: 12,
                children: [
                  _InfoField(
                    label: t.courseDetail.infoCard.credits,
                    icon: Icons.school_outlined,
                    value: credits,
                    compact: true,
                    tapToCopy: false,
                  ),
                  _InfoField(
                    label: t.courseDetail.infoCard.hours,
                    icon: Icons.schedule_outlined,
                    value: hours,
                    compact: true,
                    tapToCopy: false,
                  ),
                  _InfoField(
                    label: t.courseDetail.infoCard.phase,
                    icon: Icons.flag_outlined,
                    value: phase?.toString() ?? '-',
                    compact: true,
                    tapToCopy: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _buildClassroomAction(
    BuildContext context,
    List<({String query, String label})> classrooms,
  ) {
    if (classrooms.isEmpty) return null;

    final tooltip = t.courseDetail.infoCard.findClassroomOnMap.spaced;
    final colors = Theme.of(context).colorScheme;

    void openMap(String classroom) {
      if (!context.mounted) return;
      context.push(AppRoutes.campusMapForRoom(classroom));
    }

    Widget buildButton(VoidCallback? onPressed, {String? tooltip}) {
      return IconButton(
        onPressed: onPressed,
        icon: const Icon(Icons.map_outlined, size: 16),
        tooltip: tooltip,
        style: IconButton.styleFrom(
          tapTargetSize: .shrinkWrap,
          minimumSize: const Size.square(32),
          maximumSize: const Size.square(32),
          visualDensity: VisualDensity.standard,
          padding: const .all(8),
          shape: const CircleBorder(),
          foregroundColor: colors.primary,
          backgroundColor: colors.surfaceContainerLowest,
        ),
      );
    }

    if (classrooms.length == 1) {
      return buildButton(
        () => openMap(classrooms.single.query),
        tooltip: tooltip,
      );
    }

    return AnchoredPopupMenuButton<String>(
      items: [
        for (final classroom in classrooms)
          PopupMenuItem(
            value: classroom.query,
            child: Text(classroom.label.spaced),
          ),
      ],
      onSelected: openMap,
      tooltip: tooltip,
      triggerBuilder: (context, onPressed) => buildButton(onPressed),
    );
  }
}

String? _normalizedText(String? value) => switch (value?.trim()) {
  final value? when value.isNotEmpty => value,
  _ => null,
};

String _formatDecimal(double? value) => switch (value) {
  final value? when !value.isFinite => '-',
  final value? when value == value.roundToDouble() => value.toInt().toString(),
  final value? => value.toString(),
  null => '-',
};

class _InfoField extends StatelessWidget {
  const _InfoField({
    required this.label,
    required this.value,
    this.icon,
    this.actions = const [],
    this.compact = false,
    this.tapToCopy = true,
  });

  final String label;
  final String value;
  final IconData? icon;
  final List<Widget> actions;
  final bool compact;
  final bool tapToCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconWidget = switch (icon) {
      final icon? => Icon(
        icon,
        size: 18,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      null => null,
    };
    final labelWidget = Text(
      label.spaced,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    final valueText = Text(
      (value.isEmpty ? '-' : value).spaced,
      style: theme.textTheme.bodyMedium,
    );
    final valueWidget = Row(
      mainAxisSize: .min,
      crossAxisAlignment: .center,
      children: [
        Flexible(
          child: tapToCopy
              ? TapToCopy(
                  copyText: value.isEmpty ? '-' : value,
                  child: valueText,
                )
              : valueText,
        ),
      ],
    );
    if (compact) {
      return Row(
        mainAxisSize: .min,
        crossAxisAlignment: .center,
        spacing: 8,
        children: [
          ?iconWidget,
          labelWidget,
          Flexible(child: valueWidget),
          Row(
            spacing: 8,
            children: [...actions],
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 240;
        final labelWidth = (constraints.maxWidth * .25).clamp(72.0, 112.0);
        final trailing = Row(
          crossAxisAlignment: .center,
          children: [
            Expanded(child: valueWidget),
          ],
        );
        if (stacked) {
          return Column(
            crossAxisAlignment: .stretch,
            children: [
              Row(
                spacing: 8,
                children: [
                  ?iconWidget,
                  Expanded(child: labelWidget),
                ],
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: iconWidget == null ? 0 : 26,
                ),
                child: trailing,
              ),
              Row(
                spacing: 8,
                children: [...actions],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: .center,
          spacing: 8,
          children: [
            ?iconWidget,
            SizedBox(width: labelWidth, child: labelWidget),
            Expanded(child: trailing),
            Row(
              spacing: 8,
              children: [...actions],
            ),
          ],
        );
      },
    );
  }
}

@Preview(
  name: 'Course detail info',
  group: 'Course Table',
  size: Size(360, 420),
)
Widget courseDetailInfoCardPreview() => WidgetPreviewFrame(
  child: CourseDetailInfoCard(
    detail: (
      semester: const Semester(
        id: 1,
        year: 114,
        term: 1,
        inCourseSemesterList: true,
        inScoreSemesterList: false,
      ),
      overview: CourseOfferingOverview(
        id: 1,
        semester: 1,
        credits: 3,
        hours: 3,
      ),
      teachers: [
        (code: '1', nameZh: '王小明', nameEn: null),
        (code: '2', nameZh: '陳小華', nameEn: null),
      ],
      schedule: [],
      classes: [],
    ),
  ),
);
