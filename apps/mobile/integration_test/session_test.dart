import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('local API, workspace, student, secure restore and logout', (
    tester,
  ) async {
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
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pump();
    }

    app.main();
    await waitFor(find.text('Hoş geldin!'));
    await tap('Zaten üyeyim');
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, password);
    await tap('Giriş yap');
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
    await tap('Öğrencilerime dön');
    await waitFor(find.byIcon(Icons.home_outlined));
    await tester.tap(find.byIcon(Icons.home_outlined));
    await waitFor(find.byTooltip('Hesabım'));
    await tester.tap(find.byTooltip('Hesabım'));
    await tester.pumpAndSettle();
    expect(find.text('Öğretmen · Matematik'), findsOneWidget);
    await tap('Çıkış yap');
    await waitFor(find.text('Hoş geldin!'));
    await tester.pumpWidget(const SizedBox.shrink());
    app.main();
    await waitFor(find.text('Hoş geldin!'));
  });
}
