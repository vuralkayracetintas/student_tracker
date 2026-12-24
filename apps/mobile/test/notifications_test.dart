import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/app/session_cubit.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/learning/domain/learning.dart';
import 'package:student_tracker/features/lessons/domain/lessons.dart';
import 'package:student_tracker/features/notifications/data/local_reminders.dart';
import 'package:student_tracker/features/notifications/data/notification_api.dart';
import 'package:student_tracker/features/notifications/domain/notifications.dart';
import 'package:student_tracker/features/notifications/presentation/notification_text.dart';
import 'package:student_tracker/features/notifications/presentation/notifications_cubit.dart';
import 'package:student_tracker/features/students/domain/student_repository.dart';
import 'package:student_tracker/l10n/app_localizations.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

final now = DateTime(2026, 12, 24, 13, 45);
const AlertSettings defaults = (
  lessonLead: 15,
  homeworkLead: 1440,
  payments: true,
  requests: true,
  quietStart: 1320,
  quietEnd: 480,
);
AlertSettings quiet(int? start, int? end) => (
  lessonLead: 15,
  homeworkLead: 1440,
  payments: true,
  requests: true,
  quietStart: start,
  quietEnd: end,
);

Alert alert(
  AlertKind kind, {
  DateTime? at,
  DateTime? when,
  int? late,
  String title = 'Matematik',
}) => (
  kind: kind,
  at: at ?? now,
  person: 'Elif Test',
  title: title,
  when: when,
  late: late,
  target: 'lesson-1',
  unread: true,
);
Reminder reminder(DateTime at) => (
  kind: AlertKind.lesson,
  at: at,
  title: 'Matematik',
  when: at.add(const Duration(minutes: 15)),
);

class FakeAlerts implements NotificationRepository {
  final changed = StreamController<void>.broadcast();
  AlertFeed value = AlertFeed('t1', defaults);
  Object? error, saveError;
  Completer<void>? gate;
  int loads = 0;
  final saved = <AlertSettings>[];
  final marks = <String>[];
  @override
  Stream<void> get changes => changed.stream;
  @override
  Future<AlertFeed> feed() async {
    loads++;
    final result = value;
    await gate?.future;
    if (error != null) throw error!;
    return result;
  }

  @override
  Future<void> save(AlertSettings settings) async {
    if (saveError != null) throw saveError!;
    saved.add(settings);
    value = AlertFeed('t2', settings, items: value.items);
  }

  @override
  Future<void> read(String until) async => marks.add(until);
}

class FakeDevice implements ReminderDevice {
  bool granted = true, answer = true;
  final log = <String>[];
  List<DeviceNote> notes = const [];
  @override
  Future<bool> allowed() async => granted;
  @override
  Future<bool> request() async {
    log.add('request');
    return granted = answer;
  }

  @override
  Future<void> plan(List<DeviceNote> value) async {
    log.add('plan');
    notes = value;
  }

  @override
  Future<void> clear() async {
    log.add('clear');
    notes = const [];
  }
}

