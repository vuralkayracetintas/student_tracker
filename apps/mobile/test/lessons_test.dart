import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/dashboard/domain/dashboard.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/lessons/domain/lessons.dart';
import 'package:student_tracker/features/lessons/presentation/lesson_bloc.dart';
import 'package:student_tracker/features/students/domain/student_repository.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'synthetic';
  @override
  Future<void> save(String? value) async {}
}

class _Sessions extends FakeSessions {
  _Sessions([super.value = FakeSessions.teacher]);
  bool offline = false;
  @override
  Future<Account?> restore() async {
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (offline) throw Failure.offline;
    return super.restore();
  }
}

class _Dashboard implements DashboardRepository {
  Failure? failure;
  Completer<void>? gate;
  void Function()? onLoad;
  final days = <DateTime>[];
  @override
  Future<DashboardSummary> load(DateTime day) async {
    days.add(day);
    onLoad?.call();
    await gate?.future;
    if (failure case final error?) throw error;
    return DashboardSummary(
      day: day,
      teacher: '',
      todayCount: 0,
      studentCount: 1,
      weekCount: 0,
    );
  }
}

class _Repository implements LessonRepository {
  Completer<void>? refreshGate;
  Completer<String>? attachmentGate;
  bool failWeek = false;
  int detailReads = 0;
  Availability? hours;
  int seconds = 0;
  String pricing = 'free';
  final weeks = <DateTime>[];
  Object? writeFailure;
  bool pending = false;
  bool group = false;
  int groupVersion = 4, memberVersion = 2;
  bool memberLeft = false;
  Failure? conflictOnce;
  void Function()? beforeConflict;
  bool durationRequired = false;
  Fields? last;
  final start = DateTime.now();
  final keys = <String>[];
  bool fail = false, running = false;
  LessonStatus status = LessonStatus.planned;
  final notes = <LessonNote>[];
  Lesson get row => Lesson(
    id: 'lesson',
    groupName: group ? 'Fen grubu' : null,
    participants: group
        ? [
            (
              id: 'lesson',
              name: 'Ada',
              version: 1,
              pricing: 'package',
              attended: null,
            ),
            if (!memberLeft)
              (
                id: 'second',
                name: 'Ece',
                version: memberVersion,
                pricing: 'package',
                attended: null,
              ),
          ]
        : const [],
    name: 'Örnek Işık',
    subject: 'Fen',
    start: start,
    end: start.add(const Duration(hours: 1)),
    pending: pending,
    seconds: seconds,
    pricing: pricing,
    status: status,
    online: false,
    location: 'Derslik',
    notes: List.of(notes),
    running: running,
    topic: 'Kütle',
    topics: [(start: start.subtract(const Duration(days: 7)), topic: 'Hacim')],
  );
  @override
  Future<CalendarWeek> week(DateTime day) async {
    weeks.add(day);
    if (failWeek) throw Failure.offline;
    await refreshGate?.future;
    return CalendarWeek(
      [row],
      hours: hours,
      groups: group
          ? [
              (
                id: 'g',
                version: groupVersion,
                name: 'Fen grubu',
                subject: 'Fen',
              ),
            ]
          : const [],
      students: const [Student('child', 'Örnek Işık', 'Fen')],
      requests: [
        (
          id: 'request',
          name: 'Örnek Işık',
          start: start,
          minutes: 60,
          proposed: false,
        ),
      ],
    );
  }

  @override
  Future<Lesson> lesson(String id) async {
    detailReads++;
    return row;
  }

