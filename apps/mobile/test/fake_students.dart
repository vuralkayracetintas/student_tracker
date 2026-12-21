import 'package:student_tracker/features/students/domain/student_repository.dart';

class FakeStudents implements StudentRepository {
  final records = <Student>[];

  @override
  Future<Student> create(StudentDraft draft, String requestId) async {
    final student = Student(
      requestId,
      draft.fullName,
      draft.subject,
      grade: draft.grade,
      goal: draft.goal,
    );
    records.add(student);
    return student;
  }

  @override
  Future<Student> get(String id) async =>
      records.singleWhere((item) => item.id == id);

  @override
  Future<StudentPage> list(String query, int page) async {
    final items = records
        .where((item) => item.fullName.contains(query))
        .toList();
    return StudentPage(
      items.skip((page - 1) * 20).take(20).toList(),
      items.length,
      page,
      20,
    );
  }
}
