import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/classroom/domain/classroom.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/finance/domain/finance.dart';
import 'package:student_tracker/features/learning/domain/learning.dart';
import 'package:student_tracker/features/lessons/domain/lessons.dart';
import 'package:student_tracker/features/reports/data/report_api.dart';
import 'package:student_tracker/features/reports/domain/report.dart';
import 'package:student_tracker/features/reports/presentation/ledger_sheet.dart';
import 'package:student_tracker/features/reports/presentation/report_cubit.dart';
import 'package:student_tracker/features/reports/presentation/report_pdf.dart';
import 'package:student_tracker/features/students/domain/student_repository.dart';
import 'package:student_tracker/l10n/app_localizations.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

final now = DateTime(2026, 12, 23, 12);
const isik = Student('a', 'Işık Öztürk', 'Matematik');

LearnerLesson lesson(
  DateTime start, {
  bool attended = true,
  String topic = '',
  String note = '',
}) => (
  id: 'l${start.month}${start.day}',
  subject: 'Matematik',
  start: start,
  end: start.add(const Duration(hours: 1)),
  online: false,
  location: '',
  status: LessonStatus.completed,
  pending: false,
  attended: attended,
  topic: topic,
  notes: [if (note.isNotEmpty) (id: 'n', text: note)],
);

Homework homework(
  String title,
  DateTime due, {
  int? correct,
  int? wrong,
  String type = 'questions',
}) => Homework(
  id: title,
  version: 1,
  status: correct == null ? WorkStatus.assigned : WorkStatus.completed,
  late: false,
  title: title,
  text: '',
  type: type,
  due: due,
  history: [
    if (correct != null)
      (
        version: 1,
        status: WorkStatus.completed,
        date: due,
        feedback: 'İşlemleri göster',
        correct: correct,
        wrong: wrong,
        blank: null,
        fromStudent: false,
        text: '',
        hasImage: false,
      ),
  ],
);

LearnerBoard sample() => LearnerBoard(
  isik,
  lessons: [
    lesson(DateTime(2026, 11, 10, 9), topic: 'Limit'),
    lesson(DateTime(2026, 12, 1, 9), topic: 'Türev'),
    lesson(DateTime(2026, 12, 21, 9), topic: 'İntegral', note: 'Veliye not'),
    lesson(DateTime(2026, 12, 22, 9), attended: false),
  ],
  homework: [
    homework('Kasım föyü', DateTime(2026, 11, 20), correct: 5, wrong: 5),
    homework('Türev föyü', DateTime(2026, 12, 10), correct: 81, wrong: 19),
    homework('Geciken', DateTime(2026, 12, 20)),
    homework('Gelecek', DateTime(2026, 12, 30)),
    homework(
      'Deneme',
      DateTime(2026, 12, 22),
      correct: 3,
      wrong: 1,
      type: 'exam',
    ),
  ],
);

StudentReport full({bool linked = true}) => StudentReport(
  sample(),
  remarks: [
    (
      start: DateTime(2026, 12, 21, 9),
      evaluation: 'Gizli değerlendirme',
      goal: 'Türev tekrarı',
    ),
    (start: DateTime(2026, 11, 10, 9), evaluation: 'Kasım', goal: ''),
  ],
  focus: linked
      ? {
          DateTime(2026, 12): const [3600, 5400, 0, 1200, 0],
        }
      : null,
);

class _Reports implements ReportRepository {
  _Reports([StudentReport? value]) : value = value ?? full();
  StudentReport value;
  Failure? error;
  final read = <String>[];
  @override
  Future<StudentReport> report(String studentId) async {
    read.add(studentId);
    if (error != null) throw error!;
    return value;
  }
}

class _Files implements FileSaver {
  final saved = <ReportFile>[];
  bool cancel = false, broken = false;
  Completer<void>? waiting;
  @override
  Future<bool> save(ReportFile file) async {
    await waiting?.future;
    if (broken) throw StateError('disk');
    if (cancel) return false;
    saved.add(file);
    return true;
  }
}

LedgerLine line(
  LineKind kind,
  int amount, {
  int credits = 0,
  String title = '',
  String note = '',
  bool voided = false,
}) => (
  id: '$kind$amount',
  kind: kind,
  day: DateTime(2026, 12, 24),
  title: title,
  amount: amount,
  credits: credits,
  left: null,
  note: note,
  method: kind == LineKind.payment ? PaymentMethod.cash : null,
  voided: voided,
  reason: '',
);
final ledger = Statement(
  isik,
  credits: 7,
  balance: 300050,
  lines: [
    line(LineKind.payment, 5000, voided: true),
    line(LineKind.payment, 100000, note: '=1+1 <Elden> & \u0001'),
    line(LineKind.lesson, 0, credits: -1, title: 'Türev'),
    line(LineKind.package, 400050, credits: 8),
  ],
);

