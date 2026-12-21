typedef StudentDraft = ({
  String fullName,
  String subject,
  String? grade,
  String? goal,
});

class Student {
  const Student(this.id, this.fullName, this.subject, {this.grade, this.goal});
  final String id, fullName, subject;
  final String? grade, goal;
}

class StudentPage {
  const StudentPage(this.items, this.total, this.page, this.pageSize);
  final List<Student> items;
  final int total, page, pageSize;
  bool get hasNext => page * pageSize < total;
}

abstract interface class StudentRepository {
  Future<StudentPage> list(String query, int page);
  Future<Student> get(String id);
  Future<Student> create(StudentDraft draft, String requestId);
}