class _Learning implements LearningRepository {
  @override
  Future<List<Student>> learners() async => const [Student('a', 'Ada', 'Fen')];
  @override
  Future<LearnerBoard> board(String studentId) async =>
      LearnerBoard(const Student('a', 'Ada', 'Fen'));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Lessons implements LessonRepository {
  @override
  Future<CalendarWeek> week(DateTime day) async => const CalendarWeek([]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Checked extends FakeSessions {
  _Checked(super.value);
  Failure? error;
  @override
  Future<Account?> restore() async =>
      error == null ? super.restore() : throw error!;
}

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'test';
  @override
  Future<void> save(String? value) async {}
}

const both = Account(
  'user@example.test',
  [
    Membership('m', 'Alan', [Role.teacher, Role.guardian]),
  ],
  (membershipId: 'm', role: Role.teacher),
);
final texts = lookupAppLocalizations(const Locale('tr'));

Future<void> settle() => Future.delayed(const Duration(milliseconds: 5));

Future<(SessionCubit, NotificationsCubit)> start(
  FakeSessions sessions,
  FakeAlerts repo,
  FakeDevice device,
) async {
  final session = SessionCubit(
    sessions,
    hasLearning: true,
    hasNotifications: true,
  );
  final cubit = NotificationsCubit(
    repo,
    device,
    session,
    now: () => now,
    settle: Duration.zero,
    describe: (item) => deviceNote(texts, item),
  );
  addTearDown(session.close);
  addTearDown(cubit.close);
  await session.start();
  await settle();
  return (session, cubit);
}

Future<void> pump(
  WidgetTester tester,
  FakeAlerts repo,
  FakeDevice device, {
  Role role = Role.teacher,
  Size size = const Size(390, 844),
  double scale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    DersDefteriApp(
      repository: FakeDashboardRepository(),
      day: now,
      now: () => now,
      sessions: FakeSessions(
        Account(
          'user@example.test',
          [
            Membership('m', 'Alan', [role]),
          ],
          (membershipId: 'm', role: role),
        ),
      ),
      invitations: FakeInvitations(),
      students: FakeStudents(),
      lessons: _Lessons(),
      learning: _Learning(),
      notifications: repo,
      reminders: device,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

final bell = find.byIcon(Icons.notifications_none_rounded);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting('tr');
  });

  test('quiet hours pass midnight and keep their borders', () {
    DateTime at(int hour, [int minute = 0]) =>
        DateTime(2026, 12, 24, hour, minute);
    final night = quiet(1320, 480), noon = quiet(720, 780);
    for (final (settings, time, expected) in [
      (night, at(21, 59), false),
      (night, at(22), true),
      (night, at(3), true),
      (night, at(7, 59), true),
      (night, at(8), false),
      (noon, at(12), true),
      (noon, at(13), false),
      (noon, at(0), false),
      (quiet(null, null), at(3), false),
    ]) {
      expect(isQuiet(settings, time), expected, reason: '$time');
    }
    final feed = AlertFeed(
      't',
      night,
      reminders: [
        reminder(now),
        reminder(at(14)),
        reminder(at(23)),
        reminder(DateTime(2026, 12, 25, 8)),
      ],
    );
    // Quiet and past reminders are dropped, not moved.
    expect(audible(feed, now).map((r) => r.at.hour), [14, 8]);
  });

  test('a reminder on the device names the subject and nobody else', () {
    final note = deviceNote(texts, reminder(DateTime(2026, 12, 24, 14)));
    expect(note.title, 'Derse 15 dakika kaldı');
    expect(note.body, 'Matematik · 14.15');
    final due = deviceNote(texts, (
      kind: AlertKind.due,
      at: DateTime(2026, 12, 24, 9),
      title: 'Türev',
      when: DateTime(2026, 12, 25, 9),
    ));
    expect(due.title, 'Ödev teslimine 1 gün kaldı');
    expect(due.body, 'Türev · 25 Aralık 09.00');
  });

  test('sign-out and another role remove the planned reminders', () async {
    final repo = FakeAlerts(), device = FakeDevice();
    repo.value = AlertFeed(
      't',
      defaults,
      reminders: [reminder(now.add(const Duration(hours: 1)))],
    );
    final sessions = FakeSessions(both);
    final (session, cubit) = await start(sessions, repo, device);
    expect(device.log, ['clear', 'plan']);
    expect(device.notes, hasLength(1));
    repo.value = AlertFeed('t', defaults);
    await session.select((membershipId: 'm', role: Role.guardian));
    await settle();
    expect(device.log, ['clear', 'plan', 'clear', 'plan']);
    expect(device.notes, isEmpty);
    await session.logout();
    await settle();
    expect(device.log.last, 'clear');
    expect(cubit.state.feed, isNull);
  });

  test('a late answer never plans reminders after sign-out', () async {
    final repo = FakeAlerts(), device = FakeDevice();
    repo.value = AlertFeed(
      't',
      defaults,
      reminders: [reminder(now.add(const Duration(hours: 1)))],
    );
    repo.gate = Completer();
    final (session, cubit) = await start(FakeSessions(both), repo, device);
    await session.logout();
    repo.gate!.complete();
    await settle();
    expect(device.log, ['clear', 'clear']);
    expect(cubit.state.feed, isNull);
  });

  test('offline keeps the plan, lost access removes it', () async {
    final repo = FakeAlerts(), device = FakeDevice();
    final (_, cubit) = await start(FakeSessions(both), repo, device);
    repo.error = Failure.offline;
    await cubit.refresh();
    await settle();
    expect(device.log, ['clear', 'plan']);
    expect(cubit.state.feed, isNotNull);
    repo.error = Failure.forbidden;
    await cubit.refresh();
    await settle();
    expect(device.log.last, 'clear');
    expect(cubit.state.feed, isNull);
  });

  test(
    'a refused session check removes the plan, an offline one keeps it',
    () async {
      final repo = FakeAlerts(), device = FakeDevice();
      final sessions = _Checked(both);
      final (session, _) = await start(sessions, repo, device);
      sessions.error = Failure.offline;
      await session.start();
      await settle();
      expect(device.log, ['clear', 'plan']);
      sessions.error = Failure.forbidden;
      await session.start();
      await settle();
      expect(device.log, ['clear', 'plan', 'clear']);
      sessions.error = null;
      await session.start();
      await settle();
      expect(device.log.last, 'plan');
    },
  );

  test('an overdue debt is counted by the calendar of the workspace', () {
    // West of the workspace its midnight falls on the day before.
    final item = alert(
      AlertKind.overdue,
      title: '',
      at: DateTime(2026, 12, 23, 21),
      late: 0,
    );
    expect(isToday(item, now), isTrue);
    expect(
      alertDetail(texts, item, now, named: true),
      'Elif Test · ${texts.finLateToday}',
    );
  });

  test('a reminder that just passed does not stop the others', () async {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final planned = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'zonedSchedule') planned.add(call.arguments['body']);
      return call.method == 'initialize' ? true : null;
    });
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });
    DeviceNote note(String body, Duration ahead) =>
        (title: 'Ders', body: body, at: DateTime.now().add(ahead));
    await LocalReminders(channel: 'Test').plan([
      note('past', const Duration(seconds: -1)),
      note('next', const Duration(hours: 1)),
    ]);
    expect(planned, ['next']);
  });

  test('a change of another record plans again', () async {
    final repo = FakeAlerts(), device = FakeDevice();
    final (session, _) = await start(FakeSessions(both), repo, device);
    final loads = repo.loads;
    repo.changed
      ..add(null)
      ..add(null);
    await settle();
    expect(repo.loads, loads + 1);
    await session.resume();
    await settle();
    expect(repo.loads, loads + 2);
  });

  test('the api reads the list and reports only other writes', () async {
    final paths = <String>[], bodies = <Map<String, dynamic>>[];
    final api = SessionApi(
      Uri.parse('https://example.test/api/v1'),
      MockClient((request) async {
        paths.add(request.url.path);
        if (request.method == 'POST') bodies.add(jsonDecode(request.body));
        return http.Response(
          request.method == 'POST'
              ? '{}'
              : jsonEncode({
                  'now': '2026-12-24T10:45:00.000Z',
                  'settings': {
                    'lessonLead': null,
                    'homeworkLead': 1440,
                    'payments': true,
                    'requests': false,
                    'quietStart': null,
                    'quietEnd': null,
                  },
                  'items': [
                    for (final kind in ['overdue', 'unknown'])
                      {
                        'key': kind,
                        'kind': kind,
                        'at': '2026-12-24T10:00:00.000Z',
                        'person': 'Elif',
                        'title': '',
                        'when': null,
                        'target': 'a',
                        'unread': true,
                      },
                  ],
                  'reminders': [
                    {
                      'key': 'l',
                      'kind': 'lesson',
                      'at': '2026-12-24T11:00:00.000Z',
                      'title': 'Fen',
                      'when': '2026-12-24T11:15:00.000Z',
                    },
                  ],
                }),
          200,
        );
      }),
      _Store(),
    );
    final repo = NotificationApi(api);
    var changes = 0;
    repo.changes.listen((_) => changes++);
    final feed = await repo.feed();
    expect(feed.items.single.kind, AlertKind.overdue);
    expect(feed.unread, isTrue);
    expect(feed.settings.lessonLead, isNull);
    expect(feed.reminders.single.at.isUtc, isFalse);
    await repo.save(feed.settings);
    await repo.read(feed.now);
    await settle();
    expect(changes, 0);
    expect(bodies.first.containsKey('lessonLead'), isTrue);
    expect(bodies.last, {'until': '2026-12-24T10:45:00.000Z'});
    await api.authenticated('/lessons', body: {'key': 'k'});
    await settle();
    expect(changes, 1);
    expect(paths.last, '/api/v1/lessons');
  });

  testWidgets('D60 shows today, the week and marks the news as read', (
    tester,
  ) async {
    final repo = FakeAlerts();
    repo.value = AlertFeed(
      't1',
      defaults,
      items: [
        alert(AlertKind.lesson, when: DateTime(2026, 12, 24, 14)),
        alert(
          AlertKind.overdue,
          title: '',
          at: DateTime(2026, 12, 22),
          late: 2,
        ),
      ],
    );
    await pump(tester, repo, FakeDevice());
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Bildirimler, okunmamış var'), findsOneWidget);
    await press(tester, bell);
    expect(find.text('Derse 15 dakika kaldı'), findsOneWidget);
    expect(find.text('Elif Test · Matematik · 14.00'), findsOneWidget);
    expect(find.text('Ödeme hatırlatması'), findsNothing);
    expect(repo.marks.toSet(), {'t1'});
    await press(tester, find.text('Bu hafta'));
    expect(find.text('Elif Test · 2 gün gecikti'), findsOneWidget);
    repo.value = AlertFeed('t2', defaults, items: const []);
    await press(tester, find.byTooltip('Geri dön'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.bySemanticsLabel('Bildirimler'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('D64 saves the choices and asks for the permission', (
    tester,
  ) async {
    final repo = FakeAlerts(), device = FakeDevice()..granted = false;
    await pump(tester, repo, device);
    await press(tester, bell);
    expect(find.text('Yeni haber yok.'), findsOneWidget);
    expect(device.log, isNot(contains('request')));
    await press(tester, find.text('Bildirim tercihleri'));
    expect(find.text('Telefon hatırlatmaları kapalı'), findsOneWidget);
    await press(tester, find.text('Ders başlangıcı'));
    await press(tester, find.text('30 dakika önce'));
    await press(tester, find.text('Ödeme takibi'));
    await press(tester, find.text('Kapalı'));
    await press(tester, find.text('Sessiz saatler'));
    await press(tester, find.byType(Switch));
    await press(tester, find.text('Tamam'));
    repo.saveError = Failure.offline;
    await press(tester, find.text('Kaydet'));
    // A failed save keeps the choices on screen.
    expect(find.text('30 dakika önce'), findsOneWidget);
    expect(repo.saved, isEmpty);
    repo.saveError = null;
    await press(tester, find.text('Kaydet'));
    expect(repo.saved.single, (
      lessonLead: 30,
      homeworkLead: 1440,
      payments: false,
      requests: true,
      quietStart: null,
      quietEnd: null,
    ));
    expect(device.log.where((e) => e == 'request'), hasLength(1));
    expect(find.text('Tercihlerin kaydedildi.'), findsOneWidget);
    expect(find.text('Bildirim tercihleri'), findsOneWidget);
  });

  testWidgets('leaving without saving drops the choices', (tester) async {
    final repo = FakeAlerts();
    await pump(tester, repo, FakeDevice());
    await press(tester, bell);
    await press(tester, find.text('Bildirim tercihleri'));
    await press(tester, find.text('Ders başlangıcı'));
    await press(tester, find.text('Kapalı'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await press(tester, find.text('Bildirim tercihleri'));
    expect(find.text('15 dakika önce'), findsOneWidget);
    expect(repo.saved, isEmpty);
  });

  testWidgets('a guardian and a student see only their own choices', (
    tester,
  ) async {
    for (final (role, requests) in [
      (Role.guardian, findsNothing),
      (Role.student, findsOneWidget),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, FakeAlerts(), FakeDevice(), role: role);
      await press(tester, bell);
      await press(tester, find.text('Bildirim tercihleri'));
      expect(find.text('Ödeme takibi'), findsNothing);
      expect(find.text('Ders talepleri'), requests);
    }
  });

  for (final brightness in Brightness.values) {
    for (final (size, scale) in const [
      (Size(390, 844), 1.0),
      (Size(320, 568), 2.0),
    ]) {
      testWidgets('notifications fit ${brightness.name} $size x$scale', (
        tester,
      ) async {
        final repo = FakeAlerts();
        repo.value = AlertFeed(
          't1',
          defaults,
          items: [
            for (final kind in AlertKind.values)
              alert(kind, when: DateTime(2026, 12, 25, 14)),
          ],
        );
        await pump(
          tester,
          repo,
          FakeDevice()..granted = false,
          size: size,
          scale: scale,
          brightness: brightness,
        );
        await press(tester, bell);
        await tester.scrollUntilVisible(
          find.text('Bildirim tercihleri'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await press(tester, find.text('Bildirim tercihleri'));
        await press(tester, find.text('Sessiz saatler'));
        await press(tester, find.text('Tamam'));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
