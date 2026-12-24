import '../../classroom/domain/classroom.dart';
import '../../lessons/domain/lessons.dart' show LessonStatus;
import '../../students/domain/student_repository.dart';
import 'practice.dart';

export 'practice.dart';

typedef SharedNote = ({String id, String text});
typedef LearnerLesson = ({
  String id,
  String subject,
  DateTime start,
  DateTime end,
  bool online,
  String location,
  LessonStatus status,
  bool pending,
  bool? attended,
  String topic,
  List<SharedNote> notes,
});
typedef HomeworkResource = ({
  String title,
  String text,
  String url,
  bool hasImage,
});

class Homework {
  const Homework({
    required this.id,
    required this.version,
    required this.status,
    required this.late,
    required this.title,
    required this.text,
    required this.type,
    required this.due,
    this.resource,
    this.history = const [],
  });
  final String id, title, text, type;
  final int version;
  final WorkStatus status;
  final bool late;
  final DateTime due;
  final HomeworkResource? resource;
  // Newest first.
  final List<WorkEntry> history;
  bool get open => status == WorkStatus.assigned || status == WorkStatus.revise;
}

typedef OpenRequest = ({String id, DateTime start, int minutes, bool proposed});
typedef StudyItem = ({
  String id,
  String title,
  DateTime day,
  bool done,
  String? homeworkId,
});

class LearnerBoard {
  const LearnerBoard(
    this.student, {
    this.lessons = const [],
    this.homework = const [],
    this.requests = const [],
    this.plan = const [],
    this.practice = const Practice(),
  });
  final Student student;
  // Oldest first.
  final List<LearnerLesson> lessons;
  final List<Homework> homework;
  final List<OpenRequest> requests;
  final List<StudyItem> plan;
  final Practice practice;

  bool _coming(LearnerLesson l, DateTime now) =>
      (l.status == LessonStatus.planned || l.status == LessonStatus.active) &&
      l.end.isAfter(now);
  List<LearnerLesson> upcoming(DateTime now) =>
      lessons.where((l) => _coming(l, now)).toList();
  List<LearnerLesson> past(DateTime now) =>
      lessons.reversed.where((l) => !_coming(l, now)).toList();
  List<Homework> get openHomework => homework.where((h) => h.open).toList();
}

typedef TopicEntry = ({DateTime date, String subject, String topic});
typedef FeedbackEntry = ({DateTime date, String title, String text});
typedef Score = ({int correct, int wrong, int blank});

/// Attendance, homework and answer counts stay separate. No topic percentage is
/// derived because there is no defined curriculum to measure against.
class LearnerReport {
  LearnerReport(LearnerBoard board, {DateTime? from, DateTime? until}) {
    bool within(DateTime t) =>
        (from == null || !t.isBefore(from)) &&
        (until == null || t.isBefore(until));
    for (final l in board.lessons.reversed.where((l) => within(l.start))) {
      for (final note in l.notes) {
        notes.add((date: l.start, title: l.subject, text: note.text));
      }
      if (l.attended == null) continue;
      if (!l.attended!) {
        missed++;
        continue;
      }
      attended++;
      if (l.topic.isNotEmpty) {
        topics.add((date: l.start, subject: l.subject, topic: l.topic));
      }
    }
    for (final h in board.homework) {
      if (within(h.due)) {
        assigned++;
        if (h.status == WorkStatus.completed) completed++;
        if (h.status == WorkStatus.submitted) waiting++;
        if (h.late) late++;
      }
      for (final e in h.history) {
        if (e.feedback.isNotEmpty && within(e.date)) {
          feedback.add((date: e.date, title: h.title, text: e.feedback));
        }
      }
      // Only the final check counts, so a returned attempt is not added twice.
      final last = h.history.firstOrNull;
      if (last == null ||
          last.status != WorkStatus.completed ||
          !within(last.date) ||
          (last.correct ?? last.wrong ?? last.blank) == null) {
        continue;
      }
      if (h.type == 'exam') {
        exams = _add(exams, last);
      } else {
        exercises = _add(exercises, last);
      }
    }
    feedback.sort((a, b) => b.date.compareTo(a.date));
  }

  /// Monday to Monday in local time, also across a clock change.
  factory LearnerReport.week(LearnerBoard board, DateTime day) {
    final from = weekStart(day);
    return LearnerReport(
      board,
      from: from,
      until: DateTime(from.year, from.month, from.day + 7),
    );
  }
  static DateTime weekStart(DateTime day) =>
      DateTime(day.year, day.month, day.day - day.weekday + 1);

  static Score _add(Score? sum, WorkEntry e) => (
    correct: (sum?.correct ?? 0) + (e.correct ?? 0),
    wrong: (sum?.wrong ?? 0) + (e.wrong ?? 0),
    blank: (sum?.blank ?? 0) + (e.blank ?? 0),
  );

  bool get isEmpty =>
      attended + missed + assigned == 0 &&
      notes.isEmpty &&
      feedback.isEmpty &&
      exercises == null &&
      exams == null;

  int attended = 0, missed = 0;
  int assigned = 0, completed = 0, waiting = 0, late = 0;
  Score? exercises, exams;
  final topics = <TopicEntry>[];
  final notes = <FeedbackEntry>[];
  final feedback = <FeedbackEntry>[];
}

enum LearningAction {
  handIn,
  addPlan,
  changePlan,
  setFocus,
  startFocus,
  changeFocus,
  addMistake,
  changeMistake,
  addExam,
  removeExam;

  /// Creates a new entry, so an edited repeat could store a second one.
  bool get adds => this == addPlan || this == addMistake || this == addExam;
}

enum PictureOf { homework, mistake }

/// Homework without a version is the resource attached by the teacher.
typedef PictureRef = ({PictureOf of, String id, int? version});

abstract interface class LearningRepository {
  Future<List<Student>> learners();
  Future<LearnerBoard> board(String studentId);
  Future<void> save(
    LearningAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  );
  Future<String> picture(PictureRef ref);
}