class _Finance implements FinanceRepository {
  Failure? error;
  int reads = 0;
  @override
  Future<Statement> statement(String studentId) async {
    reads++;
    return error == null ? ledger : throw error!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Expenses implements ExpenseStore {
  @override
  Future<List<Expense>> read(String area) async =>
      fail('A report must not read the expenses');
  @override
  Future<void> write(String area, List<Expense> items) async {}
}

class _Learning implements LearningRepository {
  LearnerBoard value = sample();
  int reads = 0;
  @override
  Future<List<Student>> learners() async => const [isik];
  @override
  Future<LearnerBoard> board(String studentId) async {
    reads++;
    return value;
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
  Role role, {
  _Reports? reports,
  _Files? files,
  _Finance? finance,
  _Learning? learning,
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
  final students = FakeStudents()..records.add(isik);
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
      students: students,
      learning: learning ?? _Learning(),
      finance: finance ?? _Finance(),
      expenses: _Expenses(),
      reports: reports ?? _Reports(),
      files: files ?? _Files(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, Finder finder) async {
  // The action below a long page is built only once it is near.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await settle(tester);
}

/// Fonts are read outside the fake clock while a file is prepared.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Finder nav(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

Future<void> openReport(WidgetTester tester) async {
  await press(tester, nav('Öğrenciler'));
  await press(tester, find.text('Işık Öztürk'));
  await press(tester, find.text('Gelişim raporu'));
}

Future<void> openWeek(WidgetTester tester) async {
  await press(tester, find.text('Haftalık rapor'));
  await press(tester, find.text('PDF hazırla'));
}

String sheet(ReportFile file, [String path = 'xl/worksheets/sheet1.xml']) =>
    utf8.decode(ZipDecoder().decodeBytes(file.bytes).findFile(path)!.content);

void main() {
  final s = lookupAppLocalizations(const Locale('tr'));
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting('tr');
  });

  test('a month counts only its own records and compares with the last', () {
    final december = MonthReport(full(), DateTime(2026, 12, 23), now);
    expect(december.summary.attended, 2);
    expect(december.summary.missed, 1);
    expect(december.summary.topics.map((t) => t.topic), ['İntegral', 'Türev']);
    // Work due on the 30th is not counted against the student yet.
    expect(december.completion, (done: 2, total: 3));
    expect(december.summary.exercises, (correct: 81, wrong: 19, blank: 0));
    expect(december.summary.exams, (correct: 3, wrong: 1, blank: 0));
    expect(december.remarks.single.goal, 'Türev tekrarı');
    expect(december.focusWeeks, [3600, 5400, 0, 1200, 0]);
    expect(december.previous.month, DateTime(2026, 11));
    expect(december.previous.completion, (done: 1, total: 1));
    expect(december.previous.focusWeeks, [0, 0, 0, 0, 0]);
    expect(MonthReport(full(linked: false), now, now).focusWeeks, isNull);
    expect(
      MonthReport(full(), DateTime(2026, 1), now).previous.month,
      DateTime(2025, 12),
    );
    expect(percent(0, 0), isNull);
    expect(percent(199, 200), 99);
  });

  test('file names are plain ASCII', () {
    expect(fileStem('Işık Öztürk-Şen'), 'Isik-Ozturk-Sen');
    expect(fileStem('../a/b'), 'a-b');
    expect(fileStem('李'), 'rapor');
  });

  test('API keeps private remarks and focus outside the record', () async {
    late http.Request seen;
    final client = MockClient((req) async {
      seen = req;
      return http.Response(
        jsonEncode({
          'record': {
            'student': {'id': 'a', 'fullName': 'Ada', 'subject': 'Fen'},
            'lessons': [],
            'homework': [],
          },
          'remarks': [
            {
              'lessonId': 'l',
              'startsAt': '2026-12-21T06:00:00Z',
              'evaluation': 'x',
              'goal': 'y',
            },
          ],
          'focus': [
            {
              'month': '2026-12',
              'weeks': [1, 2, 3, 4, 5],
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final result = await ReportApi(
      SessionApi(Uri.parse('https://example.test'), client, _Store()),
    ).report('a');
    expect(seen.method, 'GET');
    expect(seen.url.path, endsWith('/reports/students/a'));
    expect(result.record.student.fullName, 'Ada');
    expect(result.remarks.single.goal, 'y');
    expect(result.focus, {
      DateTime(2026, 12): [1, 2, 3, 4, 5],
    });
  });

  test('the ledger sheet adds up, skips voided lines and escapes text', () {
    final file = ledgerSheet(s, ledger);
    expect(file.name, 'Isik-Ozturk-odemeler.xlsx');
    final xml = sheet(file);
    expect(xml, contains('<v>4000.50</v>'));
    expect(xml, contains('<v>1000.00</v>'));
    // 4000,50 − 1000,00
    expect(xml, contains('<v>3000.50</v>'));
    expect(xml, isNot(contains('<v>50.00</v>')));
    // 24 December 2026 as a spreadsheet day.
    expect(xml, contains('<v>46380</v>'));
    expect(xml, contains('=1+1 &lt;Elden&gt; &amp; </t>'));
    expect(xml, isNot(contains('<f>')));
    expect(sheet(file, 'xl/workbook.xml'), contains('Ödeme dökümü'));
  });

  test('only emoji are left out of a PDF', () {
    expect(
      printable('Harika 👏🏽 ❤️ 👨‍👩‍👧 √2 ≤ 3² © 7'),
      'Harika    √2 ≤ 3² © 7',
    );
  });

  test('a PDF spans pages for very long shared notes', () async {
    Future<ReportFile> build(LearnerBoard value) => reportPdf(
      s,
      student: isik,
      report: LearnerReport(value),
      period: 'Aralık 2026',
      stem: 'x',
      created: now,
    );
    final short = await build(sample());
    expect(ascii.decode(short.bytes.take(5).toList()), '%PDF-');
    expect(short.pages, 1);
    final long = await build(
      LearnerBoard(
        isik,
        lessons: [
          lesson(DateTime(2026, 12, 1), note: 'Satır 👏\n' * 400),
          for (var i = 0; i < 28; i++)
            lesson(DateTime(2026, 11, i + 1), topic: 'Konu $i' * 20),
        ],
      ),
    );
    expect(long.pages, greaterThan(5));
    expect((await build(const LearnerBoard(isik))).pages, 1);
  });

  test('a slower earlier file never replaces the last choice', () async {
    ReportFile file(String name) =>
        (name: name, mime: '', bytes: Uint8List(1), pages: null);
    final cubit = ExportCubit(_Files());
    final slow = Completer<ReportFile>();
    final first = cubit.prepare(() => slow.future);
    await cubit.prepare(() async => file('new'));
    slow.complete(file('old'));
    await first;
    expect(cubit.state.file!.name, 'new');
    // Fresher data that arrives while the dialog is open keeps the outcome.
    final files = _Files()..waiting = Completer();
    final other = ExportCubit(files);
    await other.prepare(() async => file('a'));
    final saving = other.save();
    unawaited(other.save());
    await other.prepare(() async => file('b'), refresh: true);
    expect(other.state.saving, isTrue);
    files.waiting!.complete();
    await saving;
    expect(files.saved.single.name, 'a');
    expect((other.state.file!.name, other.state.saved), ('b', true));
    await other.prepare(() async => file('c'));
    expect(other.state.saved, isNull);
    await cubit.close();
    await other.close();
  });

  testWidgets('D70 shows the month and keeps remarks away from the preview', (
    tester,
  ) async {
    final reports = _Reports();
    await _start(tester, Role.teacher, reports: reports);
    await openReport(tester);
    expect(reports.read, ['a']);
    expect(find.text('2 sa 50 dk'), findsOneWidget);
    expect(find.text('2 ders · 2 konu'), findsOneWidget);
    expect(find.text('Sonraki hedef: Türev tekrarı'), findsOneWidget);
    expect(find.text('%66 ödev tamamlama'), findsOneWidget);
    expect(find.text('2 / 3 ödev · Geçen ay %100'), findsOneWidget);
    expect(find.text('100 soru · %81 doğru · Geçen ay %50'), findsOneWidget);
    expect(
      find.text('4 soru · %75 doğru · Geçen ay kayıt yok'),
      findsOneWidget,
    );

    await press(tester, find.text('2 ders · 2 konu'));
    expect(find.textContaining('Gizli değerlendirme'), findsOneWidget);
    await press(tester, find.text('Rapora dön'));
    await press(tester, find.text('Veli raporu'));
    expect(find.textContaining('Veliye not'), findsOneWidget);
    expect(find.textContaining('Gizli'), findsNothing);
    expect(find.textContaining('Türev tekrarı'), findsNothing);
    expect(find.textContaining('2 sa'), findsNothing);
    await press(tester, find.byTooltip('Geri dön'));
    await press(tester, find.byIcon(Icons.chevron_left));
    expect(find.text('Kasım 2026'), findsWidgets);
    expect(find.text('1 ders · 1 konu'), findsOneWidget);
    await press(tester, find.byTooltip('Geri dön'));
    expect(find.text('Öğrencilerim'), findsWidgets);
  });

  testWidgets('without a student account focus is explained, not zero', (
    tester,
  ) async {
    await _start(tester, Role.teacher, reports: _Reports(full(linked: false)));
    await openReport(tester);
    expect(
      find.textContaining('kendi hesabıyla bağlandığında'),
      findsOneWidget,
    );
    expect(find.text('0 dk'), findsNothing);
  });

  testWidgets('D78 saves the chosen file and reports each outcome', (
    tester,
  ) async {
    final files = _Files(), finance = _Finance();
    await _start(tester, Role.teacher, files: files, finance: finance);
    await openReport(tester);
    await press(tester, find.text('PDF hazırla'));
    expect(find.text('Rapor hazır'), findsOneWidget);
    expect(
      find.textContaining('Isik-Ozturk-2026-12.pdf · 1 sayfa'),
      findsOneWidget,
    );
    files.cancel = true;
    await press(tester, find.text('Dosyalarıma kaydet'));
    expect(find.text('Dosya kaydedildi.'), findsNothing);
    files
      ..cancel = false
      ..broken = true;
    await press(tester, find.text('Dosyalarıma kaydet'));
    expect(find.textContaining('kaydedilemedi'), findsOneWidget);
    files.broken = false;
    await press(tester, find.text('Dosyalarıma kaydet'));
    expect(find.text('Dosya kaydedildi.'), findsOneWidget);
    await press(tester, find.text('PDF belgesi'));
    expect(find.text('Dosya kaydedildi.'), findsOneWidget);

    finance.error = Failure.offline;
    await press(tester, find.text('Excel çalışma kitabı'));
    expect(find.text('Dosya kaydedildi.'), findsNothing);
    finance.error = null;
    await press(tester, find.text('Yeniden dene'));
    await press(tester, find.text('Dosyalarıma kaydet'));
    expect(finance.reads, 2);
    await press(tester, find.text('Excel çalışma kitabı'));
    expect(finance.reads, 2);
    expect(find.text('Dosya kaydedildi.'), findsOneWidget);
    // After a failure the same choice tries again.
    await press(tester, find.text('PDF belgesi'));
    finance.error = Failure.offline;
    await press(tester, find.text('Excel çalışma kitabı'));
    finance.error = null;
    await press(tester, find.text('Excel çalışma kitabı'));
    expect(finance.reads, 4);
    expect(find.text('Yeniden dene'), findsNothing);
    expect(files.saved.map((f) => f.name), [
      'Isik-Ozturk-2026-12.pdf',
      'Isik-Ozturk-odemeler.xlsx',
    ]);
  });

  testWidgets('D80 gives the guardian the week on screen as PDF only', (
    tester,
  ) async {
    final files = _Files(), learning = _Learning();
    await _start(tester, Role.guardian, files: files, learning: learning);
    await openWeek(tester);
    expect(find.text('Haftalık özet'), findsOneWidget);
    expect(find.text('21 – 27 Ara 2026'), findsOneWidget);
    expect(find.text('Isik-Ozturk-2026-12-21.pdf'), findsOneWidget);
    expect(find.textContaining('Excel'), findsNothing);
    await press(tester, find.text('Dosyalarıma kaydet'));
    expect(files.saved.single.pages, 1);
    expect(find.text('Dosya kaydedildi.'), findsOneWidget);

    // Returning from the save dialog reads the child again.
    final reads = learning.reads;
    learning.value = sample();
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
    await settle(tester);
    expect(learning.reads, greaterThan(reads));
    expect(find.text('Dosya kaydedildi.'), findsOneWidget);
    expect(find.text('Isik-Ozturk-2026-12-21.pdf'), findsOneWidget);
    await press(tester, find.byTooltip('Geri dön'));
    expect(find.text('Haftalık rapor'), findsWidgets);
  });

  testWidgets('a student is offered no report file', (tester) async {
    await _start(tester, Role.student);
    await press(tester, find.byIcon(Icons.insights_outlined));
    expect(find.text('Gelişimim'), findsWidgets);
    expect(find.text('PDF hazırla'), findsNothing);
  });

  for (final brightness in Brightness.values) {
    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      testWidgets('reports fit $size at $scale in ${brightness.name}', (
        tester,
      ) async {
        await _start(
          tester,
          Role.teacher,
          size: size,
          scale: scale,
          brightness: brightness,
        );
        await openReport(tester);
        for (final tile in ['2 ders · 2 konu', '%66 ödev tamamlama']) {
          await press(tester, find.text(tile));
          await press(tester, find.text('Rapora dön'));
        }
        await press(tester, find.text('Veli raporu'));
        await press(tester, find.text('PDF hazırla'));
        await press(tester, find.text('Excel çalışma kitabı'));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await _start(
          tester,
          Role.guardian,
          size: size,
          scale: scale,
          brightness: brightness,
        );
        await openWeek(tester);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