  @override
  Future<String> attachment(String id, String noteId) =>
      attachmentGate?.future ?? Future.value('YWJj');
  @override
  Future<String> save(
    Operation operation,
    String? id,
    Fields fields,
    String key,
  ) async {
    last = fields;
    if (writeFailure case final error?) throw error;
    if (conflictOnce case final error?) {
      conflictOnce = null;
      beforeConflict?.call();
      throw error;
    }
    keys.add(key);
    if (fail) {
      fail = false;
      throw Failure.offline;
    }
    if (operation == Operation.transition) {
      if (fields['action'] == 'noteVisibility') {
        final note = notes.single;
        notes[0] = (
          id: note.id,
          text: note.text,
          visibility: fields['visibility'] as String,
          hasAttachment: note.hasAttachment,
        );
      } else if (fields['action'] == 'undoStart') {
        status = LessonStatus.planned;
        running = false;
        seconds = 0;
      } else {
        status = LessonStatus.active;
        running = fields['action'] != 'pause';
      }
    }
    if (operation == Operation.complete &&
        durationRequired &&
        !fields.containsKey('seconds')) {
      throw Failure.durationRequired;
    }
    if (operation == Operation.complete || operation == Operation.attendance) {
      status = LessonStatus.completed;
      running = false;
    }
    if (operation == Operation.notes) {
      notes.add((
        id: 'note',
        text: fields['text'] as String,
        visibility: fields['visibility'] as String,
        hasAttachment: false,
      ));
    }
    return 'lesson';
  }
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> start(
    WidgetTester tester,
    _Repository repo, {
    _Dashboard? dashboard,
    FakeSessions? sessions,
    DateTime Function()? now,
  }) async {
    await tester.pumpWidget(
      DersDefteriApp(
        repository: dashboard ?? _Dashboard(),
        sessions: sessions ?? FakeSessions(FakeSessions.teacher),
        invitations: FakeInvitations(),
        students: FakeStudents()
          ..records.add(const Student("id", "Örnek Işık", "Fen")),
        day: repo.start,
        lessons: repo,
        now: now ?? () => repo.start,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapOn(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target.last);
    await tester.pumpAndSettle();
    await tester.tap(target.last);
    await tester.pumpAndSettle();
  }

  Future<void> restart(WidgetTester tester, {bool settle = true}) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    if (settle) await tester.pumpAndSettle();
  }

  Account linked(Role role) => Account(
    'linked@example.test',
    [
      Membership('area', 'Alan', [role]),
    ],
    (membershipId: 'area', role: role),
    links: const [(fullName: 'Örnek Işık', subject: 'Fen')],
  );

  test(
    'a confirmed withdrawal waits for the in-flight refresh and is sent once',
    () async {
      final repo = _Repository()
        ..notes.add((
          id: 'n',
          text: 'Not',
          visibility: 'both',
          hasAttachment: true,
        ));
      final bloc = LessonBloc(
        repo,
        Role.teacher,
        repo.start,
        initialId: 'lesson',
      );
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s.detail != null);
      final gate = repo.refreshGate = Completer<void>();
      bloc.add(Refresh.onReturn(repo.start, 'lesson'));
      await bloc.stream.firstWhere((s) => s.busy);
      final submit = Submit(Operation.transition, {
        'action': 'noteVisibility',
        'version': 0,
        'noteId': 'n',
        'visibility': 'private',
      }, id: 'lesson');
      bloc
        ..add(submit)
        ..add(submit);
      await Future<void>.delayed(Duration.zero);
      expect(repo.keys, isEmpty);
      gate.complete();
      await Future<void>.delayed(Duration.zero);
      expect(repo.keys, [submit.key]);
      expect(repo.notes.single.visibility, 'private');
    },
  );

  testWidgets(
    'offline return hides yesterday and retries the session on the new day',
    (tester) async {
      final repo = _Repository(),
          sessions = _Sessions(),
          dashboard = _Dashboard();
      var today = repo.start;
      await start(
        tester,
        repo,
        dashboard: dashboard,
        sessions: sessions,
        now: () => today,
      );
      sessions.offline = true;
      today = today.add(const Duration(days: 1));
      await restart(tester);
      expect(find.textContaining('Sunucuya ulaşılamadı'), findsOneWidget);
      sessions.offline = false;
      await tapOn(tester, find.text('Yeniden dene'));
      expect(dashboard.days.last, today);
    },
  );

  testWidgets(
    'new day is applied after leaving a preserved plan and again on next resume',
    (tester) async {
      final repo = _Repository();
      var today = repo.start;
      await start(tester, repo, now: () => today);
      await tapOn(tester, find.byIcon(Icons.add_rounded));
      today = today.add(const Duration(days: 1));
      await restart(tester);
      expect(find.text('Ders tekrarı'), findsOneWidget);
      await tapOn(tester, find.byIcon(Icons.arrow_back_ios_new));
      expect(repo.weeks.last, today);
      today = today.add(const Duration(days: 1));
      await restart(tester);
      expect(repo.weeks.last, today);
    },
  );

