import 'dart:async';
import 'dart:convert';

import 'package:device_calendar_plus/device_calendar_plus.dart';
import 'package:flutter/services.dart';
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
import 'package:student_tracker/features/connections/data/agenda_api.dart';
import 'package:student_tracker/features/connections/data/home_board.dart';
import 'package:student_tracker/features/connections/data/phone_calendar.dart';
import 'package:student_tracker/features/connections/data/sharing_storage.dart';
import 'package:student_tracker/features/connections/domain/connections.dart';
import 'package:student_tracker/features/connections/presentation/connections_cubit.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

final now = DateTime(2026, 12, 25, 13);
String id(int n) => '00000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';
AgendaLesson lesson(int n, {int hours = 1, bool done = false}) => (
  id: id(n),
  start: now.add(Duration(hours: hours)),
  end: now.add(Duration(hours: hours, minutes: 45)),
  done: done,
  title: 'Matematik',
  person: 'Elif Test',
);
final sample = Agenda(
  lessons: [lesson(1), lesson(2, hours: 30)],
  tasks: [(title: 'Türev testi', due: now, person: 'Elif Test')],
);

Sharing sharing({
  CalendarMode calendar = CalendarMode.off,
  PhoneCalendar? target,
  bool calendarNames = false,
  bool small = true,
  bool medium = true,
  bool widgetNames = false,
}) => (
  calendar: calendar,
  target: target,
  calendarNames: calendarNames,
  small: small,
  medium: medium,
  widgetNames: widgetNames,
);
final own = sharing(calendar: CalendarMode.own);
const google = (id: 'g', name: 'Kişisel', account: 'demo@example.test');

class FakeAgenda implements AgendaRepository {
  final changed = StreamController<void>.broadcast();
  Agenda value = sample;
  Object? error;
  Completer<void>? gate;
  int loads = 0;
  @override
  Stream<void> get changes => changed.stream;
  @override
  Future<Agenda> agenda() async {
    loads++;
    final result = value;
    await gate?.future;
    if (error != null) throw error!;
    return result;
  }
}

class FakeStore implements SharingStore {
  final values = <String, Sharing>{};
  String? owner;
  @override
  Future<Sharing> read(String owner) async => values[owner] ?? defaultSharing;
  @override
  Future<void> write(String owner, Sharing sharing) async =>
      values[owner] = sharing;
  @override
  Future<String?> holder() async => owner;
  @override
  Future<void> hold(String? value) async => owner = value;
}

class FakeCalendar implements LessonCalendar {
  bool granted = true, answer = true;
  Object? error;
  int clears = 0, settings = 0;
  List<PhoneCalendar> choices = const [google];
  PhoneCalendar? target;
  List<CalendarEntry>? entries;
  @override
  Future<bool> allowed() async => granted;
  @override
  Future<bool> request() async => granted = answer;
  @override
  Future<void> openSettings() async => settings++;
  @override
  Future<List<PhoneCalendar>> calendars() async => choices;
  @override
  Future<void> show(PhoneCalendar? target, List<CalendarEntry> value) async {
    if (error != null) throw error!;
    this.target = target;
    entries = value;
  }

  @override
  Future<void> clear() async {
    clears++;
    if (error != null) throw error!;
    entries = null;
  }
}

class FakeHome implements HomeBoard {
  Board? board;
  Object? error;
  int clears = 0;
  @override
  Future<void> show(Board? value) async {
    if (error != null) throw error!;
    if (value == null) clears++;
    board = value;
  }
}

/// A phone with calendars, seen through the plugin.
class FakePhone implements DeviceCalendar {
  final all = <Calendar>[
    const Calendar(id: 'g', name: 'Kişisel', readOnly: false),
    const Calendar(id: 'h', name: 'Tatiller', readOnly: true),
  ];
  final events = <Event>[];
  int next = 0, writes = 0;

  Event add(
    String calendarId,
    String title,
    DateTime start,
    DateTime end, [
    String? description,
  ]) {
    final event = Event.fromMap({
      'eventId': 'e${next++}',
      'instanceId': 'e$next',
      'calendarId': calendarId,
      'title': title,
      'description': description,
      'startDate': start.millisecondsSinceEpoch,
      'endDate': end.millisecondsSinceEpoch,
      'isAllDay': false,
      'availability': 'busy',
      'status': 'confirmed',
      'isRecurring': false,
    });
    events.add(event);
    return event;
  }

