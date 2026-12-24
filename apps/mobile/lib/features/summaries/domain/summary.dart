enum Audience { student, guardian, both }

/// The teacher's summary of one completed lesson. Without an [audience] it is
/// a draft that nobody else can read.
class LessonSummary {
  const LessonSummary({
    required this.name,
    required this.subject,
    required this.start,
    required this.plus,
    required this.version,
    required this.evaluation,
    required this.practice,
    this.audience,
  });
  final String name, subject, evaluation, practice;
  final DateTime start;

  /// Writing and sharing need an active app membership. Taking back does not.
  final bool plus;
  final int version;
  final Audience? audience;
  bool get shared => audience != null;
  bool get isEmpty => evaluation.isEmpty && practice.isEmpty;

  LessonSummary edited({String? evaluation, String? practice}) => LessonSummary(
    name: name,
    subject: subject,
    start: start,
    plus: plus,
    version: version,
    evaluation: evaluation ?? this.evaluation,
    practice: practice ?? this.practice,
    audience: audience,
  );
}

abstract interface class SummaryRepository {
  Future<LessonSummary> read(String lessonId);

  /// Each write carries the text on the screen, so the teacher approves exactly
  /// what is shared. Repeating a [key] never writes twice.
  Future<void> draft(String lessonId, LessonSummary value, String key);
  Future<void> share(
    String lessonId,
    LessonSummary value,
    Audience audience,
    String key,
  );
  Future<void> revoke(String lessonId, int version, String key);
}
