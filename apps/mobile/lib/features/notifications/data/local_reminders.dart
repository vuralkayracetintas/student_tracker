import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/notifications.dart';

class LocalReminders implements ReminderDevice {
  LocalReminders({required this.channel});

  /// The name shown in the Android notification settings.
  final String channel;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<void> _start() => _ready ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_reminder'),
          // The user is asked from the reminders screen, not at the first start.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      )
      .then(
        (_) {},
        onError: (Object error) {
          _ready = null;
          throw error;
        },
      );

  @override
  Future<bool> allowed() async {
    await _start();
    return defaultTargetPlatform == TargetPlatform.android
        ? await _android?.areNotificationsEnabled() ?? false
        : (await _ios?.checkPermissions())?.isEnabled ?? false;
  }

  @override
  Future<bool> request() async {
    await _start();
    return defaultTargetPlatform == TargetPlatform.android
        ? await _android?.requestNotificationsPermission() ?? false
        : await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> plan(List<DeviceNote> notes) async {
    await _start();
    await _plugin.cancelAllPendingNotifications();
    // Without the exact alarm permission Android may show a reminder late.
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    for (final (index, note) in notes.indexed) {
      // The time in the id keeps a new plan from replacing a reminder that is still shown.
      final id = (note.at.millisecondsSinceEpoch ~/ 60000) % 20000000 * 100;
      try {
        await _plugin.zonedSchedule(
          id: id + index,
          title: note.title,
          body: note.body,
          scheduledDate: tz.TZDateTime.from(note.at, tz.UTC),
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails('reminders', channel),
            iOS: const DarwinNotificationDetails(),
          ),
        );
      } on ArgumentError {
        // Its time passed while the others were planned. The list shows it.
      }
    }
  }

  @override
  Future<void> clear() async {
    await _start();
    await _plugin.cancelAll();
  }
}
