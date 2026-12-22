import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/session_cubit.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/invitations/domain/invitation_repository.dart';
import 'package:student_tracker/features/invitations/presentation/invitations_cubit.dart';
import 'package:student_tracker/features/invitations/presentation/join_cubit.dart';
import 'package:student_tracker/features/students/domain/student_repository.dart';

import 'account_widget_test.dart' show showApp, tap;
import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'students_test.dart' show openDirectory, press;
import 'test_fonts.dart';

class _Delayed extends FakeInvitations {
  final response = Completer<Preview>();
  String? confirmed;
  @override
  Future<Preview> preview(String code) {
    previews++;
    return response.future;
  }

  @override
  Future<void> accept(String code) async {
    confirmed = code;
    accepts++;
    throw Failure.notFound;
  }
}

class _Offline extends FakeInvitations {
  bool previewOffline = true;
  @override
  Future<Preview> preview(String code) async {
    if (previewOffline) throw Failure.offline;
    return super.preview(code);
  }

  @override
  Future<void> accept(String code) async {
    accepts++;
    throw Failure.offline;
  }
}

class _LostResponse extends FakeInvitations {
  _LostResponse(this.sessions, [this.failure = Failure.offline]);
  final Failure failure;
  final FakeSessions sessions;

  @override
  Future<void> accept(String code) async {
    accepts++;
    sessions.value = const Account(
      'guardian@example.test',
      [
        Membership('b', 'Örnek alan', [Role.guardian]),
      ],
      (membershipId: 'b', role: Role.guardian),
      links: [(fullName: 'Örnek Işık', subject: 'Geometri')],
    );
    throw failure;
  }
}

class _Rejected extends FakeInvitations {
  _Rejected([this.failure = Failure.forbidden]);
  final Failure failure;

  @override
  Future<Issued> create(
    String studentId,
    InviteRole role,
    String email,
  ) async => throw failure;

  @override
  Future<void> revoke(String studentId, Invitation item) async {
    entries.clear();
    throw Failure.notFound;
  }
}

class _Resuming extends FakeSessions {
  _Resuming(super.value);
  Completer<Account?>? pending;

  @override
  Future<Account?> restore() => pending?.future ?? super.restore();
}

