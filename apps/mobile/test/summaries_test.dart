import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/design_system/account_widgets.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/lessons/data/lesson_api.dart';
import 'package:student_tracker/features/lessons/domain/lessons.dart';
import 'package:student_tracker/features/subscription/domain/subscription.dart';
import 'package:student_tracker/features/summaries/data/summary_api.dart';
import 'package:student_tracker/features/summaries/domain/summary.dart';
import 'package:student_tracker/l10n/app_localizations.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

final _now = DateTime(2026, 12, 24, 12);

class _Lessons implements LessonRepository {
  _Lessons([this.summary]);
  final SharedSummary? summary;
  LessonStatus status = LessonStatus.completed;
  Lesson get row => Lesson(
    id: 'lesson',
    name: 'Ada Işık',
    subject: 'Matematik',
    start: _now.subtract(const Duration(hours: 2)),
    end: _now.subtract(const Duration(hours: 1)),
    status: status,
    online: true,
    location: '',
    topic: 'Türev',
    summary: summary,
  );
  @override
  Future<CalendarWeek> week(DateTime day) async => CalendarWeek([row]);
  @override
  Future<Lesson> lesson(String id) async => row;
  @override
  Future<String> save(
    Operation operation,
    String? id,
    Fields fields,
    String key,
  ) async => id!;
  @override
  Future<String> attachment(String id, String noteId) async => '';
}

class _Subscriptions implements SubscriptionRepository {
  @override
  Future<Subscription?> read() async => null;
}

/// Behaves like the server: a shared text cannot change, versions must match.
class _Summaries implements SummaryRepository {
  _Summaries({this.plus = true, this.evaluation = 'İç türevde pratik gerek.'});
  bool plus;
  String evaluation, practice = '20 soru ve 15 dakika tekrar';
  int version = 0, reads = 0;
  Audience? audience;
  Failure? readFailure, writeFailure;
  bool loseAnswer = false;
  final keys = <String>[];

  @override
  Future<LessonSummary> read(String lessonId) async {
    reads++;
    if (readFailure case final failure?) throw failure;
    return LessonSummary(
      name: 'Ada Işık',
      subject: 'Matematik',
      start: _now,
      plus: plus,
      version: version,
      evaluation: evaluation,
      practice: practice,
      audience: audience,
    );
  }

  void _write(String key, int from, bool needsPlus, void Function() change) {
    final repeated = keys.contains(key);
    keys.add(key);
    if (writeFailure case final failure?) throw failure;
    if (repeated) return;
    if (from != version || needsPlus && !plus) throw Failure.conflict;
    change();
    version++;
    if (loseAnswer) {
      loseAnswer = false;
      throw Failure.offline;
    }
  }

  @override
  Future<void> draft(String lessonId, LessonSummary value, String key) async =>
      _write(key, value.version, true, () {
        evaluation = value.evaluation;
        practice = value.practice;
      });

  @override
  Future<void> share(
    String lessonId,
    LessonSummary value,
    Audience to,
    String key,
  ) async => _write(key, value.version, true, () {
    evaluation = value.evaluation;
    practice = value.practice;
    audience = to;
  });

  @override
  Future<void> revoke(String lessonId, int from, String key) async =>
      _write(key, from, false, () => audience = null);
}

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'test';
  @override
  Future<void> save(String? value) async {}
}

