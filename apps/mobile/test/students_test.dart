import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/app/session_cubit.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/students/data/student_api.dart';
import 'package:student_tracker/features/students/domain/student_repository.dart';
import 'package:student_tracker/features/students/presentation/students_cubit.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

class _Delayed extends FakeStudents {
  final pending = Completer<StudentPage>();
  final firstSave = Completer<Student>();
  final keys = <String>[];
  @override
  Future<StudentPage> list(String query, int page) =>
      page == 1 ? pending.future : super.list(query, page);
  @override
  Future<Student> create(StudentDraft draft, String requestId) {
    keys.add(requestId);
    return keys.length == 1 ? firstSave.future : super.create(draft, requestId);
  }
}

class _Interrupted extends FakeStudents {
  _Interrupted(this.failure);
  final Failure failure;
  int attempts = 0;

  @override
  Future<StudentPage> list(String query, int page) async {
    if (attempts++ == 0) throw failure;
    return super.list(query, page);
  }
}

class _DelayedResume extends FakeSessions {
  _DelayedResume() : super(FakeSessions.teacher);
  final pending = Completer<Account?>();
  bool delay = false;
  @override
  Future<Account?> restore() => delay ? pending.future : super.restore();
}

class _FailedSave extends FakeStudents {
  _FailedSave(this.failure);
  final Failure failure;
  @override
  Future<Student> create(StudentDraft draft, String requestId) async =>
      throw failure;
}

class _SlowSearch extends FakeStudents {
  final old = Completer<StudentPage>();
  @override
  Future<StudentPage> list(String query, int page) =>
      query == 'Eski' ? old.future : super.list(query, page);
}

class _Store implements SessionStore {
  String? value = 'synthetic';
  int readErrors = 0;
  @override
  Future<String?> read() async {
    if (readErrors > 0) {
      readErrors--;
      throw StateError('temporary read failure');
    }
    return value;
  }

  @override
  Future<void> save(String? token) async {
    value = token;
  }
}

