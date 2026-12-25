import 'features/classroom/data/classroom_api.dart';

import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'features/connections/data/agenda_api.dart';
import 'features/connections/data/home_board.dart';
import 'features/connections/data/phone_calendar.dart';
import 'features/connections/data/sharing_storage.dart';
import 'features/finance/data/finance_api.dart';
import 'features/finance/data/secure_expense_store.dart';
import 'features/learning/data/learning_api.dart';
import 'features/lessons/data/lesson_api.dart';
import 'features/invitations/data/invitation_api.dart';
import 'features/notifications/data/local_reminders.dart';
import 'features/messages/data/message_api.dart';
import 'features/notifications/data/notification_api.dart';
import 'features/reports/data/device_files.dart';
import 'features/reports/data/report_api.dart';
import 'features/subscription/data/subscription_api.dart';
import 'features/summaries/data/summary_api.dart';
import 'l10n/app_localizations.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Reminder texts can be written before the first screen loads its locale.
  await initializeDateFormatting('tr');
  final scenario = resolveDashboardScenario(
    const String.fromEnvironment('DD_SCENARIO'),
    debug: kDebugMode,
  );
  final now = DateTime.now();
  final sessions = SessionApi.configured();
  final lessons = LessonApi(sessions);
  const sharing = SharingStorage();
  final texts = lookupAppLocalizations(const Locale('tr'));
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
      reports: ReportApi(sessions),
      files: const DeviceFiles(),
      subscription: SubscriptionApi(sessions),
      summaries: SummaryApi(sessions),
      messages: MessageApi(sessions),
      connections: (
        agenda: AgendaApi(sessions),
        store: sharing,
        calendar: PhoneLessonCalendar(sharing, name: texts.appTitle),
        home: DeviceHomeBoard(),
      ),
      notifications: NotificationApi(sessions),
      reminders: LocalReminders(channel: texts.alertReminders),
      repository:
          kDebugMode && const String.fromEnvironment('DD_SCENARIO').isNotEmpty
          ? FakeDashboardRepository(scenario: scenario)
          : lessons,
      day: DateTime(now.year, now.month, now.day),
    ),
  );
}
