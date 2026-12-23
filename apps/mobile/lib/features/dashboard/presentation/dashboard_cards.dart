import 'package:material_ui/material_ui.dart';

import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/dashboard.dart';
import 'dashboard_art.dart';

class TodaySummaryCard extends StatelessWidget {
  const TodaySummaryCard(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppLocalizations.of(context);
    return MergeSemantics(
      child: CustomPaint(
        painter: ProgramBackground(colors.lavender),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 185),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 14, 24),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final roomForArt =
                    bounds.maxWidth >= 314 &&
                    MediaQuery.textScalerOf(context).scale(62) <= 64 &&
                    count < 10;
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            strings.todaysSchedule,
                            style: AppType.body(16, 20, colors.cardInk),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            strings.lessonCount(count),
                            style: AppType.display(62, 64, colors.cardInk),
                          ),
                          const SizedBox(height: 10),
                          InkMark(Mark.underline, colors.cardInk, 152, 12),
                        ],
                      ),
                    ),
                    if (roomForArt)
                      const CustomPaint(
                        painter: BookStack(),
                        size: Size(132, 134),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class SummaryCards extends StatelessWidget {
  const SummaryCards(this.summary, {super.key});
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppLocalizations.of(context);
    final students = _SummaryCard(
      label: strings.students,
      count: summary.studentCount,
      color: colors.sun,
      icon: Icons.people_outline_rounded,
    );
    final week = _SummaryCard(
      label: strings.weeklyLessons,
      count: summary.weekCount,
      color: colors.mint,
      icon: Icons.calendar_today_outlined,
      mirrored: true,
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth < 320 ||
            MediaQuery.textScalerOf(context).scale(15) > 17 ||
            summary.weekCount > 99 ||
            summary.studentCount > 99) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [students, const SizedBox(height: 12), week],
          );
        }
        return Row(
          children: [
            Expanded(child: students),
            const SizedBox(width: 12),
            Expanded(child: week),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
    this.mirrored = false,
  });

  final String label;
  final int count;
  final Color color;
  final IconData icon;
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.of(context).cardInk;
    return Container(
      constraints: const BoxConstraints(minHeight: 128),
      padding: const EdgeInsets.fromLTRB(16, 16, 13, 13),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(mirrored ? 34 : 22),
          right: Radius.circular(mirrored ? 22 : 34),
        ),
      ),
      child: MergeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppType.body(15, 19, ink)),
            const SizedBox(height: 11),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: Text('$count', style: AppType.display(51, 53, ink)),
                  ),
                ),
                Icon(icon, size: 34, color: ink),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class NextLessonCard extends StatelessWidget {
  const NextLessonCard(this.lesson, {super.key});
  final NextLesson lesson;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppLocalizations.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 81),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: colors.edge),
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 11,
            child: ColoredBox(color: colors.lavender),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 11, 15, 11),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        strings.lessonTitle(lesson.start, lesson.participant),
                        style: AppType.display(23, 24, colors.ink),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        lesson.topic.isEmpty
                            ? lesson.subject
                            : strings.lessonDetails(
                                lesson.subject,
                                lesson.topic,
                              ),
                        style: AppType.body(14, 18, colors.muted, bold: false),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.soft,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: colors.ink,
                      size: 22,
                    ),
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
