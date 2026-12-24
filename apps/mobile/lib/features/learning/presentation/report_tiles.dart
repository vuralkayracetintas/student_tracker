import 'package:material_ui/material_ui.dart';

import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../classroom/presentation/work_types.dart';
import '../domain/learning.dart';

String scoreText(AppLocalizations s, Score v) =>
    s.learnScore(v.correct, v.wrong, v.blank);

/// The headline rows of a report, also printed at the top of its PDF.
List<(String, String)> summaryRows(AppLocalizations s, LearnerReport r) => [
  (s.learnAttendance, s.learnAttended(r.attended, r.missed)),
  (s.learnWork, s.learnWorkCounts(r.assigned, r.completed, r.waiting, r.late)),
  if (r.exercises case final v?) (s.learnExercises, scoreText(s, v)),
  if (r.exams case final v?) (s.learnExams, scoreText(s, v)),
];

List<Widget> summaryTiles(BuildContext context, LearnerReport r) {
  final s = AppLocalizations.of(context);
  final c = AppColors.of(context);
  final looks = {
    s.learnAttendance: (Icons.event_available_outlined, c.mint),
    s.learnWork: (Icons.assignment_outlined, c.sun),
    s.learnExercises: (Icons.edit_note_rounded, c.lavender),
    s.learnExams: (Icons.fact_check_outlined, c.pink),
  };
  return [
    for (final (title, text) in summaryRows(s, r))
      AccountTile(title, text, looks[title]!.$1, looks[title]!.$2, null),
  ];
}

List<Widget> feedbackTiles(
  BuildContext context,
  String title,
  List<FeedbackEntry> items,
) => [
  if (items.isNotEmpty) AccountSection(title),
  for (final e in items)
    AccountTile(
      e.title,
      '${workDate(e.date)} · ${e.text}',
      Icons.chat_bubble_outline_rounded,
      AppColors.of(context).lavender,
      null,
    ),
];

List<Widget> topicTiles(BuildContext context, LearnerReport r) => [
  for (final t in r.topics)
    AccountTile(
      t.topic,
      '${t.subject} · ${workDate(t.date)}',
      Icons.check_rounded,
      AppColors.of(context).mint,
      null,
    ),
];

/// Everything one period shows to a guardian, on screen and in the PDF.
List<Widget> periodReport(BuildContext context, LearnerReport r) {
  final s = AppLocalizations.of(context);
  return [
    if (r.isEmpty)
      Text(s.learnNoRecords)
    else ...[
      ...summaryTiles(context, r),
      if (r.topics.isNotEmpty) ...[
        AccountSection(s.ddTopics),
        ...topicTiles(context, r),
      ],
      ...feedbackTiles(context, s.learnShared, r.notes),
      ...feedbackTiles(context, s.learnFeedback, r.feedback),
    ],
  ];
}