  for (final role in Role.values) {
    testWidgets('offline calendar recovery for ${role.name}', (tester) async {
      final sessions = _Sessions(
        role == Role.teacher ? FakeSessions.teacher : linked(role),
      );
      await start(tester, _Repository(), sessions: sessions);
      await tapOn(
        tester,
        role == Role.teacher
            ? find.byIcon(Icons.calendar_today_outlined)
            : find.text('Takvim'),
      );
      final row = find.textContaining('·  Örnek Işık');
      expect(row, findsOneWidget);
      sessions.offline = true;
      await restart(tester, settle: false);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(row, findsNothing);
      expect(find.textContaining('Sunucuya ulaşılamadı'), findsOneWidget);
      expect(find.text('Çıkış yap'), findsOneWidget);
      sessions.offline = false;
      await tapOn(tester, find.text('Yeniden dene'));
      expect(row, findsOneWidget);
      await tapOn(tester, row);
      expect(find.text('Ders detayı'), findsOneWidget);
      sessions.offline = true;
      await restart(tester);
      expect(find.text('Ders detayı'), findsNothing);
      expect(find.text('Yeniden dene'), findsOneWidget);
      sessions.offline = false;
      await tapOn(tester, find.text('Yeniden dene'));
      expect(find.text('Ders detayı'), findsOneWidget);
    });
  }

  for (final role in [Role.teacher, Role.student]) {
    testWidgets('offline retry restores ${role.name} draft', (tester) async {
      final sessions = _Sessions(
        role == Role.teacher ? FakeSessions.teacher : linked(role),
      );
      await start(tester, _Repository(), sessions: sessions);
      if (role == Role.teacher) {
        await tapOn(tester, find.byIcon(Icons.add_rounded));
        await tapOn(tester, find.text('Örnek Işık'));
      } else {
        await tapOn(tester, find.text('Takvim'));
        await tapOn(tester, find.text('Ders talep et'));
      }
      await tester.enterText(find.byType(TextFormField).first, '47');
      sessions.offline = true;
      await restart(tester);
      expect(find.text('47'), findsNothing);
      expect(find.text('Yeniden dene'), findsOneWidget);
      sessions.offline = false;
      await tapOn(tester, find.text('Yeniden dene'));
      expect(find.text('47'), findsOneWidget);
    });
  }

  testWidgets('manual day wins after a failed midnight refresh', (
    tester,
  ) async {
    final repo = _Repository();
    var today = repo.start;
    await start(tester, repo, now: () => today);
    await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
    repo.failWeek = true;
    today = today.add(const Duration(days: 1));
    await restart(tester);
    expect(find.textContaining('Sunucuya ulaşılamadı'), findsOneWidget);
    repo.failWeek = false;
    await tapOn(tester, find.byIcon(Icons.chevron_right).first);
    expect(
      repo.weeks.last,
      DateTime(repo.start.year, repo.start.month, repo.start.day + 7),
    );
  });

