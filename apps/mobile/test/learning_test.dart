import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/classroom/domain/classroom.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/learning/data/learning_api.dart';
import 'package:student_tracker/features/learning/domain/learning.dart';
import 'package:student_tracker/features/learning/presentation/learning_bloc.dart';
import 'package:student_tracker/features/lessons/domain/lessons.dart';
import 'package:student_tracker/features/students/domain/student_repository.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

// A Wednesday.
final now = DateTime(2026, 12, 23, 12);
const ada = Student('a', 'Ada Test', 'Fen'),
    ece = Student('b', 'Ece Test', 'Fen');

WorkEntry entry(
  WorkStatus status,
  int version, {
  DateTime? date,
  int? correct,
  int? wrong,
  String feedback = '',
  String text = '',
}) => (
  version: version,
  status: status,
  date: date ?? now,
  feedback: feedback,
  correct: correct,
  wrong: wrong,
  blank: null,
  fromStudent: text.isNotEmpty,
  text: text,
  hasImage: false,
);

LearnerLesson lesson(
  String id,
  DateTime start, {
  LessonStatus status = LessonStatus.completed,
  bool? attended = true,
  String topic = '',
  String note = '',
}) => (
  id: id,
  subject: 'Fen $id',
  start: start,
  end: start.add(const Duration(hours: 1)),
  online: false,
  location: 'Sınıf',
  status: status,
  pending: false,
  attended: status == LessonStatus.completed ? attended : null,
  topic: topic,
  notes: [if (note.isNotEmpty) (id: 'n$id', text: note)],
);

Homework homework(
  String id,
  String title, {
  WorkStatus status = WorkStatus.assigned,
  int version = 0,
  String type = 'questions',
  DateTime? due,
  List<WorkEntry> history = const [],
}) => Homework(
  id: id,
  version: version,
  status: status,
  late: false,
  title: title,
  text: 'Sayfa 5',
  type: type,
  due: due ?? DateTime(2026, 12, 24, 18),
  history: history,
  resource: (
    title: 'Föy',
    text: 'Oku',
    url: 'https://example.test/uzun-bir-kaynak-adresi',
    hasImage: true,
  ),
);

class _Learning implements LearningRepository {
  _Learning({this.children = const [ada]});
  List<Student> children;
  final boards = <String, LearnerBoard>{
    'a': LearnerBoard(
      ada,
      lessons: [
        lesson(
          'eski',
          DateTime(2026, 12, 21, 9),
          topic: 'Kuvvet ve hareket',
          note: 'Ada için paylaşılan not',
        ),
        lesson('yeni', DateTime(2026, 12, 25, 9), status: LessonStatus.planned),
      ],
      homework: [
        homework('h1', 'Ada alıştırması'),
        homework(
          'h2',
          'Ada denemesi',
          type: 'exam',
          status: WorkStatus.completed,
          version: 2,
          history: [
            entry(
              WorkStatus.completed,
              2,
              correct: 8,
              wrong: 2,
              feedback: 'Güzel çalışma',
            ),
          ],
        ),
      ],
      requests: [
        (
          id: 'r1',
          start: DateTime(2026, 12, 26, 10),
          minutes: 60,
          proposed: true,
        ),
      ],
      plan: [
        (
          id: 'p1',
          title: 'Formülleri tekrar et',
          day: DateTime(2026, 12, 23),
          done: false,
          homeworkId: 'h1',
        ),
        (
          id: 'p2',
          title: 'Kalan tekrar',
          day: DateTime(2026, 12, 20),
          done: false,
          homeworkId: null,
        ),
      ],
    ),
    'b': LearnerBoard(
      ece,
      lessons: [lesson('ece', DateTime(2026, 12, 22, 9), attended: false)],
      homework: [homework('h3', 'Ece alıştırması')],
    ),
  };
  final writes = <(LearningAction, String?, Map<String, Object>, String)>[];
  final waiting = <String, Completer<void>>{};
  Failure? saveError, boardError;
  int reads = 0;

