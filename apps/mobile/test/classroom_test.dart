import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/classroom/domain/classroom.dart';
import 'package:student_tracker/features/classroom/data/classroom_api.dart';
import 'package:student_tracker/features/classroom/presentation/classroom_bloc.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/students/domain/student_repository.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

const students = {
  'a': Student('a', 'Ada Test', 'Fen'),
  'b': Student('b', 'Ece Test', 'Fen'),
};

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'test';
  @override
  Future<void> save(String? value) async {}
}

class _Repo implements ClassroomRepository {
  final writes = <String>[];
  final images = <(String, int)>[];
  bool fail = false;
  bool loadFail = false;
  Failure? saveError;
  int loads = 0;
  final extraAssignments = <Assignment>[];
  Map<String, Object>? fields;
  String? id;
  @override
  Future<Classroom> load() async {
    loads++;
    if (loadFail) throw Failure.offline;
    return Classroom(
      students,
      [
        (
          info: (id: 'g', name: 'Fen grubu', subject: 'Fen', version: 2),
          members: {'a', 'b'},
        ),
      ],
      [
        for (final kind in ['template', 'resource', 'file'])
          (
            id: kind,
            title: 'Başlık $kind',
            type: 'exam',
            text: 'Alıştırma',
            url: 'https://example.test',
            studentId: kind == 'file' ? 'a' : null,
            kind: kind,
            hasImage: false,
          ),
      ],
      [
        (
          title: 'Deneme',
          text: 'Örnek',
          type: 'exam',
          group: 'Fen grubu',
          sourceId: null,
          due: DateTime(2026, 12, 23),
          recipients: [
            for (final id in students.keys)
              (
                id: 'r$id',
                studentId: id,
                version: 1,
                status: id == 'a' ? WorkStatus.submitted : WorkStatus.assigned,
                late: true,
                history: <WorkEntry>[],
              ),
          ],
        ),
        ...extraAssignments,
      ],
    );
  }

  @override
  Future<String> image(String id) async => '';
  @override
  Future<String> handInImage(String recipientId, int version) async {
    images.add((recipientId, version));
    return '';
  }

  @override
  Future<void> save(
    ClassroomAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  ) async {
    this.id = id;
    this.fields = fields;
    writes.add(key);
    if (saveError != null) throw saveError!;
    if (fail) throw Failure.offline;
  }
}

