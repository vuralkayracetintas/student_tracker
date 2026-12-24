import 'package:flutter_timezone/flutter_timezone.dart';

import '../../auth/data/session_api.dart';
import '../../students/domain/student_repository.dart';
import '../../dashboard/domain/dashboard.dart';
import '../domain/lessons.dart';

typedef _Json = Map<String, dynamic>;

class LessonApi implements LessonRepository, DashboardRepository {
  LessonApi(this.api);
  final SessionApi api;
  static const path = '/lessons';

  Lesson _lesson(_Json row) => Lesson(
    id: row['id'],
    name: row['fullName'],
    groupName: row['groupName'],
    homework: List<String>.from(row['homework'] ?? []),
    checks: List<String>.from(row['checks'] ?? []),
    participants: [
      for (final p in row['participants'] ?? [])
        (
          id: p['id'] as String,
          name: p['fullName'] as String,
          version: p['version'] as int,
          pricing: (p['pricing'] as String?) ?? 'free',
          attended: p['attended'] as bool?,
        ),
    ],
    subject: row['subject'],
    start: DateTime.parse(row['startsAt']).toLocal(),
    end: DateTime.parse(row['endsAt']).toLocal(),
    status: LessonStatus.values.byName(row['status']),
    online: row['online'],
    location: row['location'],
    pending: row['pending'],
    version: row['version'] ?? 0,
    series: row['series'] ?? false,
    hasMakeup: row['hasMakeup'] ?? false,
    running: row['running'] ?? false,
    seconds: row['seconds'] ?? 0,
    topic: row['topic'] ?? '',
    evaluation: row['evaluation'] ?? '',
    goal: row['goal'] ?? '',
    attended: row['attended'] ?? true,
    billable: row['billable'] ?? false,
    rate: row['rate'] ?? 0,
    amount: row['amount'] ?? 0,
    credits: row['credits'] ?? 0,
    pricing: row['pricing'] ?? 'free',
    summary: switch (row['summary']) {
      final _Json shared => (
        evaluation: shared['evaluation'] as String,
        practice: shared['practice'] as String,
      ),
      _ => null,
    },
    previous: [for (final n in row['previous'] ?? []) n['text'] as String],
    topics: [
      for (final n in row['topics'] ?? [])
        (
          start: DateTime.parse(n['startsAt']).toLocal(),
          topic: n['topic'] as String,
        ),
    ],
    notes: [
      for (final n in row['notes'] ?? [])
        (
          id: n['id'] as String,
          text: n['text'] as String,
          visibility: n['visibility'] as String,
          hasAttachment: n['hasAttachment'] as bool,
        ),
    ],
  );

  @override
  Future<CalendarWeek> week(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day - day.weekday + 1);
    final data = await api.authenticated(
      path,
      query: {
        'from': start.toUtc().toIso8601String(),
        'until': DateTime(
          start.year,
          start.month,
          start.day + 7,
        ).toUtc().toIso8601String(),
      },
    );
    final h = data['hours'];
    return CalendarWeek(
      (data['items'] as List).cast<_Json>().map(_lesson).toList(),
      pending: (data['pending'] as List).cast<_Json>().map(_lesson).toList(),
      studentCount: data['studentCount'],
      groups: [
        for (final g in data['groups'] ?? [])
          (
            id: g['id'] as String,
            name: g['name'] as String,
            subject: g['subject'] as String,
            version: g['version'] as int,
          ),
      ],
      students: [
        for (final s in data['students'])
          Student(s['id'], s['fullName'], s['subject']),
      ],
      hours: h == null
          ? null
          : (
              weekdays: List<int>.from(h['weekdays']),
              start: h['start'] as int,
              end: h['end'] as int,
              gap: h['gap'] as int,
              holidays: List<String>.from(h['holidays']),
            ),
      requests: [
        for (final r in data['requests'])
          (
            id: r['id'] as String,
            name: r['student']['fullName'] as String,
            start: DateTime.parse(r['startsAt']).toLocal(),
            minutes: r['minutes'] as int,
            proposed: r['status'] == 'proposed',
          ),
      ],
    );
  }

  @override
  Future<Lesson> lesson(String id) async =>
      _lesson(await api.authenticated('$path/$id'));

  @override
  Future<String> attachment(String id, String noteId) async => (await api
      .authenticated('$path/$id/notes/$noteId/attachment'))['attachment'];

  @override
  Future<String> save(
    Operation operation,
    String? id,
    Fields fields,
    String key,
  ) async {
    final url = switch (operation) {
      Operation.plan => path,
      Operation.hours => '$path/hours',
      Operation.request => '$path/requests',
      Operation.answer => '$path/requests/$id',
      _ => '$path/$id/${operation.name}',
    };
    final data = {
      ...fields,
      if (fields.containsKey('startsAt') || operation == Operation.hours)
        'zone': (await FlutterTimezone.getLocalTimezone()).identifier,
      'key': key,
    };
    return (await api.authenticated(url, body: data))['id'];
  }

  @override
  Future<DashboardSummary> load(DateTime day) async {
    final calendar = await week(day);
    bool counted(Lesson l) =>
        l.status != LessonStatus.cancelled &&
        l.status != LessonStatus.postponed;
    final today = calendar.on(day).where(counted);
    final next =
        today.where((l) => l.status == LessonStatus.active).firstOrNull ??
        today
            .where(
              (l) =>
                  l.status == LessonStatus.planned &&
                  l.end.isAfter(DateTime.now()),
            )
            .firstOrNull;
    return DashboardSummary(
      day: day,
      teacher: '',
      todayCount: today.length,
      studentCount: calendar.studentCount,
      weekCount: calendar.items.where(counted).length,
      nextLesson: next == null
          ? null
          : NextLesson(
              id: next.id,
              start: next.start,
              participant: next.name,
              subject: next.subject,
              topic: '',
            ),
    );
  }
}
