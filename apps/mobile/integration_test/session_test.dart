import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('local API, workspace, student, secure restore and logout', (
    tester,
  ) async {
    const recipient = String.fromEnvironment('DD_RECIPIENT');
    const recipientPassword = String.fromEnvironment('DD_RECIPIENT_PASSWORD');
    const lessons = bool.fromEnvironment('DD_TEST_LESSONS');
    const studentInvite = bool.fromEnvironment('DD_STUDENT_INVITE');
    String? code;
    const email = String.fromEnvironment('DD_FIXTURE_EMAIL');
    const password = String.fromEnvironment('DD_FIXTURE_PASSWORD');
    expect(email.endsWith('@example.test'), isTrue);
    expect(password.isNotEmpty, isTrue);
    Future<void> waitFor(Finder target) async {
      for (var i = 0; i < 120 && target.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(target, findsWidgets);
      await tester.pumpAndSettle();
    }

    Future<void> tap(String text) async {
      final target = find.text(text, skipOffstage: false).last;
      await tester.pumpAndSettle();
      // Keyboard transitions can move the target after the initial scroll.
      FocusManager.instance.primaryFocus?.unfocus();
      for (var attempt = 0; attempt < 10; attempt++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        if (target.hitTestable().evaluate().isNotEmpty) break;
      }
      expect(target.hitTestable(), findsOneWidget);
      await tester.tap(target);
      await tester.pump();
    }

    Future<void> login(String address, String secret) async {
      await tap('Zaten üyeyim');
      await tester.enterText(find.byType(TextFormField).first, address);
      await tester.enterText(find.byType(TextFormField).last, secret);
      await tap('Giriş yap');
    }

    app.main();
    await waitFor(find.text('Hoş geldin!'));
    await login(email, password);
    await waitFor(find.text('Öğretmen alanı aç'));
    await tap('Öğretmen alanı aç');
    await tester.enterText(find.byType(TextFormField), 'Matematik');
    await tap('Alan oluştur');
    await waitFor(find.byTooltip('Hesabım'));
    await tester.tap(find.byIcon(Icons.people_outline_rounded).last);
    await waitFor(find.textContaining('Henüz öğrencin yok'));
    await tap('Yeni öğrenci');
    await waitFor(find.byType(TextFormField));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'Deneme Güneş');
    await tester.enterText(fields.at(1), 'Fizik');
    await tap('Öğrenciyi kaydet');
    await waitFor(find.text('Öğrenci profili'));
    await tap('Öğrencilerime dön');
    await waitFor(find.text('Deneme Güneş'));
    await tap('Yeni öğrenci');
    await waitFor(find.byType(TextFormField));
    await tester.enterText(fields.at(0), 'Örnek Işık');
    await tester.enterText(fields.at(1), 'Geometri');
    await tester.enterText(fields.at(3), 'Üçgenler');
    await tap('Öğrenciyi kaydet');
    await waitFor(find.text('Öğrenci profili'));
    await waitFor(find.text('Üçgenler'));
    await tester.pumpWidget(const SizedBox.shrink());
    app.main();
    await waitFor(find.byTooltip('Hesabım'));
    await tester.tap(find.byIcon(Icons.people_outline_rounded).last);
    await waitFor(find.text('Örnek Işık'));
    expect(find.text('Deneme Güneş'), findsOneWidget);
    expect(find.text('2 öğrenci'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'isik');
    await tester.pump(const Duration(milliseconds: 400));
    await waitFor(find.text('1 öğrenci'));
    expect(find.text('Deneme Güneş'), findsNothing);
    expect(find.text('Örnek Işık'), findsOneWidget);
    await tap('Örnek Işık');
    await waitFor(find.text('Üçgenler'));
    if (recipient.isNotEmpty) {
      expect(recipient.endsWith('@example.test'), isTrue);
      await tap('Davetler');
      await waitFor(find.textContaining('Henüz bağlı hesap'));
      await tap(studentInvite ? 'Öğrenci hesabı' : 'Veli hesabı');
      await waitFor(find.byType(TextField));
      await tester.enterText(find.byType(TextField), recipient);
      await tap('Kod oluştur');
      await waitFor(find.text('Tek kullanımlık kod'));
      code = tester
          .widget<Text>(
            find.textContaining(
              RegExp(r'^[A-HJ-NP-Z2-9]{4}( [A-HJ-NP-Z2-9]{4}){3}$'),
            ),
          )
          .data!;
      await tap('Profile dön');
      await waitFor(find.text('Üçgenler'));
    }
    await tap('Öğrencilerime dön');
    if (const bool.fromEnvironment('DD_TEST_CLASSROOM')) {
      await waitFor(find.text('Gruplar ve ödevler'));
      await tap('Gruplar ve ödevler');
      await waitFor(find.text('Yeni grup'));
      await tap('Yeni grup');
      await waitFor(fields);
      await tester.enterText(fields.first, 'Deneme sınıfı');
      await tester.enterText(fields.last, 'Fen');
      await tap('Deneme Güneş');
      await tap('Örnek Işık');
      await tap('Kaydet');
      await waitFor(find.text('Deneme sınıfı'));
      await tap('Yeni ders');
      await waitFor(find.text('Gruplarım'));
      await tap('Gruplarım');
      await waitFor(find.text('Deneme sınıfı'));
      await tap('Deneme sınıfı');
      await tap('Kaydet');
      await waitFor(find.text('Dersi başlat'));
      await tap('Dersi başlat');
      await waitFor(find.text('Yoklama'));
      await tap('Yoklama');
      await waitFor(find.text('Katılmadı'));
      await tap('Katılmadı');
      await tap('Ödev ata');
      await waitFor(find.byKey(const ValueKey('Başlık')));
      await tester.enterText(
        find.byKey(const ValueKey('Başlık')),
        'Deneme ödevi',
      );
      await tap('Dersi tamamla');
      await waitFor(find.text('Ders özeti'));
      expect(find.textContaining(' · Katılmadı'), findsOneWidget);
      expect(find.textContaining(' · Katıldı'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await waitFor(find.byIcon(Icons.people_outline_rounded));
      await tester.tap(find.byIcon(Icons.people_outline_rounded).last);
      await waitFor(find.text('Gruplar ve ödevler'));
      await tap('Gruplar ve ödevler');
      await waitFor(find.text('Ödev takibi'));
      await tap('Ödev takibi');
      await waitFor(find.text('Deneme ödevi'));
      expect(find.text('Deneme ödevi'), findsNWidgets(2));
      await tap('Deneme ödevi');
      await waitFor(find.text('Elden teslim al'));
      await tap('Elden teslim al');
      await waitFor(find.textContaining(' · Kontrol bekliyor'));
      expect(find.textContaining(' · Teslim bekliyor'), findsOneWidget);
      await tester.tap(find.byTooltip('Geri dön'));
    }
    await waitFor(find.byIcon(Icons.home_outlined));
    await tester.tap(find.byIcon(Icons.home_outlined));
    await waitFor(find.byTooltip('Hesabım'));
    if (lessons) {
      await tester.tap(find.byIcon(Icons.calendar_today_outlined).last);
      await waitFor(find.text('Yeni ders'));
      await tap('Yeni ders');
      await waitFor(find.text('Örnek Işık'));
      await tap('Örnek Işık');
      await tap('Kaydet');
      await waitFor(find.text('Dersi başlat'));
      await tap('Dersi başlat');
      await waitFor(find.text('Duraklat'));
      await tap('Duraklat');
      await waitFor(find.text('Devam et'));
      await tap('Yeni not');
      await waitFor(find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField).first, 'Ortak çalışma');
      await tap('Öğrenci ve veli');
      await tap('Kaydet');
      await waitFor(find.text('Paylaşımı geri al'));
      await tap('Paylaşımı geri al');
      await waitFor(find.text('Not tekrar özel olsun mu?'));
      await tap('Paylaşımı geri al');
      await waitFor(find.text('Notu paylaş'));
      await tap('Notu paylaş');
      await waitFor(find.text('Notu ve ekini kim görebilir?'));
      await tap(studentInvite ? 'Öğrenci' : 'Veli');
      await tap('Paylaş');
      await waitFor(find.text('Paylaşımı geri al'));
      await tap('Başlatmayı geri al');
      await waitFor(find.text('Ders planlandı durumuna dönsün mü?'));
      await tap('Başlatmayı geri al');
      await waitFor(find.text('Dersi başlat'));
      expect(find.text('Ortak çalışma'), findsOneWidget);
      await tap('Dersi başlat');
      await waitFor(find.text('Duraklat'));
      await tap('Duraklat');
      await waitFor(find.text('Devam et'));
      await tap('Yeni not');
      await waitFor(find.byType(TextFormField));
      await tester.enterText(
        find.byType(TextFormField).first,
        'Özel ders notu',
      );
      await tap('Kaydet');
      await waitFor(find.text('Özel ders notu'));
      await tap('Devam et');
      await waitFor(find.text('Duraklat'));
      await tap('Ders sonu');
      await waitFor(find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField).first, 'Açılar');
      await tap('Dersi tamamla');
      await waitFor(find.text('Ders özeti'));
      expect(find.text('Açılar'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await waitFor(find.byIcon(Icons.home_outlined));
      await tester.tap(find.byIcon(Icons.home_outlined));
      await waitFor(find.byTooltip('Hesabım'));
    }
    await tester.tap(find.byTooltip('Hesabım'));
    await tester.pumpAndSettle();
    expect(find.text('Öğretmen · Matematik'), findsOneWidget);
    await tap('Çıkış yap');
    await waitFor(find.text('Hoş geldin!'));
    await tester.pumpWidget(const SizedBox.shrink());
    app.main();
    await waitFor(find.text('Hoş geldin!'));
    if (code != null) {
      await tap('Davet kodum var');
      await tap('Giriş yap');
      await tester.enterText(find.byType(TextFormField).first, recipient);
      await tester.enterText(
        find.byType(TextFormField).last,
        recipientPassword,
      );
      await tap('Giriş yap');
      await waitFor(find.text('Kodu kontrol et'));
      await tester.enterText(find.byType(TextField), code);
      await tap('Kodu kontrol et');
      await waitFor(find.text('Hesabımı bağla'));
      expect(find.text(studentInvite ? 'Öğrenci' : 'Veli'), findsOneWidget);
      expect(find.text('Örnek Işık'), findsNothing);
      await tap('Hesabımı bağla');
      // D03 or D04 is the first screen of a linked account.
      await waitFor(find.text('Bugün'));
      if (lessons) {
        await tester.tap(find.byIcon(Icons.insights_outlined).last);
        await waitFor(find.text('1 derse katıldı · 0 derse katılmadı'));
        expect(find.text('Özel ders notu'), findsNothing);
      }
      await tester.tap(find.byIcon(Icons.person_outline).last);
      await waitFor(find.text('Bağlı öğrenciler'));
      expect(find.text('Örnek Işık'), findsOneWidget);
      expect(find.text('Deneme Güneş'), findsNothing);
      expect(find.text('Üçgenler'), findsNothing);
      if (lessons) {
        await tap('Takvim');
        await waitFor(find.textContaining('·  Örnek Işık'));
        await tap('14:00  ·  Örnek Işık');
        await waitFor(find.text('Ders özeti'));
        expect(find.text('Açılar'), findsOneWidget);
        expect(find.text('Ortak çalışma'), findsOneWidget);
        expect(find.text('Özel ders notu'), findsNothing);
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
        await waitFor(find.textContaining('·  Örnek Işık'));
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
        await waitFor(find.text('Bugün'));
        await tester.tap(find.byIcon(Icons.person_outline).last);
        await waitFor(find.text('Çıkış yap'));
      }
      await tap('Çıkış yap');
      await waitFor(find.text('Hoş geldin!'));

      // Reopen D13 on a new teacher session, revoke, then sign in as the
      // recipient again. The profile remains but the last role is gone.
      await login(email, password);
      await waitFor(find.byTooltip('Hesabım'));
      await tester.tap(find.byIcon(Icons.people_outline_rounded).last);
      await waitFor(find.text('Örnek Işık'));
      await tap('Örnek Işık');
      await waitFor(find.text('Davetler'));
      await tap('Davetler');
      await waitFor(find.textContaining(' · Bağlandı'));
      expect(find.text('Tek kullanımlık kod'), findsNothing);
      await tap('$recipient · Bağlandı');
      await waitFor(find.text('Bağlantıyı kaldır'));
      await tap('Bağlantıyı kaldır');
      await waitFor(find.textContaining('Henüz bağlı hesap'));
      await tap('Profile dön');
      await waitFor(find.text('Üçgenler'));
      await tap('Öğrencilerime dön');
      await waitFor(find.byIcon(Icons.home_outlined));
      await tester.tap(find.byIcon(Icons.home_outlined));
      await waitFor(find.byTooltip('Hesabım'));
      await tester.tap(find.byTooltip('Hesabım'));
      await waitFor(find.text('Çıkış yap'));
      await tap('Çıkış yap');
      await waitFor(find.text('Hoş geldin!'));
      await login(recipient, recipientPassword);
      await waitFor(find.text('Henüz bağlı bir rolün yok.'));
      expect(find.text('Örnek Işık'), findsNothing);
      await tap('Davet kodu kullan');
      await waitFor(find.text('Kodu kontrol et'));
      await tester.enterText(find.byType(TextField), code);
      await tap('Kodu kontrol et');
      await waitFor(find.textContaining('Bu kod kullanılamıyor'));
      expect(find.text('Hesabımı bağla'), findsNothing);
      await tester.tap(find.byTooltip('Geri dön'));
      await waitFor(find.text('Çıkış yap'));
      await tap('Çıkış yap');
      await waitFor(find.text('Hoş geldin!'));
    }
  });
}