  @override
  Future<List<Calendar>> listCalendars() async => [...all];
  @override
  Future<String> createCalendar({
    required String name,
    String? colorHex,
    CalendarOptionsAndroid? android,
    CalendarOptionsIos? ios,
  }) async {
    final id = 'own${next++}';
    all.add(Calendar(id: id, name: name, readOnly: false));
    return id;
  }

  @override
  Future<void> deleteCalendar(String calendarId) async {
    all.removeWhere((c) => c.id == calendarId);
    events.removeWhere((e) => e.calendarId == calendarId);
  }

  @override
  Future<List<Event>> listEvents(
    DateTime startDate,
    DateTime endDate, {
    List<String>? calendarIds,
  }) async => [
    for (final e in events)
      if (calendarIds!.contains(e.calendarId)) e,
  ];
  @override
  Future<String> createEvent({
    String? calendarId,
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    bool isAllDay = false,
    String? description,
    String? location,
    String? url,
    String? timeZone,
    EventAvailability availability = EventAvailability.busy,
    RecurrenceRule? recurrenceRule,
    List<Duration>? reminders,
    EventOptionsAndroid? android,
  }) async {
    writes++;
    return add(calendarId!, title, startDate, endDate, description).eventId;
  }

  @override
  Future<void> deleteEvent({required String instanceId}) async {
    writes++;
    events.removeWhere((e) => e.instanceId == instanceId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeMarks implements CalendarMarkStore {
  CalendarMark? mark;
  @override
  Future<CalendarMark?> readMark() async => mark;
  @override
  Future<void> writeMark(CalendarMark? value) async => mark = value;
}

const both = Account(
  'user@example.test',
  [
    Membership('m', 'Alan', [Role.teacher, Role.guardian]),
  ],
  (membershipId: 'm', role: Role.teacher),
);
Future<void> settle() => Future.delayed(const Duration(milliseconds: 5));

class Phone {
  final agenda = FakeAgenda();
  final store = FakeStore();
  final calendar = FakeCalendar();
  final home = FakeHome();

  Future<(SessionCubit, ConnectionsCubit)> start(
    SessionRepository sessions,
  ) async {
    final session = SessionCubit(
      sessions,
      hasLearning: true,
      hasConnections: true,
    );
    final cubit = ConnectionsCubit(
      agenda,
      store,
      calendar,
      home,
      session,
      now: () => now,
      settle: Duration.zero,
    );
    addTearDown(session.close);
    addTearDown(cubit.close);
    await session.start();
    await settle();
    return (session, cubit);
  }
}

class _Offline extends FakeSessions {
  _Offline() : super(both);
  @override
  Future<Account?> restore() async => throw Failure.offline;
}

Future<void> pump(
  WidgetTester tester,
  Phone phone, {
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
      connections: (
        agenda: phone.agenda,
        store: phone.store,
        calendar: phone.calendar,
        home: phone.home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (role == Role.teacher) {
    await press(tester, find.byTooltip('Hesabım'));
  }
  await press(tester, find.text('Bağlantılar'));
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting('tr');
  });

  group('what leaves the app', () {
    test('names stay inside until they are shown', () {
      expect(calendarEntries(sample, own).map((e) => e.title), [
        'Matematik',
        'Matematik',
      ]);
      expect(
        calendarEntries(sample, sharing(calendarNames: true)).first.title,
        'Matematik · Elif Test',
      );
      expect(
        encodeBoard(widgetBoard(sample, defaultSharing, now)),
        isNot(contains('Elif')),
      );
      final named = jsonDecode(
        encodeBoard(widgetBoard(sample, sharing(widgetNames: true), now)),
      );
      expect(named['lessons'][0]['person'], 'Elif Test');
      expect(named['tasks'][0]['person'], 'Elif Test');
    });

    test('a widget that is off gets no details', () {
      final off = widgetBoard(
        sample,
        sharing(small: false, medium: false),
        now,
      );
      expect([off.lessons, off.tasks], [isEmpty, isEmpty]);
      final small = widgetBoard(sample, sharing(medium: false), now);
      expect(small.lessons, hasLength(2));
      expect(small.tasks, isEmpty);
    });

    test('the board holds a week of open lessons and its own times', () {
      final board = widgetBoard(
        Agenda(
          lessons: [
            lesson(1, hours: -3),
            lesson(2, done: true),
            lesson(3),
            lesson(4, hours: 24 * 8),
          ],
        ),
        defaultSharing,
        now,
      );
      expect(board.lessons.single.start, lesson(3).start);
      expect(board.until, DateTime(2027));
      final times = boardTimes(board);
      expect(times, containsAll([lesson(3).start, lesson(3).end]));
      expect(times, contains(DateTime(2026, 12, 26)));
      expect(times.last, board.until);
    });

    test('choices survive storage, damaged ones fall back to hidden names', () {
      final value = sharing(
        calendar: CalendarMode.account,
        target: google,
        calendarNames: true,
        small: false,
      );
      expect(decodeSharing(encodeSharing(value)), value);
      expect(decodeSharing(encodeSharing(own)), own);
      expect(decodeSharing('{"calendar":"x"}'), defaultSharing);
      expect(decodeSharing(null), defaultSharing);
    });
  });

  group('phone calendar', () {
    late FakePhone phone;
    late FakeMarks marks;
    late PhoneLessonCalendar calendar;
    List<CalendarEntry> entries([Sharing? value]) =>
        calendarEntries(sample, value ?? own);
    setUp(() {
      phone = FakePhone();
      marks = FakeMarks();
      calendar = PhoneLessonCalendar(
        marks,
        name: 'Ders Defteri',
        device: phone,
      );
    });

    test(
      'writes once, follows changes and removes cancelled lessons',
      () async {
        await calendar.show(null, entries());
        expect(phone.all.last.name, 'Ders Defteri');
        expect(phone.events, hasLength(2));
        expect(phone.events.first.location, isNull);
        final writes = phone.writes;
        await calendar.show(null, entries());
        expect(phone.writes, writes);
        await calendar.show(
          null,
          calendarEntries(Agenda(lessons: [lesson(1, hours: 5)]), own),
        );
        expect(phone.events.single.startDate, lesson(1, hours: 5).start);
        expect(phone.all.where((c) => c.name == 'Ders Defteri'), hasLength(1));
      },
    );

    test('hiding names rewrites the events that show them', () async {
      final named = sharing(calendarNames: true);
      await calendar.show(null, entries(named));
      expect(phone.events.first.title, contains('Elif'));
      await calendar.show(null, entries());
      expect(phone.events, hasLength(2));
      expect(phone.events.map((e) => e.title).join(), isNot(contains('Elif')));
    });

    test('never touches the events of the user', () async {
      phone.add('g', 'Doktor', now, now.add(const Duration(hours: 1)));
      await calendar.show(google, entries());
      expect(phone.events, hasLength(3));
      await calendar.clear();
      expect(phone.events.single.title, 'Doktor');
      expect(marks.mark, isNull);
      // Without a mark there is nothing to look for.
      await calendar.clear();
      expect(phone.all, hasLength(2));
    });

    test('another choice empties the previous calendar', () async {
      await calendar.show(null, entries());
      await calendar.show(google, entries());
      expect(phone.all.map((c) => c.id), ['g', 'h']);
      expect(phone.events.map((e) => e.calendarId).toSet(), {'g'});
      await calendar.show(null, entries());
      expect(phone.events.map((e) => e.calendarId).toSet(), {
        phone.all.last.id,
      });
    });

    test('an own calendar with an event of the user is kept', () async {
      await calendar.show(null, entries());
      phone.add(phone.all.last.id, 'Not', now, now);
      await calendar.clear();
      expect(phone.events.single.title, 'Not');
      expect(phone.all.last.name, 'Ders Defteri');
    });

    test('a new installation finds its calendar again', () async {
      await calendar.show(null, entries());
      marks.mark = null;
      await calendar.show(null, entries());
      expect(phone.all.where((c) => c.name == 'Ders Defteri'), hasLength(1));
      expect(phone.events, hasLength(2));
    });

    test('a deleted or read-only calendar is reported', () async {
      for (final id in ['x', 'h']) {
        await expectLater(
          calendar.show((id: id, name: '', account: ''), entries()),
          throwsA(isA<CalendarGone>()),
        );
      }
      expect(marks.mark, isNull);
      expect((await calendar.calendars()).map((c) => c.id), ['g']);
    });
  });

  group('account', () {
    test('sign-out and another role remove the lessons', () async {
      final phone = Phone()..store.values['m.teacher'] = own;
      final (session, cubit) = await phone.start(FakeSessions(both));
      expect(phone.calendar.entries, hasLength(2));
      expect(phone.home.board!.lessons, hasLength(2));
      expect(phone.store.owner, 'm.teacher');
      phone.agenda.value = const Agenda();
      await session.select((membershipId: 'm', role: Role.guardian));
      await settle();
      // The guardian did not connect a calendar.
      expect(phone.calendar.entries, isNull);
      expect(phone.home.board!.lessons, isEmpty);
      await session.logout();
      await settle();
      expect(phone.home.board, isNull);
      expect(phone.store.owner, isNull);
      expect(cubit.state.agenda, isNull);
    });

    test('a late answer never writes after sign-out', () async {
      final phone = Phone()..store.values['m.teacher'] = own;
      phone.agenda.gate = Completer();
      final (session, _) = await phone.start(FakeSessions(both));
      await session.logout();
      phone.agenda.gate!.complete();
      await settle();
      expect(phone.calendar.entries, isNull);
      expect(phone.home.board, isNull);
    });

    test('a restart without a connection keeps the lessons', () async {
      final phone = Phone()..store.owner = 'm.teacher';
      await phone.start(_Offline());
      expect([phone.calendar.clears, phone.home.clears], [0, 0]);
      phone.agenda.error = Failure.offline;
      final (_, cubit) = await phone.start(FakeSessions(both));
      expect([phone.calendar.clears, phone.home.clears], [0, 0]);
      expect(cubit.state.failure, Failure.offline);
    });

    test('lost access empties the phone', () async {
      final phone = Phone()..store.values['m.teacher'] = own;
      final (_, cubit) = await phone.start(FakeSessions(both));
      phone.agenda.error = Failure.forbidden;
      await cubit.refresh();
      await settle();
      expect(phone.calendar.entries, isNull);
      expect(phone.home.board, isNull);
      expect(cubit.state.failure, Failure.forbidden);
    });

    test('the widget is emptied even when the calendar refuses', () async {
      final phone = Phone()..store.values['m.teacher'] = own;
      final (session, _) = await phone.start(FakeSessions(both));
      phone.calendar.error = StateError('no access');
      await session.logout();
      await settle();
      expect(phone.home.board, isNull);
    });

    test('a saved record refreshes the phone', () async {
      final phone = Phone()..store.values['m.teacher'] = own;
      await phone.start(FakeSessions(both));
      phone.agenda.value = Agenda(lessons: [lesson(9)]);
      phone.agenda.changed.add(null);
      await settle();
      expect(phone.calendar.entries!.single.lesson, id(9));
    });
  });

  group('saving', () {
    test('hides names without a connection', () async {
      final phone = Phone();
      phone.store.values['m.teacher'] = sharing(
        calendar: CalendarMode.own,
        calendarNames: true,
        widgetNames: true,
      );
      final (_, cubit) = await phone.start(FakeSessions(both));
      expect(phone.calendar.entries!.first.title, contains('Elif'));
      phone.agenda.error = Failure.offline;
      expect(await cubit.save(own), isTrue);
      expect(phone.calendar.entries!.first.title, 'Matematik');
      expect(encodeBoard(phone.home.board!), isNot(contains('Elif')));
      expect(phone.store.values['m.teacher'], own);
    });

    test('works after a start without a connection', () async {
      final named = sharing(
        calendar: CalendarMode.own,
        calendarNames: true,
        widgetNames: true,
      );
      final phone = Phone()
        ..store.owner = 'm.teacher'
        ..store.values['m.teacher'] = named
        ..agenda.error = Failure.offline;
      // Written before the restart.
      phone.calendar.entries = calendarEntries(sample, named);
      phone.home.board = widgetBoard(sample, named, now);
      final (_, cubit) = await phone.start(FakeSessions(both));
      expect(cubit.state.sharing, named);
      expect(phone.calendar.entries, hasLength(2));
      // Only the widget changed, so the calendar keeps its lessons.
      final hidden = sharing(calendar: CalendarMode.own, calendarNames: true);
      expect(await cubit.save(hidden), isTrue);
      expect(phone.home.board, isNull);
      expect(phone.calendar.entries, hasLength(2));
      expect(await cubit.save(own), isTrue);
      expect(phone.calendar.entries, isEmpty);
      expect(cubit.state.failure, Failure.offline);
      expect(cubit.state.agenda, isNull);
      expect(await cubit.save(sharing()), isTrue);
      expect(phone.calendar.entries, isNull);
      phone.agenda.error = null;
      await cubit.refresh();
      expect(phone.home.board!.lessons, hasLength(2));
      expect(encodeBoard(phone.home.board!), isNot(contains('Elif')));
    });

    test('a widget that was not updated is reported', () async {
      final phone = Phone();
      final (_, cubit) = await phone.start(FakeSessions(both));
      phone.home.error = StateError('x');
      expect(await cubit.save(own), isFalse);
      expect(cubit.state.homeFailed, isTrue);
      // The calendar does not depend on the widget.
      expect(phone.calendar.entries, hasLength(2));
      expect(cubit.state.problem, isNull);
      phone.home.error = null;
      await cubit.refresh();
      expect(cubit.state.homeFailed, isFalse);
    });

    test('turning the calendar off without access asks for it', () async {
      final phone = Phone()..store.values['m.teacher'] = own;
      final (_, cubit) = await phone.start(FakeSessions(both));
      phone.calendar
        ..granted = false
        ..error = StateError('PERMISSION_DENIED');
      expect(await cubit.save(sharing()), isFalse);
      expect(cubit.state.problem, CalendarProblem.blocked);
      phone.calendar
        ..granted = true
        ..error = null;
      await cubit.refresh();
      expect(cubit.state.problem, isNull);
      expect(phone.calendar.entries, isNull);
    });

    test('a refused permission stores nothing', () async {
      final phone = Phone()
        ..calendar.granted = false
        ..calendar.answer = false;
      final (_, cubit) = await phone.start(FakeSessions(both));
      expect(await cubit.save(own), isFalse);
      expect(cubit.state.problem, CalendarProblem.blocked);
      expect(phone.store.values, isEmpty);
      // The widget does not need the calendar.
      expect(await cubit.save(sharing(small: false)), isTrue);
      expect(phone.home.board!.small, isFalse);
    });

    test('a missing calendar and other errors are told apart', () async {
      final phone = Phone();
      final (_, cubit) = await phone.start(FakeSessions(both));
      phone.calendar.error = const CalendarGone();
      final account = sharing(calendar: CalendarMode.account, target: google);
      expect(await cubit.save(account), isFalse);
      expect(cubit.state.problem, CalendarProblem.gone);
      phone.calendar.error = StateError('x');
      await cubit.refresh();
      expect(cubit.state.problem, CalendarProblem.failed);
      phone.calendar.error = null;
      await cubit.refresh();
      expect(cubit.state.problem, isNull);
      expect(phone.calendar.target, google);
    });
  });

  testWidgets('a refused plan does not keep the old board on screen', (
    tester,
  ) async {
    final calls = <String>[];
    const channel = MethodChannel('home_widget');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'scheduleWidgetUpdates') {
        throw PlatformException(code: 'x');
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await expectLater(
      DeviceHomeBoard().show(null),
      throwsA(isA<PlatformException>()),
    );
    expect(calls.where((c) => c == 'updateWidget'), hasLength(2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  test('the agenda is read in local time', () async {
    final api = AgendaApi(
      SessionApi(
        Uri.parse('https://example.test/api/v1'),
        MockClient((request) async {
          expect(request.url.path, endsWith('/agenda'));
          return http.Response(
            jsonEncode({
              'lessons': [
                {
                  'id': id(1),
                  'startsAt': '2026-12-25T10:00:00.000Z',
                  'endsAt': '2026-12-25T10:45:00.000Z',
                  'done': false,
                  'title': 'Fen',
                  'person': 'Ada',
                },
              ],
              'tasks': [
                {
                  'title': 'Test',
                  'dueAt': '2026-12-26T10:00:00.000Z',
                  'person': 'Ada',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
        _Token(),
      ),
    );
    final value = await api.agenda();
    expect(value.lessons.single.start.isUtc, isFalse);
    expect(value.lessons.single.start.toUtc(), DateTime.utc(2026, 12, 25, 10));
    expect(value.tasks.single.title, 'Test');
  });

  group('screens', () {
    testWidgets('D63 connects the own calendar without names', (tester) async {
      final phone = Phone();
      await pump(tester, phone);
      expect(find.text('Öğrenci adları'), findsNothing);
      await press(tester, find.text('Telefon takvimi'));
      expect(find.text('Öğrenci adları'), findsOneWidget);
      expect(phone.calendar.entries, isNull);
      await press(tester, find.text('Ayarları kaydet'));
      expect(find.text('Kaydedildi'), findsOneWidget);
      expect(phone.calendar.entries!.first.title, 'Matematik');
      await press(tester, find.text('Öğrenci adları'));
      await press(tester, find.text('Ayarları kaydet'));
      expect(phone.calendar.entries!.first.title, 'Matematik · Elif Test');
      await press(tester, find.text('Takvimde gösterme'));
      await press(tester, find.text('Ayarları kaydet'));
      expect(phone.calendar.entries, isNull);
    });

    testWidgets('D63 picks a calendar of an account', (tester) async {
      final phone = Phone();
      await pump(tester, phone);
      await press(tester, find.text('Google veya başka hesap'));
      await press(tester, find.text('demo@example.test'));
      expect(find.text('Kişisel · demo@example.test'), findsOneWidget);
      await press(tester, find.text('Ayarları kaydet'));
      expect(phone.calendar.target, google);
    });

    testWidgets('D63 leads to the settings when access is refused', (
      tester,
    ) async {
      final phone = Phone()
        ..calendar.granted = false
        ..calendar.answer = false;
      await pump(tester, phone);
      await press(tester, find.text('Google veya başka hesap'));
      expect(find.text('Takvim seç'), findsNothing);
      await press(tester, find.text('Takvim izni kapalı'));
      expect(phone.calendar.settings, 1);
    });

    testWidgets('D81 shows the next lesson and turns a widget off', (
      tester,
    ) async {
      final phone = Phone();
      await pump(tester, phone);
      await press(tester, find.text('Ana ekran araçları'));
      expect(find.text('14.00 · Matematik'), findsOneWidget);
      await press(tester, find.text('Küçük'));
      await press(tester, find.text('Gizlilik'));
      await press(tester, find.text('Tercihleri kaydet'));
      expect(phone.home.board!.small, isFalse);
      expect(phone.home.board!.lessons.first.person, 'Elif Test');
      await press(tester, find.byTooltip('Geri dön'));
      expect(find.text('Takvim ve eşitleme'), findsOneWidget);
    });

    testWidgets('choices are open without a connection', (tester) async {
      final phone = Phone()..agenda.error = Failure.offline;
      await pump(tester, phone);
      expect(find.text('Telefon takvimi'), findsOneWidget);
      await press(tester, find.text('Ana ekran araçları'));
      // Unknown lessons are not reported as none.
      expect(find.text('Ders yok'), findsNothing);
      await press(tester, find.text('Orta'));
      await press(tester, find.text('Tercihleri kaydet'));
      expect(phone.store.values['m.teacher']!.medium, isFalse);
    });

    testWidgets('D81 tells when the widget was not updated', (tester) async {
      final phone = Phone();
      await pump(tester, phone);
      await press(tester, find.text('Ana ekran araçları'));
      phone.home.error = StateError('x');
      await press(tester, find.text('Gizlilik'));
      await press(tester, find.text('Tercihleri kaydet'));
      expect(find.text('Kaydedildi'), findsNothing);
      phone.home.error = null;
      await press(tester, find.text('Ana ekran aracı güncellenemedi'));
      expect(find.text('Ana ekran aracı güncellenemedi'), findsNothing);
      expect(phone.home.board!.lessons.first.person, 'Elif Test');
    });

    testWidgets('a student has no names to hide', (tester) async {
      final phone = Phone();
      await pump(tester, phone, role: Role.student);
      await press(tester, find.text('Telefon takvimi'));
      expect(find.text('Öğrenci adları'), findsNothing);
      await press(tester, find.text('Ana ekran araçları'));
      expect(find.text('Gizlilik'), findsNothing);
    });

    for (final (name, size, scale) in [
      ('390', const Size(390, 844), 1.0),
      ('320', const Size(320, 568), 1.0),
      ('320 at 200%', const Size(320, 568), 2.0),
    ]) {
      for (final brightness in Brightness.values) {
        testWidgets('D63 and D81 fit $name ${brightness.name}', (tester) async {
          final phone = Phone();
          phone.store.values['m.teacher'] = sharing(
            calendar: CalendarMode.account,
            target: google,
          );
          phone.calendar.error = const CalendarGone();
          await pump(
            tester,
            phone,
            size: size,
            scale: scale,
            brightness: brightness,
          );
          expect(find.text('Seçilen takvim bulunamadı'), findsOneWidget);
          await press(tester, find.text('Ana ekran araçları'));
          // The button is built only when it is scrolled into view.
          await tester.scrollUntilVisible(
            find.text('Tercihleri kaydet'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}

class _Token implements SessionStore {
  @override
  Future<String?> read() async => 'test';
  @override
  Future<void> save(String? value) async {}
}