void main() {
  setUpAll(loadAppFonts);
  const visitor = Account('guardian@example.test', [], null);
  const membership = Membership('b', 'Örnek alan', [Role.guardian]);
  const student = Student('abc', 'Örnek Işık', 'Geometri', grade: '11. sınıf');
  test('preview validates and confirms only the original code once, stale code requires a new preview', () async {
    final api = _Delayed();
    final flow = JoinCubit(api);
    addTearDown(flow.close);
    await flow.submit('0000');
    expect(flow.state.error, Failure.invalid);
    expect(api.previews, 0);
    final first = flow.submit('abcd-2345 efgh-6789');
    await flow.submit(FakeInvitations.code);
    expect(api.previews, 1);
    api.response.complete((workspace: 'Örnek alan', role: InviteRole.guardian));
    await first;
    expect(flow.state.preview?.role, InviteRole.guardian);
    expect(api.accepts, 0);
    await Future.wait([flow.submit('other'), flow.submit('other')]);
    expect(api.accepts, 1);
    expect(api.confirmed, FakeInvitations.code);
    expect(flow.state.preview, isNull);
    expect(flow.state.error, Failure.notFound);
  });

  test(
    'discard late preview and duplicate issuance, never retain code on reload',
    () async {
      final api = _Delayed();
      final flow = JoinCubit(api);
      final pending = flow.submit(FakeInvitations.code);
      await flow.close();
      api.response.complete((workspace: 'Test', role: InviteRole.student));
      await pending;
      expect(flow.state.preview, isNull);
      final teacher = InvitationsCubit(api, 'a');
      addTearDown(teacher.close);
      await Future.wait([
        for (var i = 0; i < 2; i++)
          teacher.issue(InviteRole.student, visitor.email),
      ]);
      expect(api.creates, 1);
      expect(teacher.state.issued, isNotNull);
      await teacher.load();
      expect(teacher.state.issued, isNull);
      await teacher.revoke(teacher.state.items.single);
      expect(teacher.state.items, isEmpty);
    },
  );

  test('invitation login returns to D08, multiple contexts require explicit choice', () async {
    final repo = FakeSessions();
    final flow = SessionCubit(repo);
    addTearDown(flow.close);
    await flow.start();
    flow.open(StepId.invite);
    flow.open(StepId.login);
    await flow.submit(email: visitor.email);
    expect(flow.state.step, StepId.invite);
    repo.value = Account(visitor.email, [
      ...FakeSessions.teacher.memberships,
      membership,
    ], FakeSessions.teacher.selected);
    await flow.afterJoin();
    expect(flow.state.step, StepId.choose);
    expect(flow.state.account!.current, FakeSessions.teacher.selected);
    expect(repo.calls, 0);
  });

  testWidgets(
    'D08 offline preview can retry, uncommitted acceptance grants nothing',
    (tester) async {
      final repo = FakeSessions(visitor);
      final api = _Offline();
      await showApp(
        tester,
        repo,
        invitations: api,
        small: true,
        mode: Brightness.dark,
      );
      await tap(tester, 'Davet kodu kullan');
      await tester.enterText(find.byType(TextField), FakeInvitations.code);
      await tap(tester, 'Kodu kontrol et');
      expect(find.textContaining('Sunucuya ulaşılamadı'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      api.previewOffline = false;
      await tap(tester, 'Kodu kontrol et');
      await tap(tester, 'Hesabımı bağla');
      await tap(tester, 'Bağlantıları yenile');
      expect(find.text('Henüz bağlı bir rolün yok.'), findsOneWidget);
      expect(repo.calls, 0);
      expect(api.accepts, 1);
      await tap(tester, 'Davet kodu kullan');
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    },
  );

  testWidgets(
    'D08 lost acceptance response refreshes D09 without resubmission',
    (tester) async {
      final sessions = FakeSessions(visitor);
      final invites = _LostResponse(sessions);
      await showApp(tester, sessions, invitations: invites);
      await tap(tester, 'Davet kodu kullan');
      await tester.enterText(find.byType(TextField), FakeInvitations.code);
      await tap(tester, 'Kodu kontrol et');
      await tap(tester, 'Hesabımı bağla');
      expect(
        find.textContaining('Bağlantının kurulup kurulmadığını'),
        findsOneWidget,
      );
      expect(find.text('Kodu kontrol et'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      await tap(tester, 'Bağlantıları yenile');
      expect(find.text('Hesabım'), findsOneWidget);
      expect(find.text('Örnek Işık'), findsOneWidget);
      expect(find.text('Geometri'), findsOneWidget);
      expect(invites.accepts, 1);
      expect(invites.previews, 1);
      sessions.value = visitor;
      await tap(tester, 'Bağlantıları yenile');
      expect(find.text('Örnek Işık'), findsNothing);
      expect(find.text('Henüz bağlı bir rolün yok.'), findsOneWidget);
    },
  );

  for (final (failure, systemBack) in [
    (Failure.unavailable, false),
    (Failure.offline, true),
  ]) {
    testWidgets('D08 back refreshes after $failure, system=$systemBack', (
      tester,
    ) async {
      final sessions = FakeSessions(visitor);
      final invites = _LostResponse(sessions, failure);
      await showApp(tester, sessions, invitations: invites);
      await tap(tester, 'Davet kodu kullan');
      await tester.enterText(find.byType(TextField), FakeInvitations.code);
      await tap(tester, 'Kodu kontrol et');
      await tap(tester, 'Hesabımı bağla');
      expect(find.text('Bağlantıları yenile'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      if (systemBack) {
        await tester.binding.handlePopRoute();
      } else {
        await tester.tap(find.byTooltip('Geri dön'));
      }
      await tester.pumpAndSettle();
      expect(find.text('Örnek Işık'), findsOneWidget);
      expect(invites.accepts, 1);
      expect(invites.previews, 1);
    });
  }

  testWidgets('D08 normal system back still returns without accepting', (
    tester,
  ) async {
    final invites = FakeInvitations();
    await showApp(tester, FakeSessions(visitor), invitations: invites);
    await tap(tester, 'Davet kodu kullan');
    await tester.enterText(find.byType(TextField), FakeInvitations.code);
    await tap(tester, 'Kodu kontrol et');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Henüz bağlı bir rolün yok.'), findsOneWidget);
    expect(invites.accepts, 0);
  });

  test('D08 acceptance during resume refreshes stale choices once', () async {
    final repo = _Resuming(visitor);
    final session = SessionCubit(repo);
    addTearDown(session.close);
    await session.start();
    session.open(StepId.invite);
    final stale = Completer<Account?>();
    repo.pending = stale;
    final resume = session.resume();
    await session.afterJoin();
    repo.pending = null;
    repo.value = const Account('guardian@example.test', [membership], null);
    stale.complete(visitor);
    await resume;
    expect(session.state.step, StepId.account);
    expect(session.state.account!.current?.role, Role.guardian);
    expect(repo.calls, 1);
  });

  testWidgets('D13 expired session removes the draft and returns to welcome', (
    tester,
  ) async {
    await openDirectory(
      tester,
      FakeStudents()..records.add(student),
      invitations: _Rejected(Failure.expired),
    );
    await press(tester, student.fullName);
    await press(tester, 'Davetler');
    await press(tester, 'Veli hesabı');
    await tester.enterText(find.byType(TextField), visitor.email);
    await tester.pumpAndSettle();
    await press(tester, 'Kod oluştur');
    expect(find.text('Hoş geldin!'), findsOneWidget);
    expect(find.text('Oturum sona erdi. Tekrar giriş yap.'), findsOneWidget);
    expect(find.text(visitor.email), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('D13 forbidden clears draft and shows a single explanation', (
    tester,
  ) async {
    final sessions = FakeSessions(FakeSessions.teacher);
    await openDirectory(
      tester,
      FakeStudents()..records.add(student),
      sessions: sessions,
      invitations: _Rejected(),
    );
    await press(tester, student.fullName);
    await press(tester, 'Davetler');
    await press(tester, 'Veli hesabı');
    await tester.enterText(find.byType(TextField), visitor.email);
    await tester.pumpAndSettle();
    sessions.value = const Account('teacher@example.test', [], null);
    await press(tester, 'Kod oluştur');
    expect(
      find.text('Bu alana erişilemiyor. Üyeliklerini yenile.'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text(visitor.email), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Henüz bağlı bir rolün yok.'), findsOneWidget);
  });

  testWidgets(
    'D13 back dismisses form and stale cancellation requires reload',
    (tester) async {
      final api = _Rejected()
        ..entries.add((
          id: 'i',
          role: InviteRole.guardian,
          email: visitor.email,
          linked: false,
          expiresAt: DateTime(2027),
        ));
      await openDirectory(
        tester,
        FakeStudents()..records.add(student),
        invitations: api,
      );
      await press(tester, student.fullName);
      await press(tester, 'Davetler');
      await press(tester, 'Öğrenci hesabı');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Davetler'), findsOneWidget);
      await press(tester, '${visitor.email} · Davet bekliyor');
      await press(tester, 'Daveti iptal et');
      expect(find.text('Daveti iptal et'), findsNothing);
      expect(find.textContaining('Bu kod kullanılamıyor'), findsNothing);
      expect(
        find.textContaining('Bağlantı bilgileri değişmiş olabilir'),
        findsOneWidget,
      );
      await press(tester, 'Bağlantıları yenile');
      expect(find.textContaining('Henüz bağlı hesap'), findsOneWidget);
    },
  );

  for (final mode in Brightness.values) {
    for (final small in [false, true]) {
      testWidgets('D08 preview and accept $mode small=$small', (tester) async {
        final sessions = FakeSessions(visitor);
        await showApp(tester, sessions, mode: mode, small: small);
        await tap(tester, 'Davet kodu kullan');
        await tester.enterText(find.byType(TextField), '123');
        await tap(tester, 'Kodu kontrol et');
        expect(find.textContaining('Bu kod kullanılamıyor'), findsOneWidget);
        await tester.enterText(find.byType(TextField), FakeInvitations.code);
        await tap(tester, 'Kodu kontrol et');
        expect(find.text('Örnek alan'), findsOneWidget);
        expect(find.text('Örnek Işık'), findsNothing);
        sessions.value = Account(visitor.email, const [membership], null);
        await tap(tester, 'Hesabımı bağla');
        expect(find.text('Hesabım'), findsOneWidget);
        expect(sessions.value!.current?.role, Role.guardian);
      });
      testWidgets('D13 issue and cancel $mode small=$small', (tester) async {
        await openDirectory(
          tester,
          FakeStudents()..records.add(student),
          mode: mode,
          small: small,
        );
        await press(tester, student.fullName);
        await press(tester, 'Davetler');
        await press(tester, 'Veli hesabı');
        await tester.enterText(find.byType(TextField), visitor.email);
        await tester.pumpAndSettle();
        await press(tester, 'Kod oluştur');
        expect(find.text('ABCD 2345 EFGH 6789'), findsOneWidget);
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = call.arguments['text'] as String;
            }
            return null;
          },
        );
        await press(tester, 'Kodu kopyala');
        expect(copied, FakeInvitations.code);
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await press(tester, 'Bağlantıları yenile');
        expect(find.text('ABCD 2345 EFGH 6789'), findsNothing);
        await press(tester, '${visitor.email} · Davet bekliyor');
        await press(tester, 'Vazgeç');
        await press(tester, '${visitor.email} · Davet bekliyor');
        await press(tester, 'Daveti iptal et');
        expect(find.textContaining('Henüz bağlı hesap'), findsOneWidget);
        await press(tester, 'Profile dön');
        expect(find.text('Öğrenci profili'), findsOneWidget);
      });
    }
  }
}