  for (final role in [Role.student, Role.guardian]) {
    testWidgets('late attachment cannot restore withdrawn ${role.name} note', (
      tester,
    ) async {
      final response = Completer<String>();
      final repo = _Repository()
        ..attachmentGate = response
        ..notes.add((
          id: 'n',
          text: 'Önceki paylaşım',
          visibility: 'both',
          hasAttachment: true,
        ));
      await start(tester, repo, sessions: _Sessions(linked(role)));
      await tapOn(tester, find.text('Takvim'));
      await tapOn(tester, find.textContaining('·  Örnek Işık'));
      final open = find.text('Görseli aç');
      await tester.ensureVisible(open);
      await tester.pumpAndSettle();
      await tester.tap(open);
      await tester.pump();
      repo.notes.clear();
      final recheck = repo.refreshGate = Completer<void>();
      await restart(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      final readsBeforeResponse = repo.detailReads;
      expect(find.text('Önceki paylaşım'), findsNothing);
      if (role == Role.student) {
        response.completeError(Failure.notFound);
      } else {
        response.complete('YWJj');
      }
      await tester.pump();
      expect(find.text('Önceki paylaşım'), findsNothing);
      recheck.complete();
      await tester.pumpAndSettle();
      expect(readsBeforeResponse, 2);
      expect(find.text('Ders detayı'), findsOneWidget);
      expect(find.text('Önceki paylaşım'), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(find.text('Yeniden dene'), findsNothing);
    });
  }
  testWidgets('student request and its retry key survive backgrounding', (
    tester,
  ) async {
    final repo = _Repository();
    final sessions = _Sessions(
      const Account(
        'linked@example.test',
        [
          Membership('area', 'Alan', [Role.student]),
        ],
        (membershipId: 'area', role: Role.student),
        links: [(fullName: 'Örnek Işık', subject: 'Fen')],
      ),
    );
    await start(tester, repo, sessions: sessions);
    await tapOn(tester, find.text('Takvim'));
    await tapOn(tester, find.text('Ders talep et'));
    await tester.enterText(find.byType(TextFormField).first, '45');
    await restart(tester);
    expect(find.text('45'), findsOneWidget);
    repo.fail = true;
    await tapOn(tester, find.text('Kaydet'));
    expect(repo.keys, hasLength(1));
    await restart(tester);
    expect(find.text('45'), findsOneWidget);
    await tapOn(tester, find.text('Kaydet'));
    expect(repo.keys, [repo.keys.first, repo.keys.first]);
    expect(repo.last?['minutes'], 45);
  });

  for (final error in [Failure.expired, Failure.forbidden]) {
    testWidgets('dashboard handles access loss $error without a retry loop', (
      tester,
    ) async {
      final dashboard = _Dashboard()..failure = error;
      await start(tester, _Repository(), dashboard: dashboard);
      expect(
        find.text(
          error == Failure.expired
              ? 'Hoş geldin!'
              : 'Bu alana erişilemiyor. Üyeliklerini yenile.',
        ),
        findsOneWidget,
      );
      expect(dashboard.days, hasLength(1));
    });
  }
  testWidgets(
    'dashboard resumes on the new day and refreshes calendar and active timer',
    (tester) async {
      final dashboard = _Dashboard();
      final repo = _Repository()..status = LessonStatus.active;
      var day = repo.start.subtract(const Duration(days: 1));
      await start(tester, repo, dashboard: dashboard, now: () => day);
      day = repo.start;
      await restart(tester);
      expect(dashboard.days.last, day);
      await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
      await restart(tester);
      expect(repo.weeks, hasLength(2));
      await tapOn(tester, find.textContaining('·  Örnek Işık'));
      repo.seconds = 300;
      await restart(tester);
      expect(find.text('0:05:00'), findsOneWidget);
      await tapOn(tester, find.text('Yeni not'));
      await tester.enterText(find.byType(TextFormField).first, 'Taslak');
      await restart(tester);
      expect(find.text('Taslak'), findsOneWidget);
    },
  );
  testWidgets('calendar follows midnight when today was selected', (
    tester,
  ) async {
    final repo = _Repository();
    var day = repo.start.subtract(const Duration(days: 1));
    await start(tester, repo, now: () => day);
    await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
    expect(repo.weeks.last, day);
    day = repo.start;
    await restart(tester);
    expect(repo.weeks.last, day);
  });
  testWidgets('a dashboard denial restores the changed membership', (
    tester,
  ) async {
    final sessions = FakeSessions(FakeSessions.teacher);
    final dashboard = _Dashboard()
      ..failure = Failure.forbidden
      ..onLoad = () {
        sessions.value = const Account('teacher@example.test', [], null);
      };
    await start(
      tester,
      _Repository(),
      sessions: sessions,
      dashboard: dashboard,
    );
    expect(find.text('Öğretmen alanı aç'), findsOneWidget);
    expect(dashboard.days, hasLength(1));
  });
  testWidgets(
    'a late response from a closed dashboard does not close the calendar',
    (tester) async {
      final gate = Completer<void>();
      final dashboard = _Dashboard()
        ..gate = gate
        ..failure = Failure.expired;
      await start(tester, _Repository(), dashboard: dashboard);
      await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Müsait saatlerim'), findsOneWidget);
    },
  );
  testWidgets('calendar add reopens after returning from new lesson', (
    tester,
  ) async {
    await start(tester, _Repository());
    await tapOn(tester, find.byIcon(Icons.add_rounded));
    expect(find.text('Ders tekrarı'), findsOneWidget);
    await tapOn(tester, find.byIcon(Icons.arrow_back_ios_new));
    await tapOn(tester, find.byIcon(Icons.add_rounded));
    expect(find.text('Ders tekrarı'), findsOneWidget);
    await tapOn(tester, find.text('Örnek Işık'));
    await tapOn(tester, find.text('Kaydet'));
    await tapOn(tester, find.byIcon(Icons.arrow_back_ios_new));
    await tapOn(tester, find.byIcon(Icons.add_rounded));
    expect(find.text('Ders tekrarı'), findsOneWidget);
  });
  testWidgets('teacher confirms undo and can withdraw and share a note again', (
    tester,
  ) async {
    final repo = _Repository()
      ..status = LessonStatus.active
      ..seconds = 210;
    repo.notes.add((
      id: 'note',
      text: 'Hazırlık',
      visibility: 'both',
      hasAttachment: true,
    ));
    await start(tester, repo);
    Future<void> press(String text) => tapOn(tester, find.text(text));
    await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
    await tapOn(tester, find.textContaining('·  Örnek Işık'));
    await press('Başlatmayı geri al');
    await press('Vazgeç');
    expect(repo.keys, isEmpty);
    await press('Başlatmayı geri al');
    await press('Başlatmayı geri al');
    expect(repo.last?['confirmed'], true);
    expect(find.text('Dersi başlat'), findsOneWidget);
    expect(find.text('Hazırlık'), findsOneWidget);
    await press('Paylaşımı geri al');
    await press('Paylaşımı geri al');
    expect(repo.last?['noteId'], 'note');
    expect(repo.last?['visibility'], 'private');
    await press('Notu paylaş');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Paylaş'))
          .onPressed,
      isNull,
    );
    await press('Veli');
    await press('Paylaş');
    expect(repo.last?['visibility'], 'guardian');
    expect(repo.notes.single.hasAttachment, isTrue);
  });
  testWidgets('midnight is the end of the selected availability day', (
    tester,
  ) async {
    final repo = _Repository();
    await start(tester, repo);
    await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
    await tapOn(tester, find.text('Müsait saatlerim'));
    await tapOn(tester, find.textContaining('Bitiş ·'));
    Navigator.of(tester.element(find.byType(TimePickerDialog)))
        .pop(const TimeOfDay(hour: 0, minute: 0));
    await tester.pumpAndSettle();
    expect(find.text('Bitiş · 24:00'), findsOneWidget);
    await tapOn(tester, find.text('Kaydet'));
    expect(repo.last?['end'], 1440);
    repo.hours = (
      weekdays: [1],
      start: 540,
      end: 1440,
      gap: 0,
      holidays: <String>[],
    );
    await restart(tester);
    await tapOn(tester, find.text('Müsait saatlerim'));
    expect(find.text('Bitiş · 24:00'), findsOneWidget);
    await tapOn(tester, find.text('Kaydet'));
    expect(repo.last?['end'], 1440);
  });
  testWidgets(
    'empty package on correction keeps the previous charge and gives relevant guidance',
    (tester) async {
      final repo = _Repository()
        ..pricing = 'package'
        ..status = LessonStatus.completed
        ..writeFailure = Failure.packageEmpty;
      await start(tester, repo);
      await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
      await tapOn(tester, find.textContaining('·  Örnek Işık'));
      await tapOn(tester, find.text('Dersi düzelt'));
      expect(find.text('Ücret türü · Paket'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).last, 'Yoklama');
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('Kaydet'));
      expect(find.textContaining('Önceki kayıt korundu'), findsOneWidget);
      expect(
        find.textContaining('ücret türünü değiştirebilirsin'),
        findsNothing,
      );
    },
  );
  test('lesson conflicts distinguish package and duration errors', () async {
    for (final entry in {
      'PACKAGE_EMPTY': Failure.packageEmpty,
      'DURATION_REQUIRED': Failure.durationRequired,
      'LESSON_CONFLICT': Failure.conflict,
    }.entries) {
      final api = SessionApi(
        Uri.parse('https://example.test/api/v1'),
        MockClient((_) async => http.Response('{"code":"${entry.key}"}', 409)),
        _Store(),
      );
      await expectLater(
        api.authenticated('/lessons/id/complete', body: {}),
        throwsA(entry.value),
      );
    }
  });
  test(
    'availability retry reuses key even when list instances change',
    () async {
      final repo = _Repository()..fail = true;
      final bloc = LessonBloc(repo, Role.teacher, DateTime.now());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s.week != null);
      Submit save() => Submit(Operation.hours, {
        'weekdays': [1, 3],
      });
      bloc.add(save());
      await bloc.stream.firstWhere((s) => s.failure != null);
      bloc.add(save());
      await bloc.stream.firstWhere((s) => !s.busy && s.failure == null);
      expect(repo.keys, hasLength(2));
      expect(repo.keys.first, repo.keys.last);
    },
  );
  testWidgets('pending lesson can be recorded without starting a timer', (
    tester,
  ) async {
    final repo = _Repository()..pending = true;
    await tester.pumpWidget(
      DersDefteriApp(
        repository: FakeDashboardRepository(),
        sessions: FakeSessions(FakeSessions.teacher),
        invitations: FakeInvitations(),
        students: FakeStudents(),
        day: DateTime.now(),
        lessons: repo,
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byIcon(Icons.calendar_today_outlined));
    await tap(find.textContaining('·  Örnek Işık').first);
    await tap(find.text('Ders sonu'));
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Dersi tamamla'),
          )
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextFormField).first, '1800');
    await tester.pumpAndSettle();
    await tap(find.text('Dersi tamamla'));
    expect(repo.last?['seconds'], 1800);
    expect(repo.keys, hasLength(1));
  });
  test(
    'a failed write retries the same key and ignores concurrent taps',
    () async {
      final repo = _Repository()..fail = true;
      final bloc = LessonBloc(repo, Role.teacher, DateTime.now());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s.week != null);
      final event = Submit(Operation.plan, {});
      bloc
        ..add(event)
        ..add(event);
      final failed = await bloc.stream.firstWhere((s) => s.failure != null);
      bloc.add(failed.retry!);
      await bloc.stream.firstWhere((s) => s.detail != null);
      expect(repo.keys, [event.key, event.key]);
    },
  );
  for (final role in [Role.student, Role.guardian]) {
    testWidgets('linked program is read only for $role', (tester) async {
      final account = Account(
        'linked@example.test',
        [
          Membership('area', 'Alan', [role]),
        ],
        (membershipId: 'area', role: role),
        links: const [(fullName: 'Örnek Işık', subject: 'Fen')],
      );
      await tester.pumpWidget(
        DersDefteriApp(
          repository: FakeDashboardRepository(),
          sessions: FakeSessions(account),
          invitations: FakeInvitations(),
          students: FakeStudents(),
          day: DateTime.now(),
          lessons: _Repository(),
        ),
      );
      await tester.pumpAndSettle();
      final calendar = find.text('Takvim');
      await tester.ensureVisible(calendar);
      await tester.tap(calendar);
      await tester.pumpAndSettle();
      expect(find.text('Yeni ders'), findsNothing);
      expect(
        find.text('Ders talep et'),
        role == Role.student ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.textContaining('·  Örnek Işık'));
      await tester.pumpAndSettle();
      expect(find.text('Ders detayı'), findsOneWidget);
      expect(find.text('Dersi başlat'), findsNothing);
      expect(find.text('Yeni not'), findsNothing);
      expect(find.text('Başlatmayı geri al'), findsNothing);
      expect(find.text('Paylaşımı geri al'), findsNothing);
    });
  }
  for (final brightness in Brightness.values) {
    for (final small in [false, true]) {
      testWidgets('D16 separate group attendance $brightness small=$small', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = small
            ? const Size(320, 568)
            : const Size(390, 844);
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.textScaleFactorTestValue = small ? 2 : 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
          tester.platformDispatcher.clearPlatformBrightnessTestValue();
        });
        final repo = _Repository()..group = true;
        await start(tester, repo);
        await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
        await tapOn(tester, find.text('Yeni ders'));
        await tapOn(tester, find.text('Gruplarım'));
        await tapOn(tester, find.text('Fen grubu'));
        await tapOn(tester, find.text('Kaydet'));
        expect(repo.last!['groupVersion'], 4);
        expect(repo.last!.containsKey('studentId'), false);
        await tapOn(tester, find.text('Dersi başlat'));
        await tapOn(tester, find.text('Yoklama'));
        await tapOn(tester, find.text('Katılmadı').last);
        await tapOn(tester, find.text('Ödev ata'));
        await tapOn(tester, find.widgetWithText(FilterChip, 'Ece'));
        await tester.enterText(
          find.byKey(const ValueKey('Başlık')),
          'Yeni deneme',
        );
        await tester.pumpAndSettle();
        await tapOn(tester, find.text('Dersi tamamla'));
        expect((repo.last!['homework'] as Map)['lessonIds'], ['lesson']);
        final entries = repo.last!['participants'] as List;
        expect(entries.first['attended'], true);
        expect(entries.last['attended'], false);
        expect(entries.last['chargeAbsent'], false);
        expect(entries.last['id'], 'second');
        expect(entries.last['version'], 2);
        expect(tester.takeException(), isNull);
      });
      testWidgets(
        'calendar, plan, requests, note and completion $brightness small=$small',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = small
              ? const Size(320, 568)
              : const Size(390, 844);
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          tester.platformDispatcher.textScaleFactorTestValue = small ? 2 : 1;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
            tester.platformDispatcher.clearTextScaleFactorTestValue();
            tester.platformDispatcher.clearPlatformBrightnessTestValue();
          });
          final repo = _Repository();
          final students = FakeStudents()
            ..records.add(const Student('id', 'Örnek Işık', 'Fen'));
          await tester.pumpWidget(
            DersDefteriApp(
              repository: FakeDashboardRepository(),
              sessions: FakeSessions(FakeSessions.teacher),
              invitations: FakeInvitations(),
              students: students,
              day: DateTime.now(),
              lessons: repo,
            ),
          );
          await tester.pumpAndSettle();
          Future<void> tap(Finder target) async {
            await tester.ensureVisible(target.last);
            await tester.pumpAndSettle();
            await tester.tap(target.last);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }

          Future<void> press(String label) => tap(find.text(label));
          Future<void> back() => tap(find.byIcon(Icons.arrow_back_ios_new));
          await tap(find.byIcon(Icons.calendar_today_outlined));
          await press('Müsait saatlerim');
          await back();
          await press('Ders talepleri');
          await press('Saat önerisi gönder');
          await back();
          await back();
          await press('Yeni ders');
          await press('Örnek Işık');
          await press('Ders tekrarı');
          await press('Kaydet');
          await press('Dersi başlat');
          await press('Duraklat');
          await press('Yeni not');
          await tester.enterText(
            find.byType(TextFormField).first,
            'Özel çalışma',
          );
          await tester.pumpAndSettle();
          await press('Kaydet');
          expect(repo.notes.single.visibility, 'private');
          await press('Devam et');
          await press('Ders sonu');
          repo.durationRequired = !small;
          await press('Dersi tamamla');
          if (!small) {
            expect(find.text('Net süre (saniye)'), findsOneWidget);
            await tester.enterText(find.byType(TextFormField).first, '1800');
            await tester.pumpAndSettle();
            await press('Dersi tamamla');
            expect(repo.last?['seconds'], 1800);
          }
          expect(find.text('Ders özeti'), findsOneWidget);
          await press('Önceki derslerde işlenen konular');
          expect(find.text('Hacim'), findsOneWidget);
          await press('Dersi düzelt');
          expect(
            tester
                .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Kaydet'),
                )
                .onPressed,
            isNull,
          );
          expect(find.text('Düzeltme gerekçesi'), findsOneWidget);
          await tester.enterText(
            find.byType(TextFormField).last,
            'Süre düzeltmesi',
          );
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Kaydet'),
                )
                .onPressed,
            isNotNull,
          );
        },
      );
    }
  }

  testWidgets(
    'M2 group attendance shows participant pricing, names failing package students, and keeps draft',
    (tester) async {
      final repo = _Repository()
        ..group = true
        ..pricing = 'package';
      await start(tester, repo);
      await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
      await tapOn(tester, find.text('Yeni ders'));
      await tapOn(tester, find.text('Gruplarım'));
      await tapOn(tester, find.text('Fen grubu'));
      await tapOn(tester, find.text('Kaydet'));
      await tapOn(tester, find.text('Dersi başlat'));
      await tapOn(tester, find.text('Yoklama'));
      expect(find.textContaining('Paket'), findsAtLeastNWidgets(2));
      await tester.enterText(
        find.byType(TextFormField).first,
        'Korunan konu taslağı',
      );
      await tester.pumpAndSettle();
      repo.writeFailure = const PackageEmptyFailure(['lesson', 'second']);
      await tapOn(tester, find.text('Dersi tamamla'));
      expect(find.textContaining('Ada, Ece'), findsOneWidget);
      expect(find.text('Korunan konu taslağı'), findsOneWidget);
    },
  );

  Future<_Repository> planGroup(WidgetTester tester) async {
    final repo = _Repository()..group = true;
    await start(tester, repo);
    await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
    await tapOn(tester, find.text('Yeni ders'));
    await tapOn(tester, find.text('Gruplarım'));
    await tapOn(tester, find.text('Fen grubu'));
    return repo;
  }

  Future<_Repository> rollCall(WidgetTester tester) async {
    final repo = await planGroup(tester);
    await tapOn(tester, find.text('Kaydet'));
    await tapOn(tester, find.text('Dersi başlat'));
    await tapOn(tester, find.text('Yoklama'));
    await tapOn(tester, find.text('Katılmadı').last);
    final topic = find.widgetWithText(TextFormField, 'Korunan taslak');
    await tester.enterText(find.byType(TextFormField).first, 'Korunan taslak');
    await tester.pumpAndSettle();
    expect(topic, findsOneWidget);
    return repo;
  }

  int sentVersion(_Repository repo) =>
      (repo.last!['participants'] as List).last['version'] as int;

  testWidgets('L2 a changed group keeps the plan and sends its new version', (
    tester,
  ) async {
    final repo = await planGroup(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, '60').first,
      '45',
    );
    repo
      ..conflictOnce = Failure.conflict
      ..beforeConflict = () => repo.groupVersion = 5;
    await tapOn(tester, find.text('Kaydet'));
    expect(repo.last!['groupVersion'], 4);
    expect(repo.keys, isEmpty);
    expect(find.textContaining('Bilgiler yenilendi'), findsOneWidget);
    await tapOn(tester, find.text('Kaydet'));
    expect(repo.last!['groupVersion'], 5);
    expect(repo.last!['minutes'], 45);
    expect(repo.keys, hasLength(1));
  });

  testWidgets('L2 a failed refresh after a conflict can be repeated', (
    tester,
  ) async {
    final repo = await planGroup(tester);
    repo
      ..conflictOnce = Failure.conflict
      ..beforeConflict = () {
        repo
          ..groupVersion = 5
          ..failWeek = true;
      };
    await tapOn(tester, find.text('Kaydet'));
    repo.failWeek = false;
    await tapOn(tester, find.text('Yenile'));
    expect(find.text('Fen grubu'), findsOneWidget);
    await tapOn(tester, find.text('Kaydet'));
    expect(repo.last!['groupVersion'], 5);
  });

  testWidgets('L3 a changed member keeps the roll call and sends new version', (
    tester,
  ) async {
    final repo = await rollCall(tester);
    repo
      ..conflictOnce = Failure.conflict
      ..beforeConflict = () => repo.memberVersion = 3;
    await tapOn(tester, find.text('Dersi tamamla'));
    expect(sentVersion(repo), 2);
    expect(find.text('Korunan taslak'), findsOneWidget);
    await tapOn(tester, find.text('Dersi tamamla'));
    expect(sentVersion(repo), 3);
    expect(repo.last!['topic'], 'Korunan taslak');
    expect((repo.last!['participants'] as List).last['attended'], false);
    expect(find.text('Ders özeti'), findsOneWidget);
  });

  testWidgets('N1 a roll call finished elsewhere opens the summary', (
    tester,
  ) async {
    final repo = await rollCall(tester);
    repo
      ..conflictOnce = Failure.conflict
      ..beforeConflict = () => repo.status = LessonStatus.completed;
    await tapOn(tester, find.text('Dersi tamamla'));
    expect(find.text('Ders özeti'), findsOneWidget);
    expect(find.text('Dersi tamamla'), findsNothing);
  });

  testWidgets('M2 the roll call survives a price change in lesson detail', (
    tester,
  ) async {
    final repo = await rollCall(tester);
    repo.writeFailure = const PackageEmptyFailure(['second']);
    await tapOn(tester, find.text('Dersi tamamla'));
    repo.writeFailure = null;
    await tapOn(tester, find.byIcon(Icons.arrow_back_ios_new));
    repo.memberVersion = 3;
    await tapOn(tester, find.widgetWithText(ExpansionTile, 'Ücretsiz'));
    await tapOn(tester, find.text('Kaydet'));
    expect(repo.last!['action'], 'price');
    await tapOn(tester, find.text('Yoklama'));
    expect(find.text('Korunan taslak'), findsOneWidget);
    await tapOn(tester, find.text('Dersi tamamla'));
    expect(sentVersion(repo), 3);
    expect((repo.last!['participants'] as List).last['attended'], false);
  });

  testWidgets('M2 undoing the start discards the roll call draft', (
    tester,
  ) async {
    await rollCall(tester);
    await tapOn(tester, find.byIcon(Icons.arrow_back_ios_new));
    await tapOn(tester, find.byIcon(Icons.undo_rounded));
    await tapOn(tester, find.byType(FilledButton));
    await tapOn(tester, find.text('Dersi başlat'));
    await tapOn(tester, find.text('Yoklama'));
    expect(find.text('Korunan taslak'), findsNothing);
  });

  testWidgets('L3 a removed member is dropped from the homework recipients', (
    tester,
  ) async {
    final repo = await rollCall(tester);
    await tapOn(tester, find.text('Ödev ata'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başlık'),
      'Tekrar',
    );
    await tester.pumpAndSettle();
    repo
      ..conflictOnce = Failure.conflict
      ..beforeConflict = () => repo.memberLeft = true;
    await tapOn(tester, find.text('Dersi tamamla'));
    expect((repo.last!['homework'] as Map)['lessonIds'], ['lesson', 'second']);
    await tapOn(tester, find.text('Dersi tamamla'));
    expect((repo.last!['homework'] as Map)['lessonIds'], ['lesson']);
    expect(repo.last!['participants'], hasLength(1));
  });
}
