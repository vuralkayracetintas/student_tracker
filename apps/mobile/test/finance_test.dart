import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/finance/data/finance_api.dart';
import 'package:student_tracker/features/finance/data/secure_expense_store.dart';
import 'package:student_tracker/features/finance/domain/finance.dart';
import 'package:student_tracker/features/finance/presentation/finance_bloc.dart';
import 'package:student_tracker/features/learning/domain/learning.dart';
import 'package:student_tracker/features/lessons/domain/lessons.dart';
import 'package:student_tracker/features/students/domain/student_repository.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

final today = DateTime(2026, 12, 24);
const ada = Student('a', 'Ada Test', 'Fen', pricing: 'hourly', rate: 15050),
    ece = Student('b', 'Ece Test', 'Fen');

LedgerLine line(
  String id,
  LineKind kind,
  int amount, {
  int credits = 0,
  int? left,
  String title = '',
  String note = '',
  bool voided = false,
}) => (
  id: id,
  kind: kind,
  day: today,
  title: title,
  amount: amount,
  credits: credits,
  left: left,
  note: note,
  method: kind == LineKind.payment ? PaymentMethod.transfer : null,
  voided: voided,
  reason: voided ? 'Yanlış tutar' : '',
);

class _Finance implements FinanceRepository {
  final writes = <(FinanceAction, String?, Map<String, Object>, String)>[];
  final read = <String>[];
  Failure? saveError, readError;
  void Function()? onSave;
  List<LedgerLine> lines = [
    line('l1', LineKind.lesson, 0, credits: -1, left: 7, title: 'Kuvvet dersi'),
    line('p1', LineKind.package, 400000, credits: 8, left: 8),
    line('t1', LineKind.payment, 100000, note: 'Elden'),
    line('t0', LineKind.payment, 5000, voided: true),
  ];

  @override
  Future<FinanceBoard> board() async {
    if (readError != null) throw readError!;
    return FinanceBoard(
      today,
      students: [
        (student: ece, credits: 0, balance: -5000, overdue: 0, due: null),
        (
          student: ada,
          credits: 7,
          balance: 300000,
          overdue: 120000,
          due: DateTime(2026, 12, 22),
        ),
      ],
      months: [
        (
          month: DateTime(2026, 11),
          charged: 70000,
          collected: 60000,
          weeks: const [60000, 0, 0, 0, 0],
        ),
        (
          month: DateTime(2026, 12),
          charged: 400000,
          collected: 100000,
          weeks: const [20000, 0, 30000, 50000, 0],
        ),
      ],
    );
  }

  @override
  Future<Statement> statement(String studentId) async {
    read.add(studentId);
    if (readError != null) throw readError!;
    return studentId == 'a'
        ? Statement(
            ada,
            credits: 7,
            balance: 300000,
            overdue: 120000,
            due: DateTime(2026, 12, 22),
            lines: lines,
          )
        : const Statement(ece, balance: -5000);
  }

  @override
  Future<void> save(
    FinanceAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  ) async {
    writes.add((action, id, fields, key));
    onSave?.call();
    if (saveError != null) throw saveError!;
  }
}

class _Settled extends _Finance {
  @override
  Future<Statement> statement(String studentId) async =>
      Statement(ada, lines: [line('t', LineKind.payment, 100)]);
}