Future<void> openDirectory(
  WidgetTester tester,
  StudentRepository students, {
  FakeSessions? sessions,
  Brightness mode = Brightness.light,
  FakeInvitations? invitations,
  bool small = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = small
      ? const Size(320, 568)
      : const Size(390, 844);
  tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
  tester.platformDispatcher.platformBrightnessTestValue = mode;
  tester.platformDispatcher.textScaleFactorTestValue = small ? 2 : 1;
  addTearDown(() {
    tester.view.resetPadding();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
  });
  await tester.pumpWidget(
    DersDefteriApp(
      invitations: invitations ?? FakeInvitations(),
      repository: FakeDashboardRepository(),
      sessions: sessions ?? FakeSessions(FakeSessions.teacher),
      students: students,
      day: DateTime(2026, 12, 21),
    ),
  );
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.people_outline_rounded).last);
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, String text) async {
  final target = find.text(text, skipOffstage: false).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadAppFonts);
  const draft = (
    fullName: 'Örnek Öğrenci',
    subject: 'Matematik',
    grade: null,
    goal: null,
  );

  test(
    'request keys survive retries but not another creation; block double taps',
    () async {
      final repo = _Delayed();
      final flow = StudentsCubit(repo)..add();
      addTearDown(flow.close);
      final save = flow.save(draft);
      await flow.save(draft);
      flow.backToList();
      expect(flow.saving, isTrue);
      expect(repo.keys, hasLength(1));
      repo.firstSave.completeError(Failure.offline);
      await save;
      expect(flow.state.error, Failure.offline);
      await flow.save(draft);
      expect(flow.state.view, StudentView.profile);
      expect(repo.keys.last, repo.keys.first);
      flow.add();
      await flow.save(draft);
      expect(repo.keys.last, isNot(repo.keys.first));
    },
  );

  test(
    'late response cannot replace newer pages or emit after disposal',
    () async {
      final repo = _Delayed();
      final flow = StudentsCubit(repo);
      final old = flow.load();
      await flow.load(page: 2);
      repo.pending.complete(const StudentPage([], 0, 1, 20));
      await old;
      expect(flow.state.page!.page, 2);
      final pending = flow.show('missing');
      await flow.close();
      await pending;
    },
  );

  test('student and guardian sessions cannot open the directory', () async {
    for (final role in [Role.student, Role.guardian]) {
      final session = SessionCubit(
        FakeSessions(
          Account(
            'demo@example.test',
            [
              Membership('x', 'Alan', [role]),
            ],
            (membershipId: 'x', role: role),
          ),
        ),
      );
      await session.start();
      session.open(StepId.students);
      expect(session.state.step, StepId.account);
      await session.close();
    }
  });

  test(
    'API encodes search and sends only allowed fields with current session',
    () async {
      final calls = <http.Request>[];
      final client = MockClient((request) async {
        calls.add(request);
        final record = {
          'id': 'x',
          'fullName': draft.fullName,
          'subject': draft.subject,
        };
        final body = request.url.hasQuery
            ? {
                'items': [record],
                'page': 2,
                'total': 21,
                'pageSize': 20,
              }
            : record;
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      });
      final api = StudentApi(
        SessionApi(Uri.parse('https://example.test/api/v1'), client, _Store()),
      );
      expect(
        (await api.list('İ & Ş', 2)).items.single.fullName,
        draft.fullName,
      );
      await api.create(draft, 'a' * 32);
      await api.get('x');
      expect(calls.first.url.queryParameters, {'q': 'İ & Ş', 'page': '2'});
      expect(calls.last.url.path, '/api/v1/students/x');
      expect(jsonDecode(calls[1].body), {
        'fullName': draft.fullName,
        'subject': draft.subject,
        'requestId': 'a' * 32,
      });
      for (final req in calls) {
        expect(req.headers['Authorization'], 'Bearer synthetic');
        expect(req.followRedirects, isFalse);
      }
    },
  );

  test(
    'revoked token clears storage but a stale 401 preserves a new session',
    () async {
      for (final replaced in [false, true]) {
        final store = _Store();
        final client = MockClient((request) async {
          if (replaced) store.value = 'new';
          return http.Response('{}', 401);
        });
        final api = StudentApi(
          SessionApi(Uri.parse('https://example.test'), client, store),
        );
        await expectLater(api.list('', 1), throwsA(Failure.expired));
        expect(store.value, replaced ? 'new' : null);
      }
    },
  );

  test(
    '401 retries a failed read before clearing only the rejected token',
    () async {
      for (final replaced in [false, true]) {
        final store = _Store();
        final client = MockClient((request) async {
          if (replaced) store.value = 'new';
          store.readErrors = 1;
          return http.Response('{}', 401);
        });
        final api = StudentApi(
          SessionApi(Uri.parse('https://example.test'), client, store),
        );
        await expectLater(api.list('', 1), throwsA(Failure.expired));
        expect(store.value, replaced ? 'new' : null);
      }
    },
  );

  test('401 never deletes a token when both verification reads fail', () async {
    final store = _Store();
    final client = MockClient((request) async {
      store.value = 'new';
      store.readErrors = 2;
      return http.Response('{}', 401);
    });
    final api = StudentApi(
      SessionApi(Uri.parse('https://example.test'), client, store),
    );
    await expectLater(api.list('', 1), throwsA(Failure.expired));
    expect(store.value, 'new');
  });

  test('a late resume cannot restore student access after rejection', () async {
    for (final failure in [Failure.expired, Failure.forbidden]) {
      for (final offline in [false, true]) {
        final repo = _DelayedResume();
        final session = SessionCubit(repo);
        await session.start();
        session.open(StepId.students);
        repo.delay = true;
        final resume = session.resume();
        await session.accessLost(failure);
        if (offline) {
          repo.pending.completeError(Failure.offline);
        } else {
          repo.pending.complete(FakeSessions.teacher);
        }
        await resume;
        expect(
          session.state.step,
          failure == Failure.expired ? StepId.welcome : StepId.checking,
        );
        expect(session.state.error, failure);
        expect(session.state.account, isNull);
        await session.close();
      }
    }
  });

  testWidgets('403 during resume shows only the persistent access warning', (
    tester,
  ) async {
    final sessions = _DelayedResume();
    await openDirectory(
      tester,
      _FailedSave(Failure.forbidden),
      sessions: sessions,
    );
    await press(tester, 'Yeni öğrenci');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'Örnek Öğrenci');
    await tester.enterText(fields.at(1), 'Fizik');
    final session = tester.element(fields.first).read<SessionCubit>();
    sessions.delay = true;
    final pending = session.resume();
    await tester.pump();
    await press(tester, 'Öğrenciyi kaydet');

    final warning = find.text('Bu alana erişilemiyor. Üyeliklerini yenile.');
    expect(session.state.step, StepId.checking);
    expect(fields, findsNothing);
    expect(warning, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    sessions.pending.complete(FakeSessions.teacher);
    await pending;
    await tester.pumpAndSettle();
    expect(warning, findsOneWidget);
    expect(session.state.account, isNull);
  });

  for (final failure in [Failure.expired, Failure.forbidden, Failure.offline]) {
    testWidgets('student form handles $failure without leaking a draft', (
      tester,
    ) async {
      final sessions = FakeSessions(FakeSessions.teacher);
      await openDirectory(tester, _FailedSave(failure), sessions: sessions);
      await press(tester, 'Yeni öğrenci');
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'Örnek Öğrenci');
      await tester.enterText(fields.at(1), 'Fizik');
      if (failure == Failure.expired) sessions.value = null;
      if (failure == Failure.forbidden) {
        sessions.value = const Account('teacher@example.test', [], null);
      }
      await press(tester, 'Öğrenciyi kaydet');
      if (failure == Failure.offline) {
        expect(find.text('Örnek Öğrenci'), findsOneWidget);
        expect(find.text('Fizik'), findsOneWidget);
        expect(fields, findsNWidgets(4));
        return;
      }
      expect(fields, findsNothing);
      expect(find.text('Örnek Öğrenci'), findsNothing);
      if (failure == Failure.expired) {
        expect(find.text('Hoş geldin!'), findsOneWidget);
        expect(
          find.text('Oturum sona erdi. Tekrar giriş yap.'),
          findsOneWidget,
        );
      } else {
        expect(find.text('Öğretmen alanı aç'), findsOneWidget);
        expect(
          find.text('Bu alana erişilemiyor. Üyeliklerini yenile.'),
          findsOneWidget,
        );
      }
    });
  }

  testWidgets('late search cannot replace newer search results', (
    tester,
  ) async {
    final repo = _SlowSearch()
      ..records.addAll([
        const Student('1', 'Eski Kayıt', 'Matematik'),
        const Student('2', 'Yeni Kayıt', 'Fizik'),
      ]);
    await openDirectory(tester, repo);
    for (final q in ['Eski', 'Yeni']) {
      await tester.enterText(find.byType(TextField), q);
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.pumpAndSettle();
    expect(find.text('Yeni Kayıt'), findsOneWidget);
    repo.old.complete(StudentPage([repo.records.first], 1, 1, 20));
    await tester.pumpAndSettle();
    expect(find.text('Eski Kayıt'), findsNothing);
    expect(find.text('Yeni Kayıt'), findsOneWidget);
  });

  testWidgets('directory can retry after a network error', (tester) async {
    final repo = _Interrupted(Failure.offline);
    await openDirectory(tester, repo);
    await press(tester, 'Yeniden dene');
    expect(repo.attempts, 2);
    expect(find.textContaining('Henüz öğrencin yok'), findsOneWidget);
  });

  testWidgets('forbidden directory rechecks the teacher session', (
    tester,
  ) async {
    final repo = _Interrupted(Failure.forbidden);
    await openDirectory(tester, repo);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hesabım'), findsOneWidget);
    expect(find.text('Yeni öğrenci'), findsNothing);
    expect(repo.attempts, 1);
  });

  testWidgets('returning from a profile retains the list page', (tester) async {
    final repo = FakeStudents();
    for (var i = 1; i <= 21; i++) {
      repo.records.add(Student('$i', 'Öğrenci $i', 'Fizik'));
    }
    await openDirectory(tester, repo);
    await press(tester, 'Sonraki sayfa');
    await press(tester, 'Öğrenci 21');
    expect(find.text('Öğrenci profili'), findsOneWidget);
    await press(tester, 'Öğrencilerime dön');
    expect(find.text('Öğrenci 21'), findsOneWidget);
    await press(tester, 'Önceki sayfa');
    expect(find.text('Öğrenci 1'), findsOneWidget);
    expect(find.text('Öğrenci 21'), findsNothing);
  });

  for (final mode in Brightness.values) {
    for (final small in [false, true]) {
      testWidgets('directory, form, reopen and search $mode small=$small', (
        tester,
      ) async {
        final repo = FakeStudents();
        await openDirectory(tester, repo, mode: mode, small: small);
        expect(find.textContaining('Henüz öğrencin yok'), findsOneWidget);
        await press(tester, 'Yeni öğrenci');
        await press(tester, 'Öğrenciyi kaydet');
        expect(find.text('Bu alanı doldur.'), findsNWidgets(2));
        expect(repo.records, isEmpty);
        final fields = find.byType(TextFormField);
        final values = [
          '  Örnek Öğrenci  ',
          'Matematik',
          '11',
          'Problem çözme',
        ];
        for (var i = 0; i < values.length; i++) {
          await tester.ensureVisible(fields.at(i));
          await tester.enterText(fields.at(i), values[i]);
        }
        tester.view.viewInsets = const FakeViewPadding(bottom: 190);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        await press(tester, 'Öğrenciyi kaydet');
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(repo.records.single.fullName, 'Örnek Öğrenci');
        expect(find.text('Problem çözme'), findsOneWidget);
        await press(tester, 'Öğrencilerime dön');
        await press(tester, 'Örnek Öğrenci');
        expect(find.text('Sınıf · 11'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Yok');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.textContaining('eşleşen öğrenci yok'), findsOneWidget);
        await tester.ensureVisible(find.byTooltip('Aramayı temizle'));
        await tester.tap(find.byTooltip('Aramayı temizle'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.text('Örnek Öğrenci'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.home_outlined));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Hesabım'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
