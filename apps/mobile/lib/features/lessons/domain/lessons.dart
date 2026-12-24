import '../../classroom/domain/classroom.dart';
import '../../students/domain/student_repository.dart';

typedef Fields = Map<String, Object>;

enum LessonStatus { planned, active, completed, postponed, cancelled }

enum Operation {
  plan,
  hours,
  request,
  answer,
  transition,
  notes,
  complete,
  attendance,
  correct,
}

typedef LessonNote = ({
  String id,
  String text,
  String visibility,
  bool hasAttachment,
});
typedef LessonRequest = ({
  String id,
  String name,
  DateTime start,
  int minutes,
  bool proposed,
});
typedef SharedSummary = ({String evaluation, String practice});
typedef Availability = ({
  List<int> weekdays,
  int start,
  int end,
  int gap,
  List<String> holidays,
});

typedef Participant = ({
  String id,
  String name,
  int version,
  String pricing,
  bool? attended,
});

class Lesson {
  const Lesson({
    required this.id,
    required this.name,
    required this.subject,
    required this.start,
    required this.end,
    required this.status,
    required this.online,
    required this.location,
    this.pending = false,
    this.series = false,
    this.hasMakeup = false,
    this.running = false,
    this.version = 0,
    this.seconds = 0,
    this.notes = const [],
    this.groupName,
    this.participants = const [],
    this.checks = const [],
    this.homework = const [],
    this.previous = const [],
    this.topics = const [],
    this.topic = '',
    this.goal = '',
    this.evaluation = '',
    this.attended = true,
    this.billable = false,
    this.credits = 0,
    this.amount = 0,
    this.pricing = 'free',
    this.rate = 0,
    this.summary,
  });

  /// Approved by the teacher for the signed-in student or guardian.
  final SharedSummary? summary;
  final String id, name, subject, location, topic, goal, evaluation, pricing;
  final DateTime start, end;
  final LessonStatus status;
  final bool online, pending, series, hasMakeup, running, attended, billable;
  final int version, seconds, credits, amount, rate;
  final String? groupName;
  final List<Participant> participants;
  final List<String> checks, homework;
  final List<LessonNote> notes;
  final List<String> previous;
  final List<({DateTime start, String topic})> topics;
  int get minutes => end.difference(start).inMinutes;
}

class CalendarWeek {
  const CalendarWeek(
    this.items, {
    this.pending = const [],
    this.groups = const [],
    this.requests = const [],
    this.students = const [],
    this.hours,
    this.studentCount = 0,
  });
  final List<GroupSummary> groups;
  final List<Lesson> items, pending;
  final List<LessonRequest> requests;
  final List<Student> students;
  final Availability? hours;
  final int studentCount;
  List<Lesson> on(DateTime date) => items
      .where(
        (l) =>
            l.start.year == date.year &&
            l.start.month == date.month &&
            l.start.day == date.day,
      )
      .toList();
}

abstract interface class LessonRepository {
  Future<CalendarWeek> week(DateTime day);
  Future<Lesson> lesson(String id);
  Future<String> save(
    Operation operation,
    String? id,
    Fields fields,
    String key,
  );
  Future<String> attachment(String id, String noteId);
}