class _Expenses implements ExpenseStore {
  final areas = <String, List<Expense>>{};
  bool broken = false;
  int writes = 0;
  @override
  Future<List<Expense>> read(String area) async =>
      broken ? throw const FormatException() : areas[area] ?? const [];
  @override
  Future<void> write(String area, List<Expense> items) async {
    writes++;
    areas[area] = items;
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
  Fields? saved;
  @override
  Future<CalendarWeek> week(DateTime day) async => const CalendarWeek([]);
  @override
  Future<String> save(
    Operation o,
    String? id,
    Fields fields,
    String key,
  ) async {
    saved = fields;
    throw Failure.offline;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'test';
  @override
  Future<void> save(String? value) async {}
}

Future<void> _start(
  WidgetTester tester,
  Role role,
  _Finance finance, {
  _Expenses? expenses,
  _Lessons? lessons,
  FakeStudents? students,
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
      day: today,
      now: () => today,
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
      students: students ?? FakeStudents(),
      lessons: lessons ?? _Lessons(),
      learning: _Learning(),
      finance: finance,
      expenses: expenses ?? _Expenses(),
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
Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> openAda(WidgetTester tester, String page) async {
  await press(tester, nav('Cüzdan'));
  await press(tester, find.textContaining('Bekleyen ·'));
  await press(tester, find.textContaining('Ada Test'));
  await press(tester, find.text(page));
}

void main() {
  setUpAll(loadAppFonts);

  test('money is read as whole kuruş and unclear input is refused', () {
    for (final (text, value) in [
      ('1250', 125000),
      ('1.250', 125000),
      ('1.250,5', 125050),
      (' 1250,50 ', 125050),
      ('12.5', 1250),
      ('0,01', 1),
      ('1.000.000', maxAmount),
      ('1.000.000,01', null),
      ('0', null),
      ('', null),
      ('-5', null),
      ('1,250', null),
      ('1.25.0', null),
      ('12a', null),
      ('9999999999999999999999', null),
      ('1.000.000.000.000.000.000.000', null),
      ('184.467.440.737.095.517', null),
    ]) {
      expect(parseMoney(text), value, reason: text);
    }
    for (final kurus in [1, 10, 105, 12500, 125050]) {
      expect(parseMoney(moneyText(kurus)), kurus);
    }
  });

  test('API maps both roles and sends each write to its own path', () async {
    final posts = <String, Map<String, dynamic>>{};
    final api = FinanceApi(
      SessionApi(
        Uri.parse('https://example.test/api/v1'),
        MockClient((req) async {
          final path = req.url.path.replaceFirst('/api/v1', '');
          if (req.method == 'POST') {
            posts[path] = jsonDecode(req.body);
            return http.Response('{"id":"x"}', 200);
          }
          return http.Response(
            jsonEncode(
              path == '/finance'
                  ? {
                      'today': '2026-12-24',
                      'students': [
                        {
                          'id': 'a',
                          'fullName': 'Ada',
                          'subject': 'Fen',
                          'credits': 2,
                          'balance': 50,
                          'overdue': 10,
                          'due': '2026-12-20',
                        },
                      ],
                      'months': [
                        {
                          'month': '2026-12',
                          'charged': 90,
                          'collected': 40,
                          'weeks': [0, 40, 0, 0, 0],
                        },
                      ],
                    }
                  : {
                      // As a guardian receives it: no price and no notes.
                      'student': {'id': 'a', 'fullName': 'Ada', 'subject': 'F'},
                      'credits': 2,
                      'balance': 50,
                      'overdue': 10,
                      'due': null,
                      'lines': [
                        {
                          'id': 'l',
                          'kind': 'period',
                          'day': '2026-12-01',
                          'title': 'Aralık',
                          'amount': 90,
                          'credits': 0,
                        },
                      ],
                    },
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
        _Store(),
      ),
    );
    final board = await api.board();
    expect(board.month(today).collected, 40);
    expect(board.month(DateTime(2026, 10)).charged, 0);
    expect((board.outstanding, board.overdue), (50, 10));
    expect(board.month(today).weeks[1], 40);
    expect(daysLate(board.students.single.due, today), 4);
    expect(daysLate(DateTime(2026, 12, 25), today), 0);
    final statement = await api.statement('a');
    expect(statement.lines.single.kind, LineKind.period);
    expect(statement.lines.single.note, '');
    await api.save(FinanceAction.addEntry, null, {'amount': 5}, 'k1');
    await api.save(FinanceAction.voidEntry, 'e', {'reason': 'r'}, 'k2');
    await api.save(FinanceAction.setPrice, 'a', {'rate': 1}, 'k3');
    expect(posts, {
      '/finance/entries': {'amount': 5, 'key': 'k1'},
      '/finance/entries/e/void': {'reason': 'r', 'key': 'k2'},
      '/finance/students/a/price': {'rate': 1, 'key': 'k3'},
    });
  });

  test('stored expenses survive a round trip and damage is reported', () {
    final items = <Expense>[
      (
        id: '1',
        kind: ExpenseKind.rent,
        title: 'Derslik',
        amount: 5050,
        day: DateTime(2026, 12, 3),
      ),
    ];
    expect(decodeExpenses(encodeExpenses(items)), items);
    expect(decodeExpenses(null), isEmpty);
    expect(() => decodeExpenses('{'), throwsA(anything));
    expect(expensesIn(items, DateTime(2026, 12, 31)), 5050);
    expect(expensesIn(items, DateTime(2025, 12)), 0);
  });

  testWidgets('a payment whose answer was lost keeps its key', (tester) async {
    final repo = _Finance()..saveError = Failure.offline;
    await _start(tester, Role.teacher, repo);
    await openAda(tester, 'Tahsilat kaydı');
    final save = find.widgetWithText(FilledButton, 'Kaydet');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(field('Tutar'), '1.250,50');
    await tester.pumpAndSettle();
    await press(tester, save);
    expect(find.widgetWithText(TextFormField, '1.250,50'), findsOneWidget);
    // Leaving the form and typing the same payment again is still a repeat.
    await press(tester, find.byTooltip('Geri dön'));
    await press(tester, find.text('Tahsilat kaydı'));
    repo.saveError = null;
    await tester.enterText(field('Tutar'), '1250,5');
    await tester.pumpAndSettle();
    await press(tester, save);
    expect(repo.writes, hasLength(2));
    expect(repo.writes[0].$4, repo.writes[1].$4);
    expect(repo.writes.last.$3, {
      'studentId': 'a',
      'kind': 'payment',
      'day': '2026-12-24',
      'amount': 125050,
      'note': '',
      'method': 'cash',
    });
    expect(find.text('Ödeme durumu'), findsOneWidget);
  });

  testWidgets('an edited payment first shows what is already stored', (
    tester,
  ) async {
    final repo = _Finance()..saveError = Failure.unavailable;
    await _start(tester, Role.teacher, repo);
    await openAda(tester, 'Tahsilat kaydı');
    final save = find.widgetWithText(FilledButton, 'Kaydet');
    await tester.enterText(field('Tutar'), '200');
    await tester.pumpAndSettle();
    await press(tester, save);
    repo
      ..saveError = null
      ..lines = [
        for (var i = 0; i < 8; i++)
          line('l$i', LineKind.lesson, 5000, title: 'Ders $i'),
        // Written for an earlier day, so it is not among the newest.
        ...repo.lines,
        line('new', LineKind.payment, 20000),
      ];
    await tester.enterText(field('Tutar'), '300');
    await tester.pumpAndSettle();
    await press(tester, save);
    expect(repo.writes, hasLength(1));
    expect(find.textContaining('200 TL alındı'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '300'), findsOneWidget);
    await press(tester, save);
    expect(repo.writes, hasLength(2));
    expect(repo.writes[0].$4, isNot(repo.writes[1].$4));
  });

  testWidgets('a payment can start from the overview by choosing a student', (
    tester,
  ) async {
    final repo = _Finance()..saveError = Failure.offline;
    await _start(tester, Role.teacher, repo);
    Future<void> enter() async {
      await press(tester, find.text('Tahsilat kaydı ekle'));
      await tester.enterText(field('Tutar'), '1000');
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Kaydet');
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await press(tester, find.byType(DropdownButtonFormField<String>));
      await tester.tap(find.text('Ada Test · Fen').last);
      await tester.pumpAndSettle();
    }

    await press(tester, nav('Cüzdan'));
    await enter();
    expect(find.text('3.000 TL'), findsOneWidget);
    expect(find.text('2.000 TL'), findsOneWidget);
    await press(tester, find.text('Banka havalesi'));
    await press(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    expect(repo.writes.single.$3, containsPair('method', 'transfer'));
    // Coming back this way shows what the lost answer may have stored.
    repo.lines = [line('new', LineKind.payment, 100000), ...repo.lines];
    await press(tester, find.byTooltip('Geri dön'));
    await enter();
    expect(find.textContaining('1.000 TL alındı'), findsWidgets);
    repo.saveError = null;
    // The same payment is still a repeat of the lost one.
    await press(tester, find.text('Banka havalesi'));
    await press(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    expect(repo.writes, hasLength(2));
    expect(repo.writes[0].$4, repo.writes[1].$4);
    expect(find.text('Gelir ve gider'), findsOneWidget);
  });

  testWidgets('a draft is not carried from one student to another', (
    tester,
  ) async {
    await _start(tester, Role.teacher, _Finance());
    await openAda(tester, 'Tahsilat kaydı');
    await tester.enterText(field('Tutar'), '750');
    await tester.enterText(field('Not (yalnızca sen görürsün)'), 'Ada notu');
    await tester.pumpAndSettle();
    await press(tester, find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.text('Ece Test · Fen').last);
    await tester.pumpAndSettle();
    expect(find.text('Ece Test · Fen'), findsOneWidget);
    expect(find.text('750'), findsNothing);
    expect(find.text('Ada notu'), findsNothing);
  });

  testWidgets('a settled guardian account reads as paid', (tester) async {
    await _start(tester, Role.guardian, _Settled());
    await press(tester, nav('Ödemeler'));
    expect(find.text('Ödendi'), findsOneWidget);
  });

  testWidgets('a stored payment leaves the form when only the refresh fails', (
    tester,
  ) async {
    final repo = _Finance();
    await _start(tester, Role.teacher, repo);
    await openAda(tester, 'Tahsilat kaydı');
    await tester.enterText(field('Tutar'), '200');
    await tester.pumpAndSettle();
    repo.onSave = () => repo.readError = Failure.offline;
    await press(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    expect(find.text('Ödeme durumu'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    repo.readError = null;
    await press(tester, find.byType(TextButton));
    expect(find.text('Hareketler'), findsOneWidget);
    expect(repo.writes, hasLength(1));
  });

  testWidgets('package, period, price and void send their own fields', (
    tester,
  ) async {
    final repo = _Finance();
    await _start(tester, Role.teacher, repo);
    final save = find.widgetWithText(FilledButton, 'Kaydet');
    await openAda(tester, 'Ders paketi');
    expect(find.text('1 / 8 ders kullanıldı'), findsOneWidget);
    await press(tester, find.text('Ders hareketleri'));
    expect(find.textContaining('-1 ders · Kalan 7'), findsOneWidget);
    expect(find.textContaining('+8 ders · Kalan 8'), findsOneWidget);
    await press(tester, find.byTooltip('Geri dön'));
    await press(tester, find.text('Yeni paket tanımla'));
    await tester.enterText(field('Tutar'), '4000');
    await tester.enterText(field('Ders sayısı'), '201');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(field('Ders sayısı'), '8');
    await tester.pumpAndSettle();
    await press(tester, save);
    expect(repo.writes.last.$3, containsPair('credits', 8));
    expect(repo.writes.last.$3, containsPair('amount', 400000));

    await press(tester, find.byTooltip('Geri dön'));
    await press(tester, find.text('Dönem ücreti'));
    await tester.enterText(field('Dönem (örneğin Aralık)'), 'Aralık');
    await tester.enterText(field('Tutar'), '900');
    await tester.pumpAndSettle();
    await press(tester, save);
    expect(repo.writes.last.$3, containsPair('title', 'Aralık'));

    await press(tester, find.text('Ücretlendirme'));
    expect(find.widgetWithText(TextFormField, '150,50'), findsOneWidget);
    await press(tester, find.text('Ücretsiz'));
    await press(tester, save);
    expect(repo.writes.last.$1, FinanceAction.setPrice);
    expect(repo.writes.last.$3, {'pricing': 'free', 'rate': 0});

    // A lesson and a voided entry cannot be voided here.
    await press(tester, find.text('Kuvvet dersi'));
    expect(find.byType(AlertDialog), findsNothing);
    await press(tester, find.textContaining('Elden'));
    final confirm = find.widgetWithText(TextButton, 'İptal et');
    expect(tester.widget<TextButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Çift yazıldı');
    await tester.pumpAndSettle();
    await press(tester, confirm);
    final last = repo.writes.last;
    expect((last.$1, last.$2), (FinanceAction.voidEntry, 't1'));
    expect(last.$3, {'reason': 'Çift yazıldı'});
  });

  testWidgets('expenses stay on the device and lower the month net', (
    tester,
  ) async {
    final repo = _Finance(), expenses = _Expenses();
    await _start(tester, Role.teacher, repo, expenses: expenses);
    await press(tester, nav('Cüzdan'));
    expect(find.text('Net nakit · 1.000 TL'), findsOneWidget);
    await press(tester, find.textContaining('Gider ·'));
    await press(tester, find.text('Gider ekle'));
    await press(tester, find.text('Kira'));
    await tester.enterText(field('Tutar'), '250');
    await tester.pumpAndSettle();
    await press(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    expect(expenses.areas['m']!.single.amount, 25000);
    expect(repo.writes, isEmpty);
    await press(tester, find.byTooltip('Geri dön'));
    await press(tester, find.text('Net nakit · 750 TL'));
    expect(find.text('Kira'), findsOneWidget);
    await press(tester, find.byTooltip('Önceki'));
    expect(find.text('700 TL'), findsOneWidget);
    expect(find.text('Kira'), findsNothing);
    await press(tester, find.byTooltip('Geri dön'));
    await press(tester, find.textContaining('Gider ·'));
    await press(tester, find.byTooltip('Sil'));
    await press(tester, find.widgetWithText(TextButton, 'Sil'));
    expect(expenses.areas['m'], isEmpty);
  });

  testWidgets('unreadable expenses are reported and never overwritten', (
    tester,
  ) async {
    final expenses = _Expenses()..broken = true;
    await _start(tester, Role.teacher, _Finance(), expenses: expenses);
    await press(tester, nav('Cüzdan'));
    expect(find.text('Net nakit · —'), findsOneWidget);
    await press(tester, find.text('Giderler'));
    expect(find.text('Gider ekle'), findsNothing);
    expect(expenses.writes, 0);
  });

  test('a write does not replace unreadable expenses', () async {
    final expenses = _Expenses()..broken = true;
    final bloc = FinanceBloc(_Finance(), expenses, 'm');
    await bloc.stream.firstWhere((s) => s.board != null);
    bloc.add(
      AddExpense((
        id: '1',
        kind: ExpenseKind.other,
        title: '',
        amount: 1,
        day: today,
      )),
    );
    final state = await bloc.stream.firstWhere((s) => !s.busy);
    expect((state.failure, state.saved), (Failure.storage, false));
    expect(expenses.writes, 0);
    await bloc.close();
  });

  testWidgets('a guardian reads payments and cannot write', (tester) async {
    final repo = _Finance()
      ..lines = [line('p1', LineKind.package, 400000, credits: 8)];
    await _start(tester, Role.guardian, repo);
    await press(tester, find.text('Ödemeler'));
    expect(repo.read, ['a']);
    expect(find.byTooltip('Hesabım'), findsOneWidget);
    expect(find.text('3.000 TL'), findsOneWidget);
    expect(find.text('8 derslik paket'), findsOneWidget);
    expect(find.text('Tahsilat kaydı'), findsNothing);
    await press(tester, find.text('8 derslik paket'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(repo.writes, isEmpty);
  });

  testWidgets('a guardian can retry payments after a failure', (tester) async {
    final repo = _Finance()..readError = Failure.offline;
    await _start(tester, Role.guardian, repo);
    await press(tester, find.text('Ödemeler'));
    expect(find.text('3.000 TL'), findsNothing);
    repo.readError = null;
    await press(tester, find.text('Yeniden dene'));
    expect(find.text('3.000 TL'), findsOneWidget);
  });

  testWidgets('a student never sees or requests payments', (tester) async {
    final repo = _Finance();
    await _start(tester, Role.student, repo);
    for (final page in ['Gelişimim', 'Odaklan', 'Ana sayfa']) {
      await press(tester, nav(page));
      expect(find.text('Ödemeler'), findsNothing);
      expect(nav('Cüzdan'), findsNothing);
    }
    expect(repo.read, isEmpty);
  });

  testWidgets('the profile opens one student and returns to the list', (
    tester,
  ) async {
    final repo = _Finance();
    await _start(
      tester,
      Role.teacher,
      repo,
      students: FakeStudents()..records.addAll([ada, ece]),
    );
    await press(tester, nav('Öğrenciler'));
    await press(tester, find.textContaining('Ece Test'));
    await press(tester, find.text('Ödeme durumu'));
    expect(repo.read, ['b']);
    expect(find.text('Peşin ödenen'), findsOneWidget);
    await press(tester, find.byTooltip('Geri dön'));
    expect(find.textContaining('Ada Test'), findsWidgets);
    await press(tester, nav('Cüzdan'));
    expect(find.text('Gelir ve gider'), findsOneWidget);
    await press(tester, nav('Ana sayfa'));
    expect(find.text('Gelir ve gider'), findsNothing);
    // The dashboard fake answers after a delay.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a new lesson takes the price of its student in lira', (
    tester,
  ) async {
    final lessons = _Lessons();
    await _start(
      tester,
      Role.teacher,
      _Finance(),
      lessons: lessons,
      students: FakeStudents()..records.addAll([ada, ece]),
    );
    await press(tester, nav('Ekle'));
    await press(tester, find.text('Ada Test'));
    expect(find.widgetWithText(TextFormField, '150,50'), findsOneWidget);
    await press(tester, find.text('Kaydet'));
    expect(lessons.saved, containsPair('pricing', 'hourly'));
    expect(lessons.saved, containsPair('rate', 15050));
    await press(tester, find.text('Ada Test'));
    await press(tester, find.text('Ece Test'));
    expect(find.text('Ücret (TL)'), findsNothing);
    // A suggestion does not stay behind for another choice, such as a group.
    await press(tester, find.text('Ece Test'));
    await press(tester, find.text('Ada Test'));
    expect(find.text('Ücret (TL)'), findsOneWidget);
    await press(tester, find.text('Ada Test'));
    expect(find.text('Ücret (TL)'), findsNothing);
  });

  for (final brightness in Brightness.values) {
    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      testWidgets('finance fits ${brightness.name} $size x$scale', (
        tester,
      ) async {
        Future<void> open(Role role) => _start(
          tester,
          role,
          _Finance(),
          expenses: _Expenses()
            ..areas['m'] = [
              (
                id: '1',
                kind: ExpenseKind.material,
                title: 'Deney malzemesi ve uzun bir açıklama',
                amount: 1234567,
                day: today,
              ),
            ],
          size: size,
          scale: scale,
          brightness: brightness,
        );
        Future<void> back() => press(tester, find.byTooltip('Geri dön'));
        await open(Role.teacher);
        await press(tester, nav('Cüzdan'));
        await press(tester, find.textContaining('Net nakit ·'));
        await back();
        await press(tester, find.text('Tahsilat kaydı ekle'));
        await back();
        await press(tester, find.textContaining('Gider ·'));
        // The action follows the list on a small screen.
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
        await tester.pumpAndSettle();
        await press(tester, find.text('Gider ekle'));
        await back();
        await back();
        await press(tester, find.textContaining('Bekleyen ·'));
        await press(tester, find.textContaining('Ada Test'));
        for (final page in [
          'Tahsilat kaydı',
          'Ders paketi',
          'Dönem ücreti',
          'Ücretlendirme',
        ]) {
          await press(tester, find.text(page));
          await back();
        }
        await press(tester, find.textContaining('Elden'));
        await press(tester, find.text('Vazgeç'));
        await tester.pumpWidget(const SizedBox());
        await open(Role.guardian);
        await press(tester, find.text('Ödemeler'));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