void main() {
  setUpAll(loadAppFonts);
  test(
    'Classroom API sends a versioned targeted hand-in and reads the roster',
    () async {
      final client = MockClient((req) async {
        expect(req.headers['authorization'], 'Bearer test');
        if (req.method == 'POST') {
          expect(req.url.path, '/classroom/recipients/ra');
          expect(jsonDecode(req.body), {
            'key': 'key',
            'status': 'submitted',
            'version': 1,
          });
          return http.Response('{}', 201);
        }
        return http.Response(
          jsonEncode({
            'students': [
              {'id': 'a', 'fullName': 'Ada', 'subject': 'Fen'},
            ],
            'groups': [
              {
                'id': 'g',
                'name': 'Test',
                'subject': 'Fen',
                'version': 1,
                'members': [
                  {'studentId': 'a'},
                ],
              },
            ],
            'materials': [],
            'assignments': [],
          }),
          200,
        );
      });
      final api = ClassroomApi(
        SessionApi(Uri.parse('https://example.test'), client, _Store()),
      );
      expect((await api.load()).groups.single.members, {'a'});
      await api.save(ClassroomAction.recipients, 'ra', {
        'status': 'submitted',
        'version': 1,
      }, 'key');
    },
  );
  test('an offline save reuses the key after retry', () async {
    final repo = _Repo()..fail = true;
    final bloc = ClassroomBloc(repo);
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s.board != null);
    bloc.add(SaveRecord(ClassroomAction.groups, {'name': 'A'}));
    final error = await bloc.stream.firstWhere((s) => s.failure != null);
    expect(error.failure, Failure.offline);
    repo.fail = false;
    bloc.add(SaveRecord(ClassroomAction.groups, {'name': 'A'}));
    await bloc.stream.firstWhere((s) => s.saved);
    expect(repo.writes.length, 2);
    expect(repo.writes.first, repo.writes.last);
  });
  for (final mode in Brightness.values) {
    for (final small in [false, true]) {
      testWidgets('D14–15 and D29–34 $mode small=$small', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = small
            ? const Size(320, 568)
            : const Size(390, 844);
        tester.platformDispatcher.platformBrightnessTestValue = mode;
        tester.platformDispatcher.textScaleFactorTestValue = small ? 2 : 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
          tester.platformDispatcher.clearPlatformBrightnessTestValue();
        });
        final repo = _Repo();
        await tester.pumpWidget(
          DersDefteriApp(
            repository: FakeDashboardRepository(),
            sessions: FakeSessions(FakeSessions.teacher),
            invitations: FakeInvitations(),
            students: FakeStudents()..records.addAll(students.values),
            day: DateTime.now(),
            classroom: repo,
          ),
        );
        await tester.pumpAndSettle();
        Future<void> tap(Finder target) async {
          await tester.pumpAndSettle();
          await Scrollable.ensureVisible(
            tester.element(target.last),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(target.last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        Future<void> press(String text) => tap(find.text(text));
        Future<void> back() => tap(find.byTooltip('Geri dön'));
        await tap(find.byIcon(Icons.people_outline_rounded));
        await press('Gruplar ve ödevler');
        await press('Yeni grup');
        await tester.enterText(
          find.byType(TextFormField).first,
          'Deneme grubu',
        );
        await tester.enterText(find.byType(TextFormField).last, 'Fen');
        await press('Ada Test');
        await press('Ece Test');
        await press('Kaydet');
        expect(repo.fields!['students'], ['a', 'b']);
        await press('Şablonlar');
        await press('Ödevde kullan');
        await press('Fen grubu');
        await press('Ödev ata');
        expect(repo.fields!['groupVersion'], 2);
        expect(repo.fields!['materialId'], 'template');
        expect(repo.fields!['title'], 'Başlık template');
        await press('Deneme');
        await press('Elden teslim al');
        expect(repo.id, 'rb');
        await tap(find.text('Deneme').first);
        await tester.enterText(find.byType(TextFormField).first, '7');
        await press('Düzeltme iste');
        expect(repo.id, 'ra');
        expect(repo.fields!['correct'], 7);
        await press('Kütüphane');
        expect(find.text('Başlık file'), findsNothing);
        await press('Kaynak ekle');
        await tester.enterText(find.byType(TextFormField).first, 'Test');
        await tester.pumpAndSettle();
        await press('Kaydet');
        expect(repo.fields!['kind'], 'resource');
        await back();
        await press('Ada Test');
        await press('Öğrenci dosyası');
        expect(find.text('Başlık file'), findsOneWidget);
        expect(find.text('Deneme'), findsOneWidget);
        await press('Özel kayıt ekle');
        await tester.enterText(find.byType(TextFormField).first, 'Özel');
        await tester.pumpAndSettle();
        await press('Kaydet');
        expect(repo.fields!['studentId'], 'a');
      });
    }
  }

  test('M1 dismissing an uncertain offline save reloads the board', () async {
    final repo = _Repo();
    final bloc = ClassroomBloc(repo);
    await bloc.stream.firstWhere((s) => !s.busy && s.board != null);
    final loadsBefore = repo.loads;
    repo.fail = true;
    // Simulate server persisting assignment before response is lost.
    repo.extraAssignments.add((
      title: 'Kaydedilen ödev',
      text: 'Test',
      type: 'exam',
      group: 'Fen grubu',
      sourceId: null,
      due: DateTime(2026, 12, 24),
      recipients: const [],
    ));
    bloc.add(
      SaveRecord(ClassroomAction.assignments, {'title': 'Kaydedilen ödev'}),
    );
    await bloc.stream.firstWhere(
      (s) => !s.busy && s.failure == Failure.offline,
    );
    repo.fail = false;
    bloc.add(DismissResult());
    final refreshed = await bloc.stream.firstWhere(
      (s) => !s.busy && s.failure == null,
    );
    expect(repo.loads, loadsBefore + 1);
    expect(
      refreshed.board!.assignments.any((a) => a.title == 'Kaydedilen ödev'),
      isTrue,
    );
    await bloc.close();
  });

  test('ClassroomBloc handles conflict, expired session, and failed reload after save', () async {
    final repo = _Repo();
    final bloc = ClassroomBloc(repo);
    await bloc.stream.firstWhere((s) => !s.busy && s.board != null);

    repo.saveError = Failure.conflict;
    bloc.add(SaveRecord(ClassroomAction.groups, {'name': 'G'}));
    final conflict = await bloc.stream.firstWhere(
      (s) => !s.busy && s.failure == Failure.conflict,
    );
    expect(conflict.retry, isA<LoadClassroom>());

    repo.saveError = Failure.expired;
    bloc.add(SaveRecord(ClassroomAction.groups, {'name': 'G'}));
    final expired = await bloc.stream.firstWhere(
      (s) => !s.busy && s.failure == Failure.expired,
    );
    expect(expired.board, isNull);

    // Save succeeds, then subsequent reload fails -> board cleared, retry is LoadClassroom(saved: true)
    repo.saveError = null;
    repo.loadFail = true;
    bloc.add(SaveRecord(ClassroomAction.assignments, {'title': 'Yeni'}));
    final reloadFailed = await bloc.stream.firstWhere(
      (s) => !s.busy && s.failure == Failure.offline,
    );
    expect(reloadFailed.board, isNull);
    expect(reloadFailed.retry, isA<LoadClassroom>());
    await bloc.close();
  });

  group('M1 after a save and the following reload both lose connection', () {
    const work = {'title': 'Ödev'};
    Future<(_Repo, ClassroomBloc)> lost() async {
      final repo = _Repo();
      final bloc = ClassroomBloc(repo);
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => !s.busy && s.board != null);
      repo
        ..fail = true
        ..loadFail = true;
      bloc.add(SaveRecord(ClassroomAction.assignments, work));
      await bloc.stream.firstWhere((s) => s.failure != null);
      bloc.add(DismissResult());
      await bloc.stream.firstWhere((s) => s.failure != null);
      return (repo, bloc);
    }

    test('opening a form reloads the list again', () async {
      final (repo, bloc) = await lost();
      repo.loadFail = false;
      final loads = repo.loads;
      bloc.add(DismissResult());
      final state = await bloc.stream.firstWhere((s) => !s.busy);
      expect(state.failure, isNull);
      expect(repo.loads, loads + 1);
    });

    test('the same assignment reuses its key', () async {
      final (repo, bloc) = await lost();
      repo
        ..fail = false
        ..loadFail = false;
      bloc.add(SaveRecord(ClassroomAction.assignments, work));
      await bloc.stream.firstWhere((s) => s.saved);
      expect(repo.writes, hasLength(2));
      expect(repo.writes.toSet(), hasLength(1));
    });

    test('edited content is not saved before the list is shown', () async {
      final (repo, bloc) = await lost();
      const edited = {'title': 'Ödev 2'};
      bloc.add(SaveRecord(ClassroomAction.assignments, edited));
      final offline = await bloc.stream.firstWhere((s) => !s.busy);
      expect(offline.failure, Failure.offline);
      expect(repo.writes, hasLength(1));
      repo
        ..fail = false
        ..loadFail = false;
      bloc.add(SaveRecord(ClassroomAction.assignments, edited));
      final checked = await bloc.stream.firstWhere((s) => !s.busy);
      expect(checked.recheck, isTrue);
      expect(repo.writes, hasLength(1));
      bloc.add(SaveRecord(ClassroomAction.assignments, edited));
      await bloc.stream.firstWhere((s) => s.saved);
      expect(repo.writes.toSet(), hasLength(2));
    });
  });

  testWidgets('DD08 teacher sees the note and image a student sent', (
    tester,
  ) async {
    final repo = _Repo();
    repo.extraAssignments.add((
      title: 'Uygulama teslimi',
      text: '',
      type: 'photo',
      group: null,
      sourceId: null,
      due: DateTime(2027),
      recipients: [
        (
          id: 'app',
          studentId: 'a',
          version: 1,
          status: WorkStatus.submitted,
          late: false,
          history: [
            (
              version: 1,
              status: WorkStatus.submitted,
              date: DateTime(2026, 12, 23),
              feedback: '',
              correct: null,
              wrong: null,
              blank: null,
              fromStudent: true,
              text: 'İkinci soruda takıldım',
              hasImage: true,
            ),
          ],
        ),
      ],
    ));
    await tester.pumpWidget(
      DersDefteriApp(
        repository: FakeDashboardRepository(),
        sessions: FakeSessions(FakeSessions.teacher),
        invitations: FakeInvitations(),
        students: FakeStudents()..records.addAll(students.values),
        day: DateTime.now(),
        classroom: repo,
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target.first);
      await tester.pumpAndSettle();
      await tester.tap(target.first);
      await tester.pumpAndSettle();
    }

    await tap(find.byIcon(Icons.people_outline_rounded));
    await tap(find.text('Gruplar ve ödevler'));
    await tap(find.text('Ödev takibi'));
    await tap(find.text('Uygulama teslimi'));
    expect(find.textContaining('Uygulamadan'), findsOneWidget);
    expect(find.textContaining('İkinci soruda takıldım'), findsOneWidget);
    await tap(find.text('Görseli aç'));
    expect(repo.images, [('app', 1)]);
  });
}
