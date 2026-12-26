import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/design_system/account_widgets.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

class VerificationSessions extends FakeSessions {
  @override
  Future<void> verify(String code, String password) async {
    if (password != 'matching-password') throw Failure.code;
  }
}

class LoginSessions extends FakeSessions {
  @override
  Future<void> login(String email, String password) async {
    if (password != 'correct-password') throw Failure.credentials;
    await super.login(email, password);
  }
}

Future<void> showApp(
  WidgetTester tester,
  FakeSessions repo, {
  FakeInvitations? invitations,
  bool small = false,
  Brightness mode = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = small
      ? const Size(320, 568)
      : const Size(390, 844);
  tester.platformDispatcher.platformBrightnessTestValue = mode;
  tester.platformDispatcher.textScaleFactorTestValue = small ? 2 : 1;
  addTearDown(() {
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await tester.pumpWidget(
    DersDefteriApp(
      invitations: invitations ?? FakeInvitations(),
      repository: FakeDashboardRepository(),
      day: DateTime(2026, 12, 21),
      students: FakeStudents(),
      sessions: repo,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String label) async {
  await tester.pumpAndSettle();
  final target = find.text(label, skipOffstage: false).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void expectLoginNotice(WidgetTester tester, String message) {
  final notice = find.text(message);
  expect(notice, findsOneWidget);
  expect(
    tester.getBottomLeft(notice).dy,
    lessThan(tester.getTopLeft(find.text('Kaydol')).dy),
  );
  expect(
    tester.getBottomLeft(find.text('Hesap bilgileri')).dy,
    lessThan(tester.getTopLeft(find.byType(TextFormField).first).dy),
  );
}

void expectCheckedChip(String label) {
  final check = find.byIcon(Icons.check_rounded);
  expect(check, findsOneWidget);
  expect(
    find.descendant(
      of: find.widgetWithText(AccountChip, label),
      matching: check,
    ),
    findsOneWidget,
  );
}

void main() {
  setUpAll(loadAppFonts);
  for (final mode in Brightness.values) {
    for (final small in [false, true]) {
      testWidgets('three roles and invite $mode small=$small', (tester) async {
        final account = Account('demo@example.test', [
          const Membership('a', 'Matematik', [Role.teacher]),
          const Membership('b', 'Fizik', [Role.student]),
          const Membership('c', 'İngilizce', [Role.guardian]),
          if (small)
            for (var i = 1; i <= 5; i++)
              Membership('extra$i', 'Ek çalışma alanı $i', [Role.student]),
        ], null);
        tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
        addTearDown(tester.view.resetPadding);
        await showApp(tester, FakeSessions(account), mode: mode, small: small);
        final invite = find.widgetWithText(FilledButton, 'Davet kodu kullan');
        final viewport = tester.getRect(find.byType(CustomScrollView));
        if (small) {
          expect(invite.hitTestable(), findsNothing);
          await tester.scrollUntilVisible(invite, 300);
          await tester.pumpAndSettle();
        }
        expect(
          tester.getRect(invite).bottom,
          lessThanOrEqualTo(viewport.bottom),
        );
        await tester.tap(invite);
        await tester.pumpAndSettle();
        expect(find.text('Davetle katıl'), findsOneWidget);
      });

      testWidgets('active login and register tab $mode small=$small', (
        tester,
      ) async {
        await showApp(tester, FakeSessions(), mode: mode, small: small);
        await tap(tester, 'Zaten üyeyim');
        expectCheckedChip('Giriş yap');
        await tap(tester, 'Kaydol');
        expectCheckedChip('Kaydol');
      });

      testWidgets('active theme choice $mode small=$small', (tester) async {
        const student = Account(
          'demo@example.test',
          [
            Membership('a', 'Fizik', [Role.student]),
          ],
          (membershipId: 'a', role: Role.student),
        );
        await showApp(tester, FakeSessions(student), mode: mode, small: small);
        expectCheckedChip('Sistem');
        List<Size> chipSizes() => find
            .byType(AccountChip)
            .evaluate()
            .map((element) => element.size!)
            .toList();
        final initialSizes = chipSizes();
        for (final choice in ['Koyu', 'Açık', 'Sistem']) {
          await tap(tester, choice);
          expectCheckedChip(choice);
          expect(chipSizes(), initialSizes);
        }
      });

      testWidgets(
        'welcome, invite, login, create and logout $mode small=$small',
        (tester) async {
          final repo = FakeSessions();
          await showApp(tester, repo, mode: mode, small: small);
          expect(find.text('Merhaba, Deniz'), findsNothing);
          await tap(tester, 'Davet kodum var');
          expect(find.byType(TextFormField), findsNothing);
          await tap(tester, 'Geri dön');
          expect(repo.value, isNull);
          await tap(tester, 'Zaten üyeyim');
          await tester.enterText(
            find.byType(TextFormField).first,
            'a@example.test',
          );
          await tester.enterText(
            find.byType(TextFormField).last,
            'synthetic-password',
          );
          await tap(tester, 'Giriş yap');
          await tap(tester, 'Öğretmen alanı aç');
          await tester.enterText(find.byType(TextFormField), 'Fen');
          await tap(tester, 'Alan oluştur');
          expect(repo.calls, 1);
          await tester.tap(find.byTooltip('Hesabım'));
          await tester.pumpAndSettle();
          expect(find.text('Öğretmen · Fen'), findsOneWidget);
          await tap(tester, 'Çıkış yap');
          expect(find.text('Hoş geldin!'), findsOneWidget);
          expect(repo.value, isNull);
        },
      );
    }
  }
  testWidgets(
    'teacher switches to guardian without retaining dashboard history',
    (tester) async {
      final repo = FakeSessions(
        const Account('a@example.test', [
          Membership('a', 'Alan A', [Role.teacher]),
          Membership('b', 'Alan B', [Role.guardian]),
        ], null),
      );
      await showApp(tester, repo);
      await tap(tester, 'Öğretmen');
      await tester.tap(find.byTooltip('Hesabım'));
      await tester.pumpAndSettle();
      await tap(tester, 'Rol veya alan değiştir');
      await tap(tester, 'Veli');
      expect(find.text('Veli · Alan B'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Örnek program'), findsNothing);
    },
  );

  for (final mode in Brightness.values) {
    testWidgets('verification via existing code at 200% with keyboard $mode', (
      tester,
    ) async {
      await showApp(tester, FakeSessions(), small: true, mode: mode);
      await tap(tester, 'Yeni hesap oluştur');
      await tap(tester, 'Doğrulama kodum var');
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
        isTrue,
      );
      await tester.enterText(find.byType(TextFormField).first, 'a' * 32);
      await tester.enterText(
        find.byType(TextFormField).last,
        'synthetic-password',
      );
      await tap(tester, 'Doğrula');
      expectLoginNotice(tester, 'E-posta doğrulandı. Giriş yapabilirsin.');
      expect(find.text('Şifremi unuttum'), findsOneWidget);
    });
  }

  testWidgets('a wrong password opens nothing and permits retry', (
    tester,
  ) async {
    const refusal = 'E-posta veya şifre hatalı ya da hesap doğrulanmadı.';
    final repo = LoginSessions();
    await showApp(tester, repo);
    await tap(tester, 'Zaten üyeyim');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'teacher@example.test');
    await tester.enterText(fields.last, 'another-password');
    await tap(tester, 'Giriş yap');
    expect(find.text(refusal), findsOneWidget);
    expect(repo.value, isNull);
    expect(find.text('Öğretmen alanı aç'), findsNothing);
    tester.binding.focusedEditable = null;
    await tester.enterText(fields.last, 'correct-password');
    await tap(tester, 'Giriş yap');
    expect(find.text(refusal), findsNothing);
    expect(find.text('Öğretmen alanı aç'), findsOneWidget);
  });

  testWidgets('verification mismatch mentions both fields and permits retry', (
    tester,
  ) async {
    await showApp(tester, VerificationSessions());
    await tap(tester, 'Yeni hesap oluştur');
    await tap(tester, 'Doğrulama kodum var');
    await tester.enterText(find.byType(TextFormField).first, 'a' * 32);
    await tester.enterText(find.byType(TextFormField).last, 'other-password');
    await tap(tester, 'Doğrula');
    expect(
      find.text(
        'Kodu ve kayıt şifreni kontrol et. Kodun süresi dolmuş olabilir.',
      ),
      findsOneWidget,
    );
    expect(find.text('Kod geçersiz veya süresi dolmuş.'), findsNothing);
    await tester.enterText(
      find.byType(TextFormField).last,
      'matching-password',
    );
    await tap(tester, 'Doğrula');
    expectLoginNotice(tester, 'E-posta doğrulandı. Giriş yapabilirsin.');
    await tap(tester, 'Kaydol');
    expect(find.text('E-posta doğrulandı. Giriş yapabilirsin.'), findsNothing);
  });

  testWidgets('register, verify and recover password', (tester) async {
    await showApp(tester, FakeSessions());
    await tap(tester, 'Yeni hesap oluştur');
    await tester.enterText(find.byType(TextFormField).first, 'a@example.test');
    await tester.enterText(
      find.byType(TextFormField).last,
      'synthetic-password',
    );
    await tap(tester, 'Kaydol');
    expect(find.text('Kayıtta belirlediğin şifre'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).last)
          .controller!
          .text,
      isEmpty,
    );
    await tester.enterText(find.byType(TextFormField).first, 'a' * 32);
    await tap(tester, 'Doğrula');
    expect(find.text('E-postanı doğrula'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).last,
      'synthetic-password',
    );
    await tap(tester, 'Doğrula');
    await tap(tester, 'Şifremi unuttum');
    await tester.enterText(find.byType(TextFormField), 'a@example.test');
    await tap(tester, 'Yenileme kodu iste');
    await tester.enterText(find.byType(TextFormField).first, 'b' * 32);
    await tester.enterText(
      find.byType(TextFormField).last,
      'synthetic-password',
    );
    await tap(tester, 'Şifreyi yenile');
    expectLoginNotice(tester, 'Şifren yenilendi. Tekrar giriş yap.');
  });
}
