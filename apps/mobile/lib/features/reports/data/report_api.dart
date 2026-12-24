import '../../auth/data/session_api.dart';
import '../../learning/data/learning_api.dart';
import '../domain/report.dart';

class ReportApi implements ReportRepository {
  ReportApi(this.api);
  final SessionApi api;

  @override
  Future<StudentReport> report(String studentId) async {
    final data = await api.authenticated('/reports/students/$studentId');
    final focus = data['focus'] as List?;
    return StudentReport(
      LearningApi.readBoard(data['record']),
      remarks: [
        for (final row in data['remarks'] as List)
          (
            start: DateTime.parse(row['startsAt']).toLocal(),
            evaluation: row['evaluation'] as String,
            goal: row['goal'] as String,
          ),
      ],
      focus: focus == null
          ? null
          : {
              for (final row in focus)
                DateTime.parse('${row['month']}-01'): (row['weeks'] as List)
                    .cast<int>(),
            },
    );
  }
}
