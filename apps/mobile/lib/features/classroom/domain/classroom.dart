import '../../students/domain/student_repository.dart';

typedef GroupSummary = ({String id, String name, String subject, int version});
typedef StudyGroup = ({GroupSummary info, Set<String> members});
typedef Source = ({
  String id,
  String kind,
  String title,
  String text,
  String url,
  String type,
  String? studentId,
  bool hasImage,
});

enum WorkStatus { assigned, submitted, revise, completed }

typedef WorkEntry = ({
  int version,
  WorkStatus status,
  DateTime date,
  String feedback,
  int? correct,
  int? wrong,
  int? blank,
  // Content sent by the student from the app.
  bool fromStudent,
  String text,
  bool hasImage,
});
typedef Recipient = ({
  String id,
  String studentId,
  int version,
  WorkStatus status,
  bool late,
  List<WorkEntry> history,
});
typedef Assignment = ({
  String title,
  String text,
  String type,
  String? group,
  String? sourceId,
  DateTime due,
  List<Recipient> recipients,
});

class Classroom {
  const Classroom(this.students, this.groups, this.sources, this.assignments);
  final Map<String, Student> students;
  final List<StudyGroup> groups;
  final List<Source> sources;
  final List<Assignment> assignments;
}

enum ClassroomAction { groups, materials, assignments, recipients }

abstract interface class ClassroomRepository {
  Future<Classroom> load();
  Future<void> save(
    ClassroomAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  );
  Future<String> image(String id);
  Future<String> handInImage(String recipientId, int version);
}
