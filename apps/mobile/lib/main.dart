import 'features/classroom/data/classroom_api.dart';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'features/finance/data/finance_api.dart';
import 'features/finance/data/secure_expense_store.dart';
import 'features/learning/data/learning_api.dart';
import 'features/lessons/data/lesson_api.dart';
import 'features/invitations/data/invitation_api.dart';
import 'features/auth/data/session_api.dart';
import 'features/students/data/student_api.dart';
import 'features/dashboard/data/fake_dashboard_repository.dart';

DashboardScenario resolveDashboardScenario(String name, {required bool debug}) {
  if (!debug) return DashboardScenario.full;
  return DashboardScenario.values.firstWhere(
    (value) => value.name == name,
    orElse: () => DashboardScenario.full,
  );
}

void main() {
  final scenario = resolveDashboardScenario(
    const String.fromEnvironment('DD_SCENARIO'),
    debug: kDebugMode,
  );
  final now = DateTime.now();
  final sessions = SessionApi.configured();
  final lessons = LessonApi(sessions);
  runApp(
    DersDefteriApp(
      sessions: sessions,
      invitations: InvitationApi(sessions),
      students: StudentApi(sessions),
      lessons: lessons,
      classroom: ClassroomApi(sessions),
      learning: LearningApi(sessions),
      finance: FinanceApi(sessions),
      expenses: const SecureExpenseStore(),
      repository:
          kDebugMode && const String.fromEnvironment('DD_SCENARIO').isNotEmpty
          ? FakeDashboardRepository(scenario: scenario)
          : lessons,
      day: DateTime(now.year, now.month, now.day),
    ),
  );
}