Future<void> _start(
  WidgetTester tester,
  SummaryRepository repository, {
  _Lessons? lessons,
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
      day: _now,
      now: () => _now,
      sessions: FakeSessions(
        Account(
          'user@example.test',
          [
            Membership('m', 'Alan', [role]),
          ],
          (membershipId: 'm', role: role),
          links: [(fullName: 'Ada Işık', subject: 'Matematik')],
        ),
      ),
      invitations: FakeInvitations(),
      students: FakeStudents(),
      lessons: lessons ?? _Lessons(),
      subscription: _Subscriptions(),
      summaries: repository,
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

void main() {
  final s = lookupAppLocalizations(const Locale('tr'));
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting('tr');
  });

  Future<void> openLesson(WidgetTester tester) async {
    await press(tester, find.byIcon(Icons.calendar_today_outlined));
    await press(tester, find.textContaining('Ada Işık'));
  }

  Future<void> open(WidgetTester tester) async {
    await openLesson(tester);
    await press(tester, find.text(s.sumTitle));
  }

  Future<void> choose(WidgetTester tester, String reader) async {
    await press(tester, find.text(s.sumAudience));
    await press(tester, find.widgetWithText(SimpleDialogOption, reader));
  }

  Future<void> rewrite(WidgetTester tester, String title, String text) async {
    await press(tester, find.text(title));
    await tester.enterText(find.byType(TextField), text);
    await press(tester, find.text(s.ddSave));
  }

  VoidCallback? action(WidgetTester tester) =>
      tester.widget<AccountAction>(find.byType(AccountAction)).action;

  for (final brightness in Brightness.values) {
    testWidgets('D77 fits a small screen with large text, ${brightness.name}', (
      tester,
    ) async {
      await _start(
        tester,
        _Summaries(evaluation: 'Uzun değerlendirme ' * 40),
        size: const Size(320, 640),
        scale: 2,
        brightness: brightness,
      );
      await open(tester);
      await press(tester, find.text(s.sumAudience));
      expect(tester.takeException(), isNull);
      await press(tester, find.widgetWithText(SimpleDialogOption, s.ddBoth));
      await press(tester, find.text(s.sumPractice));
      expect(tester.takeException(), isNull);
      await press(tester, find.text(s.cancelAction));
      await press(tester, find.text(s.sumShare));
      expect(tester.takeException(), isNull);
      expect(find.text(s.sumShared), findsOneWidget);
    });
  }

  testWidgets('nothing is shared before a reader is chosen and approved', (
    tester,
  ) async {
    final repository = _Summaries();
    await _start(tester, repository);
    await open(tester);
    expect(find.text(s.sumDraft), findsOneWidget);
    expect(find.text(repository.evaluation), findsOneWidget);
    expect(find.text(s.sumChoose), findsOneWidget);
    expect(action(tester), isNull);
    // The whole screen is visible at the size of the design.
    expect(
      tester.getBottomLeft(find.byType(AccountAction)).dy,
      lessThanOrEqualTo(844 - 24),
    );

    await choose(tester, s.guardian);
    expect(repository.keys, isEmpty, reason: 'Choosing must not share');
    await press(tester, find.text(s.sumShare));
    expect(repository.audience, Audience.guardian);
    expect(find.text(s.sumShared), findsOneWidget);
    expect(find.text(s.sumShare), findsNothing);

    // A shared text is read only until it is taken back.
    await press(tester, find.text(s.sumEvaluation));
    expect(find.byType(TextField), findsNothing);
    await press(tester, find.text(s.ddRevokeNote));
    expect(repository.audience, isNull);
    expect(find.text(s.sumDraft), findsOneWidget);
  });

  testWidgets('an edited text is stored as a draft and shared as shown', (
    tester,
  ) async {
    final repository = _Summaries();
    await _start(tester, repository);
    await open(tester);
    await rewrite(tester, s.sumEvaluation, '  Yeni metin ');
    expect((repository.evaluation, repository.version), ('Yeni metin', 1));
    expect(repository.audience, isNull);
    await rewrite(tester, s.sumEvaluation, 'Yeni metin');
    expect(repository.version, 1, reason: 'Unchanged text is not sent');

    await rewrite(tester, s.sumEvaluation, '');
    await rewrite(tester, s.sumPractice, '');
    await choose(tester, s.ddBoth);
    expect(action(tester), isNull, reason: 'An empty summary has no use');
    await rewrite(tester, s.sumPractice, '10 soru');
    await press(tester, find.text(s.sumShare));
    expect(
      (repository.evaluation, repository.practice, repository.audience),
      ('', '10 soru', Audience.both),
    );
    expect(find.text(s.sumEvaluation), findsNothing);
  });

  testWidgets('a failed draft keeps the text and repeats the same write', (
    tester,
  ) async {
    final repository = _Summaries()..loseAnswer = true;
    await _start(tester, repository);
    await open(tester);
    await rewrite(tester, s.sumEvaluation, 'Yeni metin');
    expect(find.text(s.offline), findsOneWidget);
    expect(find.text('Yeni metin'), findsOneWidget);
    await press(tester, find.text(s.retry));
    expect(repository.keys.toSet(), hasLength(1));
    expect((repository.keys.length, repository.version), (2, 1));
    expect(find.text(s.offline), findsNothing);
  });

  testWidgets('a repeated approval uses the reader chosen last', (
    tester,
  ) async {
    final repository = _Summaries()..writeFailure = Failure.offline;
    await _start(tester, repository);
    await open(tester);
    await choose(tester, s.ddBoth);
    await press(tester, find.text(s.sumShare));
    expect(find.text(s.offline), findsOneWidget);
    await choose(tester, s.student);
    repository.writeFailure = null;
    await press(tester, find.text(s.retry));
    expect(repository.audience, Audience.student);
  });

  testWidgets('a change elsewhere asks for a fresh look', (tester) async {
    final repository = _Summaries();
    await _start(tester, repository);
    await open(tester);
    repository
      ..version = 3
      ..evaluation = 'Başka cihazdan';
    await choose(tester, s.student);
    await press(tester, find.text(s.sumShare));
    expect(find.text(s.sumConflict), findsOneWidget);
    expect(repository.audience, isNull);
    await press(tester, find.text(s.classReload));
    expect(find.text('Başka cihazdan'), findsOneWidget);
    await press(tester, find.text(s.sumShare));
    expect(repository.audience, Audience.student);
  });

  testWidgets('without Plus a teacher can only take a text back', (
    tester,
  ) async {
    final repository = _Summaries(plus: false)..audience = Audience.both;
    await _start(tester, repository);
    await open(tester);
    expect(find.text(s.sumPlus), findsNothing);
    await press(tester, find.text(s.ddRevokeNote));
    expect(repository.audience, isNull);
    expect(find.text(s.sumPlus), findsOneWidget);
    expect(find.text(s.sumEvaluation), findsNothing);
    expect(find.byType(AccountAction), findsNothing);
    await press(tester, find.text(s.sumPlus));
    expect(find.text(s.plusMembership), findsOneWidget);

    // Back leads to the same lesson and reads the membership again.
    repository.plus = true;
    await press(tester, find.byTooltip(s.goBack));
    expect(find.text(s.sumEvaluation), findsOneWidget);
    await press(tester, find.byTooltip(s.goBack));
    expect(find.text(s.ddSummary), findsOneWidget);
  });

  testWidgets('back returns to the lesson and a failed read can be retried', (
    tester,
  ) async {
    final repository = _Summaries()..readFailure = Failure.unavailable;
    await _start(tester, repository);
    await open(tester);
    expect(find.text(s.sumDraft), findsNothing);
    repository.readFailure = null;
    await press(tester, find.text(s.retry));
    expect(find.text(s.sumDraft), findsOneWidget);
    await press(tester, find.byTooltip(s.goBack));
    expect(find.text(s.ddSummary), findsOneWidget);
  });

  testWidgets('an expired session leaves the screen', (tester) async {
    await _start(tester, _Summaries()..readFailure = Failure.expired);
    await open(tester);
    expect(find.text(s.sumTitle), findsNothing);
    expect(find.text(s.signIn), findsWidgets);
  });

  testWidgets('an unsent text survives a visit to another app', (tester) async {
    final repository = _Summaries()..writeFailure = Failure.offline;
    await _start(tester, repository);
    await open(tester);
    await rewrite(tester, s.sumEvaluation, 'Yeni metin');
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('Yeni metin'), findsOneWidget);
    expect(repository.reads, 1);
  });

  testWidgets('a lesson that is not completed offers no summary', (
    tester,
  ) async {
    final lessons = _Lessons()..status = LessonStatus.cancelled;
    await _start(tester, _Summaries(), lessons: lessons);
    await openLesson(tester);
    expect(find.text(s.ddDetail), findsOneWidget);
    expect(find.text(s.sumTitle), findsNothing);
  });

  for (final role in [Role.student, Role.guardian]) {
    testWidgets('a ${role.name} reads only an approved summary', (
      tester,
    ) async {
      for (final shared in [
        null,
        (evaluation: 'İç türevde pratik gerek.', practice: ''),
      ]) {
        final repository = _Summaries();
        await tester.pumpWidget(const SizedBox());
        await _start(tester, repository, lessons: _Lessons(shared), role: role);
        await press(tester, find.text(s.calendar));
        await press(tester, find.textContaining('Ada Işık'));
        final shows = shared == null ? findsNothing : findsOneWidget;
        expect(find.text(s.sumFromTeacher), shows);
        expect(find.text('İç türevde pratik gerek.'), shows);
        expect(find.text(s.sumPractice), findsNothing);
        expect(find.text(s.sumTitle), findsNothing);
        expect(repository.reads, 0);
      }
    });
  }

  test('the API sends the approved text and reads the answer', () async {
    final bodies = <Object?>[];
    final session = SessionApi(
      Uri.parse('https://example.test/api/v1'),
      MockClient((request) async {
        expect(request.url.path, '/api/v1/lessons/l1/summary');
        if (request.method == 'POST') {
          bodies.add(jsonDecode(request.body));
          return http.Response('{"id":"l1"}', 201);
        }
        return http.Response(
          jsonEncode({
            'fullName': 'Ada',
            'subject': 'Fen',
            'startsAt': '2026-12-24T09:00:00.000Z',
            'plus': true,
            'version': 2,
            'evaluation': 'E',
            'practice': 'P',
            'visibility': 'private',
          }),
          200,
        );
      }),
      _Store(),
    );
    final api = SummaryApi(session);
    final value = await api.read('l1');
    expect((value.audience, value.version, value.plus), (null, 2, true));
    await api.draft('l1', value, 'k1');
    await api.share('l1', value, Audience.guardian, 'k2');
    await api.revoke('l1', 3, 'k3');
    final text = {'evaluation': 'E', 'practice': 'P'};
    expect(bodies, [
      {'key': 'k1', 'action': 'draft', 'version': 2, ...text},
      {
        'key': 'k2',
        'action': 'share',
        'version': 2,
        ...text,
        'visibility': 'guardian',
      },
      {'key': 'k3', 'action': 'revoke', 'version': 3},
    ]);
  });

  test('a lesson carries the summary only when the server sends one', () async {
    Object? summary;
    final api = LessonApi(
      SessionApi(
        Uri.parse('https://example.test/api/v1'),
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'id': 'l1',
              'fullName': 'Ada',
              'subject': 'Fen',
              'startsAt': '2026-12-24T09:00:00.000Z',
              'endsAt': '2026-12-24T10:00:00.000Z',
              'status': 'completed',
              'online': true,
              'location': '',
              'pending': false,
              'summary': ?summary,
            }),
            200,
          ),
        ),
        _Store(),
      ),
    );
    expect((await api.lesson('l1')).summary, isNull);
    summary = {'evaluation': 'E', 'practice': ''};
    expect((await api.lesson('l1')).summary, (evaluation: 'E', practice: ''));
  });
}
