import '../domain/dashboard.dart';

enum DashboardScenario { full, empty, finished, retry, slow }

class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({this.scenario = DashboardScenario.full});

  final DashboardScenario scenario;
  bool _failedOnce = false;

  @override
  Future<DashboardSummary> load(DateTime day) async {
    await Future<void>.delayed(
      scenario == DashboardScenario.slow
          ? const Duration(seconds: 8)
          : const Duration(milliseconds: 450),
    );
    if (scenario == DashboardScenario.retry && !_failedOnce) {
      _failedOnce = true;
      throw Exception('Simulated dashboard failure');
    }

    final empty = scenario == DashboardScenario.empty;
    return DashboardSummary(
      day: day,
      teacher: 'Deniz',
      todayCount: empty ? 0 : 3,
      studentCount: 12,
      weekCount: 18,
      nextLesson: empty || scenario == DashboardScenario.finished
          ? null
          : NextLesson(
              start: DateTime(day.year, day.month, day.day, 14),
              participant: 'Elif Yılmaz',
              subject: 'Matematik',
              topic: 'Türev',
            ),
    );
  }
}
