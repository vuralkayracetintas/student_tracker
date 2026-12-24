import '../../auth/data/session_api.dart';
import '../domain/student_repository.dart';

class StudentApi implements StudentRepository {
  StudentApi(this._session);
  final SessionApi _session;

  Student _student(Map<String, dynamic> data) => Student(
    data['id'] as String,
    data['fullName'] as String,
    data['subject'] as String,
    grade: data['grade'] as String?,
    goal: data['goal'] as String?,
    pricing: data['pricing'] as String? ?? 'free',
    rate: data['rate'] as int? ?? 0,
  );

  @override
  Future<StudentPage> list(String query, int page) async {
    final data = await _session.authenticated(
      '/students',
      query: {if (query.isNotEmpty) 'q': query, 'page': page.toString()},
    );
    return StudentPage(
      (data['items'] as List)
          .cast<Map<String, dynamic>>()
          .map(_student)
          .toList(),
      data['total'] as int,
      data['page'] as int,
      data['pageSize'] as int,
    );
  }

  @override
  Future<Student> get(String id) async => _student(
    await _session.authenticated('/students/${Uri.encodeComponent(id)}'),
  );

  @override
  Future<Student> create(StudentDraft draft, String requestId) async =>
      _student(
        await _session.authenticated(
          '/students',
          body: {
            'fullName': draft.fullName,
            'subject': draft.subject,
            if (draft.grade != null) 'grade': draft.grade!,
            if (draft.goal != null) 'goal': draft.goal!,
            'requestId': requestId,
          },
        ),
      );
}
