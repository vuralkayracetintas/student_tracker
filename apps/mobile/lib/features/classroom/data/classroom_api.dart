import '../../auth/data/session_api.dart';
import '../../students/domain/student_repository.dart';
import '../domain/classroom.dart';

typedef _Json = Map<String, dynamic>;

WorkEntry readWorkEntry(Map<String, dynamic> row) => (
  version: row['version'],
  status: WorkStatus.values.byName(row['status']),
  date: DateTime.parse(row['createdAt']).toLocal(),
  feedback: row['feedback'],
  correct: row['correct'],
  wrong: row['wrong'],
  blank: row['blank'],
  fromStudent: row['fromStudent'],
  text: row['text'],
  hasImage: row['hasImage'],
);

class ClassroomApi implements ClassroomRepository {
  ClassroomApi(this.api);
  final SessionApi api;
  static const path = '/classroom';
  @override
  Future<Classroom> load() async {
    final data = await api.authenticated(path);
    return Classroom(
      {
        for (final s in data['students'])
          s['id'] as String: Student(s['id'], s['fullName'], s['subject']),
      },
      (data['groups'] as List).cast<_Json>().map(_group).toList(),
      (data['materials'] as List).cast<_Json>().map(_source).toList(),
      (data['assignments'] as List).cast<_Json>().map(_assignment).toList(),
    );
  }

  StudyGroup _group(_Json row) => (
    info: (
      id: row['id'],
      name: row['name'],
      subject: row['subject'],
      version: row['version'],
    ),
    members: {for (final item in row['members']) item['studentId'] as String},
  );
  Source _source(_Json row) => (
    id: row['id'],
    kind: row['kind'],
    title: row['title'],
    text: row['text'],
    url: row['url'],
    type: row['type'],
    studentId: row['studentId'],
    hasImage: row['hasImage'],
  );
  Assignment _assignment(_Json row) => (
    title: row['title'],
    text: row['text'],
    type: row['type'],
    group: row['groupName'],
    sourceId: row['materialId'],
    due: DateTime.parse(row['dueAt']).toLocal(),
    recipients: (row['recipients'] as List)
        .cast<_Json>()
        .map(_recipient)
        .toList(),
  );
  Recipient _recipient(_Json row) => (
    id: row['id'],
    studentId: row['studentId'],
    version: row['version'],
    status: WorkStatus.values.byName(row['status']),
    late: row['late'],
    history: (row['history'] as List).cast<_Json>().map(readWorkEntry).toList(),
  );
  @override
  Future<String> image(String id) async =>
      (await api.authenticated('$path/materials/$id/image'))['image'];
  @override
  Future<String> handInImage(String recipientId, int version) async =>
      (await api.authenticated(
        '$path/recipients/$recipientId/image/$version',
      ))['image'];
  @override
  Future<void> save(
    ClassroomAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  ) async {
    final url = '$path/${action.name}';
    await api.authenticated(
      id == null ? url : '$url/$id',
      body: {...fields, 'key': key},
    );
  }
}
