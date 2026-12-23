import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/classroom.dart';

Map<String, String> workTypes(AppLocalizations s) => {
  'questions': s.classQuestions,
  'pages': s.classPages,
  'photo': s.classPhoto,
  'file': s.classDocument,
  'video': s.classVideo,
  'revision': s.classRevision,
  'exam': s.classExam,
};

String workStatus(AppLocalizations s, WorkStatus status) => switch (status) {
  WorkStatus.assigned => s.classAssigned,
  WorkStatus.submitted => s.classSubmitted,
  WorkStatus.revise => s.classRevise,
  WorkStatus.completed => s.classDone,
};
String workDate(DateTime date) =>
    DateFormat('d MMM yyyy · HH:mm', 'tr').format(date);

String workEntrySummary(AppLocalizations s, WorkEntry e) => [
  workDate(e.date),
  if (e.fromStudent) s.learnFromApp,
  if (e.correct != null) '${s.classCorrect} ${e.correct}',
  if (e.wrong != null) '${s.classWrong} ${e.wrong}',
  if (e.blank != null) '${s.classBlank} ${e.blank}',
  if (e.text.isNotEmpty) e.text,
  if (e.feedback.isNotEmpty) e.feedback,
].join(' · ');
