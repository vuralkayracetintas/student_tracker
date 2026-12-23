abstract interface class DashboardRepository {
  Future<DashboardSummary> load(DateTime day);
}

class DashboardSummary {
  const DashboardSummary({
    required this.day,
    required this.teacher,
    required this.todayCount,
    required this.studentCount,
    required this.weekCount,
    this.nextLesson,
  });

  final DateTime day;
  final String teacher;
  final int todayCount;
  final int studentCount;
  final int weekCount;
  final NextLesson? nextLesson;
}

class NextLesson {
  final String? id;
  const NextLesson({
    this.id,
    required this.start,
    required this.participant,
    required this.subject,
    required this.topic,
  });

  final DateTime start;
  final String participant;
  final String subject;
  final String topic;
}
