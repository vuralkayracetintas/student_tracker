import '../../auth/data/session_api.dart';
import '../../classroom/data/classroom_api.dart' show readWorkEntry;
import '../../classroom/domain/classroom.dart';
import '../../lessons/domain/lessons.dart' show LessonStatus;
import '../../students/domain/student_repository.dart';
import '../domain/learning.dart';

typedef _Json = Map<String, dynamic>;

class LearningApi implements LearningRepository {
  LearningApi(this.api);
  final SessionApi api;
  static const path = '/learning';

  static List<_Json> _rows(dynamic list) =>
      (list as List? ?? const []).cast<_Json>();
  static DateTime _local(dynamic value) =>
      DateTime.parse(value as String).toLocal();
  static Student _student(_Json row) =>
      Student(row['id'], row['fullName'], row['subject']);

  @override
  Future<List<Student>> learners() async =>
      _rows((await api.authenticated(path))['students']).map(_student).toList();

  @override
  Future<LearnerBoard> board(String studentId) async {
    return readBoard(await api.authenticated('$path/students/$studentId'));
  }

  static LearnerBoard readBoard(Map<String, dynamic> data) {
    return LearnerBoard(
      _student(data['student']),
      lessons: [
        for (final row in _rows(data['lessons']))
          (
            id: row['id'] as String,
            subject: row['subject'] as String,
            start: _local(row['startsAt']),
            end: _local(row['endsAt']),
            online: row['online'] as bool,
            location: row['location'] as String,
            status: LessonStatus.values.byName(row['status']),
            pending: row['pending'] as bool,
            attended: row['attended'] as bool?,
            topic: row['topic'] as String? ?? '',
            notes: [
              for (final n in _rows(row['notes']))
                (id: n['id'] as String, text: n['text'] as String),
            ],
          ),
      ],
      homework: _rows(data['homework']).map(_homework).toList(),
      requests: [
        for (final row in _rows(data['requests']))
          (
            id: row['id'] as String,
            start: _local(row['startsAt']),
            minutes: row['minutes'] as int,
            proposed: row['status'] == 'proposed',
          ),
      ],
      plan: [
        for (final row in _rows(data['plan']))
          (
            id: row['id'] as String,
            title: row['title'] as String,
            // A calendar date without a time zone.
            day: DateTime.parse(row['day'] as String),
            done: row['done'] as bool,
            homeworkId: row['recipientId'] as String?,
          ),
      ],
      practice: _practice(data['practice']),
    );
  }

  static Practice _practice(_Json? data) {
    if (data == null) return const Practice();
    final plan = data['focusPlan'] as _Json;
    final open = data['openFocus'] as _Json?;
    return Practice(
      plan: (
        minutes: plan['minutes'] as int,
        breakMinutes: plan['breakMinutes'] as int,
        goal: plan['goal'] as int,
      ),
      open: open == null
          ? null
          : (
              id: open['id'] as String,
              minutes: open['minutes'] as int,
              spent: Duration(seconds: open['seconds'] as int),
              running: open['running'] as bool,
              // Count from arrival, so the device clock need not be right.
              at: DateTime.now(),
              homeworkId: open['recipientId'] as String?,
            ),
      focus: [
        for (final row in _rows(data['focus']))
          (
            id: row['id'] as String,
            start: _local(row['startedAt']),
            seconds: row['seconds'] as int,
            completed: row['completed'] as bool,
            homeworkId: row['recipientId'] as String?,
          ),
      ],
      mistakes: [
        for (final row in _rows(data['mistakes']))
          (
            id: row['id'] as String,
            title: row['title'] as String,
            text: row['text'] as String,
            solved: row['solved'] as bool,
            hasImage: row['hasImage'] as bool,
            date: _local(row['createdAt']),
            homeworkId: row['recipientId'] as String?,
          ),
      ],
      exams: [
        for (final row in _rows(data['exams']))
          (
            id: row['id'] as String,
            title: row['title'] as String,
            day: DateTime.parse(row['day'] as String),
            correct: row['correct'] as int,
            wrong: row['wrong'] as int,
            blank: row['blank'] as int,
            penalty: row['penalty'] as int,
          ),
      ],
    );
  }

  static Homework _homework(_Json row) {
    final resource = row['resource'] as _Json?;
    return Homework(
      id: row['id'],
      version: row['version'],
      status: WorkStatus.values.byName(row['status']),
      late: row['late'],
      title: row['title'],
      text: row['text'],
      type: row['type'],
      due: _local(row['dueAt']),
      resource: resource == null
          ? null
          : (
              title: resource['title'] as String,
              text: resource['text'] as String,
              url: resource['url'] as String,
              hasImage: resource['hasImage'] as bool,
            ),
      history: _rows(row['history']).map(readWorkEntry).toList(),
    );
  }

  @override
  Future<String> picture(PictureRef ref) async {
    final data = await api.authenticated(switch (ref) {
      (of: PictureOf.mistake, :final id, version: _) =>
        '$path/mistakes/$id/image',
      (of: PictureOf.homework, :final id, version: null) =>
        '$path/homework/$id/resource',
      (of: PictureOf.homework, :final id, :final version) =>
        '$path/homework/$id/image/$version',
    });
    return data['image'];
  }

  @override
  Future<void> save(
    LearningAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  ) async {
    await api.authenticated(
      switch (action) {
        LearningAction.handIn => '$path/homework/$id',
        LearningAction.addPlan => '$path/plan',
        LearningAction.changePlan => '$path/plan/$id',
        LearningAction.setFocus => '$path/focus/plan',
        LearningAction.startFocus => '$path/focus',
        LearningAction.changeFocus => '$path/focus/$id',
        LearningAction.addMistake => '$path/mistakes',
        LearningAction.changeMistake => '$path/mistakes/$id',
        LearningAction.addExam => '$path/exams',
        LearningAction.removeExam => '$path/exams/$id',
      },
      body: {...fields, 'key': key},
    );
  }
}