  @override
  Future<List<Student>> learners() async => children;
  @override
  Future<LearnerBoard> board(String studentId) async {
    reads++;
    await waiting[studentId]?.future;
    if (boardError != null) throw boardError!;
    if (!children.any((s) => s.id == studentId)) throw Failure.notFound;
    return boards[studentId]!;
  }

  @override
  Future<void> save(
    LearningAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  ) async {
    writes.add((action, id, fields, key));
    if (saveError != null) throw saveError!;
    if (action == LearningAction.handIn) {
      final old = boards['a']!;
      boards['a'] = LearnerBoard(
        ada,
        lessons: old.lessons,
        homework: [
          homework(
            id!,
            'Ada alıştırması',
            version: 1,
            status: WorkStatus.submitted,
            history: [
              entry(WorkStatus.submitted, 1, text: fields['text']! as String),
            ],
          ),
        ],
      );
    }
  }

  @override
  Future<String> picture(PictureRef ref) async => '';
}

class _Lessons implements LessonRepository {
  final saved = <Operation>[];
  final opened = <String>[];
  @override
  Future<CalendarWeek> week(DateTime day) async =>
      const CalendarWeek([], students: [ada]);
  @override
  Future<Lesson> lesson(String id) async {
    opened.add(id);
    return Lesson(
      id: id,
      name: 'Ada Test',
      subject: 'Ders $id',
      start: DateTime(2026, 12, 21, 9),
      end: DateTime(2026, 12, 21, 10),
      status: LessonStatus.completed,
      online: false,
      location: '',
      topic: 'Kuvvet ve hareket',
    );
  }

  @override
  Future<String> save(
    Operation operation,
    String? id,
    Fields fields,
    String key,
  ) async {
    saved.add(operation);
    return 'new';
  }

  @override
  Future<String> attachment(String id, String noteId) async => '';
}

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'test';
  @override
  Future<void> save(String? value) async {}
}

Account account(Role role) => Account(
  'user@example.test',
  [
    Membership('m', 'Alan', [role]),
  ],
  (membershipId: 'm', role: role),
);

