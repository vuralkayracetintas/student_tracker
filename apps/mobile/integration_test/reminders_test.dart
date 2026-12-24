import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:student_tracker/features/notifications/data/local_reminders.dart';

/// Plans real reminders. Run only on a throwaway simulator or emulator.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a new plan replaces the old one and clear leaves nothing', (
    tester,
  ) async {
    final plugin = FlutterLocalNotificationsPlugin();
    final device = LocalReminders(channel: 'Test');
    await device.clear();
    // Provisional access needs no dialog, so the test can run unattended.
    await plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, provisional: true);
    final soon = DateTime.now().add(const Duration(hours: 1));
    note(int minutes) => (
      title: 'Derse 15 dakika kaldı',
      body: 'Matematik $minutes',
      at: soon.add(Duration(minutes: minutes)),
    );
    await device.plan([for (var i = 0; i < 50; i++) note(i)]);
    expect(await plugin.pendingNotificationRequests(), hasLength(50));
    await device.plan([note(7)]);
    final left = await plugin.pendingNotificationRequests();
    expect(left.single.body, 'Matematik 7');
    await device.clear();
    expect(await plugin.pendingNotificationRequests(), isEmpty);
  });

  testWidgets('a due reminder is delivered by the device', (tester) async {
    final plugin = FlutterLocalNotificationsPlugin();
    final device = LocalReminders(channel: 'Test');
    await device.plan([
      (
        title: 'Derse 15 dakika kaldı',
        body: 'Matematik · 14.00',
        at: DateTime.now().add(const Duration(seconds: 5)),
      ),
    ]);
    // An inexact Android alarm may take longer.
    for (var i = 0; i < 60; i++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if ((await plugin.pendingNotificationRequests()).isEmpty) break;
    }
    expect(await plugin.pendingNotificationRequests(), isEmpty);
    await device.clear();
  });
}