Future<void> _start(
  WidgetTester tester,
  Role role,
  _Learning learning, {
  _Lessons? lessons,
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
      sessions: FakeSessions(account(role)),
      invitations: FakeInvitations(),
      students: FakeStudents(),
      lessons: lessons ?? _Lessons(),
      learning: learning,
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

Finder nav(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

void main() {
  setUpAll(loadAppFonts);

  test('API reads one child and sends each write to its own path', () async {
    final posts = <String, Map<String, dynamic>>{};
    final gets = <String>[];
    final client = MockClient((req) async {
      if (req.method == 'POST') {
        posts[req.url.path] = jsonDecode(req.body);
        return http.Response('{"id":"x"}', 201);
      }
      gets.add(req.url.path);
      if (req.url.path.contains('homework')) {
        return http.Response('{"image":"abcd"}', 200);
      }
      return http.Response(
        jsonEncode({
          'student': {'id': 'a', 'fullName': 'Ada', 'subject': 'Fen'},
          'lessons': [],
          'homework': [
            {
              'id': 'h',
              'version': 1,
              'status': 'submitted',
              'submittedAt': null,
              'late': false,
              'title': 'T',
              'text': '',
              'type': 'exam',
              'dueAt': '2026-12-24T15:00:00.000Z',
              'resource': null,
              'history': [
                {
                  'version': 1,
                  'status': 'submitted',
                  'feedback': '',
                  'correct': null,
                  'wrong': null,
                  'blank': null,
                  'createdAt': '2026-12-23T15:00:00.000Z',
                  'fromStudent': true,
                  'text': 'Bitti',
                  'hasImage': true,
                },
              ],
            },
          ],
          'plan': [
            {
              'id': 'p',
              'title': 'Tekrar',
              'day': '2026-12-24',
              'done': false,
              'recipientId': null,
            },
          ],
        }),
        200,
      );
    });
    final api = LearningApi(
      SessionApi(Uri.parse('https://example.test'), client, _Store()),
    );
    final board = await api.board('a');
    expect(board.homework.single.history.single.text, 'Bitti');
    expect(board.homework.single.history.single.hasImage, isTrue);
    // A plan date never shifts with the device time zone.
    expect(board.plan.single.day, DateTime(2026, 12, 24));
    expect(board.requests, isEmpty);
    expect(await api.picture((homeworkId: 'h', version: null)), 'abcd');
    await api.picture((homeworkId: 'h', version: 3));
    expect(gets, [
      '/learning/students/a',
      '/learning/homework/h/resource',
      '/learning/homework/h/image/3',
    ]);
    await api.save(LearningAction.handIn, 'h', {'version': 0}, 'k');
    await api.save(LearningAction.addPlan, null, {'title': 'x'}, 'k');
    await api.save(LearningAction.changePlan, 'p', {'action': 'remove'}, 'k');
    expect(posts, {
      '/learning/homework/h': {'version': 0, 'key': 'k'},
      '/learning/plan': {'title': 'x', 'key': 'k'},
      '/learning/plan/p': {'action': 'remove', 'key': 'k'},
    });
  });

  test('reports keep measures apart and use Monday to Monday', () {
    final board = LearnerBoard(
      ada,
      lessons: [
        lesson('1', DateTime(2026, 12, 20, 23, 59), topic: 'Önceki hafta'),
        lesson('2', DateTime(2026, 12, 21), topic: 'Bu hafta'),
        lesson('3', DateTime(2026, 12, 27, 23), attended: false, topic: 'Yok'),
        lesson('4', DateTime(2026, 12, 28)),
        lesson('5', DateTime(2026, 12, 22), status: LessonStatus.cancelled),
      ],
      homework: [
        homework(
          'x',
          'Alıştırma',
          status: WorkStatus.completed,
          history: [
            entry(WorkStatus.completed, 4, correct: 9, wrong: 1),
            entry(WorkStatus.submitted, 3),
            entry(WorkStatus.revise, 2, correct: 4, feedback: 'Tekrar'),
          ],
        ),
        homework(
          'y',
          'Deneme',
          type: 'exam',
          status: WorkStatus.completed,
          history: [entry(WorkStatus.completed, 2, correct: 30)],
        ),
        homework(
          'z',
          'Düzeltme',
          status: WorkStatus.revise,
          history: [entry(WorkStatus.revise, 2, correct: 100)],
        ),
      ],
    );
    final week = LearnerReport.week(board, now);
    expect((week.attended, week.missed), (1, 1));
    expect(week.topics.single.topic, 'Bu hafta');
    expect(week.exercises, (correct: 9, wrong: 1, blank: 0));
    expect(week.exams, (correct: 30, wrong: 0, blank: 0));
    expect(week.feedback.single.text, 'Tekrar');
    expect((week.assigned, week.completed), (3, 2));
    final all = LearnerReport(board);
    expect((all.attended, all.missed), (3, 1));
    expect(LearnerReport.week(board, DateTime(2027, 2)).exercises, isNull);
  });

  test('a slow answer for the previous child is dropped', () async {
    final repo = _Learning(children: [ada, ece]);
    final bloc = LearningBloc(repo);
    await bloc.stream.firstWhere((s) => s.board != null);
    final slow = repo.waiting['b'] = Completer<void>();
    bloc.add(const OpenLearner('b'));
    final switching = await bloc.stream.first;
    expect((switching.busy, switching.board), (true, null));
    bloc.add(const OpenLearner('a'));
    await bloc.stream.firstWhere((s) => s.board?.student.id == 'a');
    slow.complete();
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.board!.student.id, 'a');
    await bloc.close();
  });

  test(
    'a repeated save reuses its key and a failed reload hides data',
    () async {
      final repo = _Learning()..saveError = Failure.offline;
      final bloc = LearningBloc(repo);
      await bloc.stream.firstWhere((s) => s.board != null);
      SaveLearning save(String text) => SaveLearning(LearningAction.handIn, {
        'version': 0,
        'text': text,
      }, id: 'h1');
      bloc.add(save('Bitti'));
      final failed = await bloc.stream.firstWhere((s) => !s.busy);
      expect(failed.board, isNotNull);
      bloc.add(save('Bitti'));
      await bloc.stream.firstWhere((s) => !s.busy);
      expect(repo.writes[0].$4, repo.writes[1].$4);
      repo
        ..saveError = null
        ..boardError = Failure.offline;
      bloc.add(save('Değişti'));
      final reload = await bloc.stream.firstWhere((s) => !s.busy);
      expect(repo.writes[2].$4, isNot(repo.writes[0].$4));
      expect(reload.board, isNull);
      // The write is stored. Retrying must only read.
      expect(reload.retry, isA<OpenLearner>());
      await bloc.close();
    },
  );

  testWidgets('student hands in homework from the home screen', (tester) async {
    final repo = _Learning();
    await _start(tester, Role.student, repo);
    expect(find.text('Bugün'), findsOneWidget);
    expect(find.text('Öğretmenin yeni bir saat önerdi'), findsOneWidget);
    expect(find.text('Formülleri tekrar et'), findsOneWidget);
    await press(tester, find.text('Ada alıştırması'));
    await tester.enterText(find.byType(TextFormField), ' Bitti ');
    await press(tester, find.widgetWithText(FilledButton, 'Ödevi teslim et'));
    final (action, id, fields, _) = repo.writes.single;
    expect((action, id), (LearningAction.handIn, 'h1'));
    expect(fields, {'version': 0, 'text': 'Bitti'});
    expect(find.textContaining('Kontrol bekliyor'), findsWidgets);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('a failed hand-in keeps the draft', (tester) async {
    final repo = _Learning()..saveError = Failure.offline;
    await _start(tester, Role.student, repo);
    await press(tester, find.text('Ada alıştırması'));
    await tester.enterText(find.byType(TextFormField), 'Uzun taslak');
    await press(tester, find.widgetWithText(FilledButton, 'Ödevi teslim et'));
    expect(find.text('Uzun taslak'), findsOneWidget);
    expect(find.text('Yeniden dene'), findsOneWidget);
  });

  Future<void> returnToApp(WidgetTester tester) async {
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
  }

  testWidgets('returning to the app keeps a hand-in draft and its key', (
    tester,
  ) async {
    final repo = _Learning();
    await _start(tester, Role.student, repo);
    await press(tester, find.text('Ada alıştırması'));
    await tester.enterText(find.byType(TextFormField), 'Uzun taslak');
    final reads = repo.reads;
    // The server cannot be reached while the draft is open.
    repo
      ..boardError = Failure.offline
      ..saveError = Failure.offline;
    await returnToApp(tester);
    expect(find.text('Uzun taslak'), findsOneWidget);
    await press(tester, find.widgetWithText(FilledButton, 'Ödevi teslim et'));
    await returnToApp(tester);
    expect(find.text('Uzun taslak'), findsOneWidget);
    expect(repo.reads, reads);
    repo
      ..boardError = null
      ..saveError = null;
    await press(tester, find.text('Yeniden dene'));
    expect(repo.writes, hasLength(2));
    expect(repo.writes[1].$4, repo.writes[0].$4);
    expect(find.textContaining('Kontrol bekliyor'), findsWidgets);
  });

  testWidgets('a plan draft survives a return and reloads on leaving', (
    tester,
  ) async {
    final repo = _Learning();
    await _start(tester, Role.student, repo);
    await returnToApp(tester);
    expect(repo.reads, 2);
    await press(tester, find.byIcon(Icons.edit_calendar_outlined));
    await tester.enterText(find.byType(TextField), 'Soru çöz');
    await returnToApp(tester);
    expect(find.text('Soru çöz'), findsOneWidget);
    expect(repo.reads, 2);
    await press(tester, nav('Ana sayfa'));
    expect(repo.reads, 3);
  });

  testWidgets('an edited plan entry is checked before a second save', (
    tester,
  ) async {
    final repo = _Learning()..saveError = Failure.offline;
    await _start(tester, Role.student, repo);
    await press(tester, find.byIcon(Icons.edit_calendar_outlined));
    await tester.enterText(find.byType(TextField), 'Soru çöz');
    await press(tester, find.text('Plana ekle'));
    repo.saveError = null;
    await tester.enterText(find.byType(TextField), 'On soru çöz');
    await press(tester, find.text('Plana ekle'));
    expect(repo.writes, hasLength(1));
    expect(
      find.textContaining('Önceki kayıt sunucuya ulaşmış olabilir'),
      findsOneWidget,
    );
    expect(find.text('On soru çöz'), findsOneWidget);
    await press(tester, find.text('Plana ekle'));
    expect(repo.writes, hasLength(2));
    expect(repo.writes[1].$3['title'], 'On soru çöz');
    expect(repo.writes[1].$4, isNot(repo.writes[0].$4));
  });

  test('a lost plan entry keeps its key after another failed change', () async {
    final repo = _Learning()..saveError = Failure.offline;
    final bloc = LearningBloc(repo);
    await bloc.stream.firstWhere((s) => s.board != null);
    Future<void> save(SaveLearning event) async {
      bloc.add(event);
      await bloc.stream.firstWhere((s) => !s.busy);
    }

    SaveLearning add() => SaveLearning(LearningAction.addPlan, {
      'studentId': 'a',
      'title': 'Soru çöz',
      'day': '2026-12-23',
    });
    await save(add());
    await save(
      SaveLearning(LearningAction.changePlan, {'action': 'remove'}, id: 'p2'),
    );
    await save(add());
    expect(repo.writes[2].$4, repo.writes[0].$4);
    await bloc.close();
  });

  testWidgets('study plan adds, marks and removes entries', (tester) async {
    final repo = _Learning();
    await _start(tester, Role.student, repo);
    await press(tester, find.byIcon(Icons.edit_calendar_outlined));
    expect(find.text('Planını yalnızca sen görürsün.'), findsOneWidget);
    expect(find.text('Kalan tekrar'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Soru çöz');
    await tester.pumpAndSettle();
    await press(tester, find.text('Ödeve bağla'));
    await press(tester, find.widgetWithText(ListTile, 'Ada alıştırması'));
    await press(tester, find.text('Plana ekle'));
    expect(repo.writes.last.$3, {
      'studentId': 'a',
      'title': 'Soru çöz',
      'day': '2026-12-23',
      'recipientId': 'h1',
    });
    expect(find.text('Soru çöz'), findsNothing);
    await press(tester, find.byType(Checkbox));
    expect(repo.writes.last.$2, 'p2');
    expect(repo.writes.last.$3, {'action': 'mark', 'done': true});
    await press(tester, find.byIcon(Icons.delete_outline));
    expect(repo.writes.last.$3, {'action': 'remove'});
  });

  testWidgets('a sent request is confirmed and Back returns home', (
    tester,
  ) async {
    final lessons = _Lessons();
    await _start(tester, Role.student, _Learning(), lessons: lessons);
    await press(tester, find.text('Ders talep et'));
    await press(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    expect(lessons.saved, [Operation.request]);
    expect(find.text('Talep gönderildi'), findsOneWidget);
    await press(tester, find.widgetWithText(TextButton, 'Takvim'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Bugün'), findsOneWidget);
  });

  testWidgets('a time offer opens the pending requests', (tester) async {
    await _start(tester, Role.student, _Learning());
    await press(tester, find.text('Öğretmenin yeni bir saat önerdi'));
    expect(find.text('Ders talepleri'), findsOneWidget);
  });

  testWidgets('switching children never leaves the previous data', (
    tester,
  ) async {
    final repo = _Learning(children: [ada, ece]);
    await _start(tester, Role.guardian, repo);
    await press(tester, nav('Haftalık rapor'));
    expect(find.textContaining('Ada için paylaşılan not'), findsOneWidget);
    final slow = repo.waiting['b'] = Completer<void>();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ece Test'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Ada için paylaşılan not'), findsNothing);
    expect(find.textContaining('Kuvvet'), findsNothing);
    slow.complete();
    await tester.pumpAndSettle();
    expect(find.text('0 derse katıldı · 1 derse katılmadı'), findsOneWidget);
    await press(tester, nav('Ödevler'));
    expect(find.text('Ece alıştırması'), findsOneWidget);
    expect(find.text('Ada alıştırması'), findsNothing);
  });

  testWidgets('guardian is read-only and returns to the lesson history', (
    tester,
  ) async {
    final lessons = _Lessons();
    final repo = _Learning();
    await _start(tester, Role.guardian, repo, lessons: lessons);
    expect(find.text('Çalışma planı'), findsNothing);
    expect(find.text('Formülleri tekrar et'), findsNothing);
    await press(tester, nav('Ödevler'));
    await press(tester, find.text('Ada alıştırması'));
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Ödevi teslim et'), findsNothing);
    await press(tester, nav('Ders geçmişi'));
    await press(tester, find.text('Fen eski'));
    expect(lessons.opened, ['eski']);
    expect(find.text('Ders özeti'), findsOneWidget);
    final before = repo.reads;
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Ders geçmişi'), findsOneWidget);
    expect(find.text('Fen eski'), findsOneWidget);
    expect(repo.reads, before + 1);
    expect(repo.writes, isEmpty);
  });

  testWidgets('an unlinked child disappears and the other one stays', (
    tester,
  ) async {
    final repo = _Learning(children: [ada, ece]);
    await _start(tester, Role.guardian, repo);
    repo.children = [ece];
    await press(tester, nav('Ders geçmişi'));
    await press(tester, find.text('Fen eski'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Fen eski'), findsNothing);
    expect(find.text('Fen ece'), findsOneWidget);
  });

  testWidgets('a repeated 403 ends in a retry screen instead of a loop', (
    tester,
  ) async {
    final repo = _Learning()..boardError = Failure.forbidden;
    await _start(tester, Role.guardian, repo);
    expect(find.text('Yeniden dene'), findsOneWidget);
    expect(repo.reads, 1);
  });

  testWidgets('account opens from the capsule and returns home', (
    tester,
  ) async {
    await _start(tester, Role.student, _Learning());
    await press(tester, nav('Hesabım'));
    expect(find.text('Hesabım'), findsOneWidget);
    await press(tester, find.byTooltip('Geri dön'));
    expect(find.text('Bugün'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      testWidgets('all screens fit ${brightness.name} $size x$scale', (
        tester,
      ) async {
        Future<void> open(Role role) => _start(
          tester,
          role,
          _Learning(children: [ada, ece]),
          size: size,
          scale: scale,
          brightness: brightness,
        );
        await open(Role.student);
        await press(tester, find.text('Ada alıştırması'));
        await press(tester, find.text('Görseli aç'));
        await press(tester, nav('Gelişimim'));
        await press(tester, find.text('Konularım'));
        await press(tester, nav('Ana sayfa'));
        await press(tester, find.byIcon(Icons.edit_calendar_outlined));
        await tester.pumpWidget(const SizedBox());
        await open(Role.guardian);
        await press(tester, nav('Ders geçmişi'));
        await press(tester, nav('Ödevler'));
        await press(tester, nav('Haftalık rapor'));
        await press(tester, find.byTooltip('Önceki'));
        expect(find.text('Bu dönemde kayıt yok.'), findsOneWidget);
        await press(tester, nav('Ana sayfa'));
        await press(tester, find.text('Gelişim raporu'));
        await press(tester, nav('Ana sayfa'));
        await press(tester, find.text('Çocuklarım'));
        await press(tester, find.text('Ece Test'));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
