import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_tracker/app/app.dart';
import 'package:student_tracker/app/theme_cubit.dart';
import 'package:student_tracker/features/dashboard/data/fake_dashboard_repository.dart';
import 'package:student_tracker/features/dashboard/domain/dashboard.dart';
import 'package:student_tracker/features/dashboard/presentation/dashboard_bloc.dart';
import 'package:student_tracker/features/dashboard/presentation/dashboard_cards.dart';
import 'package:student_tracker/features/dashboard/presentation/dashboard_page.dart';
import 'package:student_tracker/main.dart' show resolveDashboardScenario;

final _day = DateTime(2026, 12, 19);

class _PendingRepository implements DashboardRepository {
  final days = <DateTime>[];
  final result = Completer<DashboardSummary>();
  final retry = Completer<DashboardSummary>();

  @override
  Future<DashboardSummary> load(DateTime day) {
    days.add(day);
    return days.length == 1 ? result.future : retry.future;
  }
}

void _configure(
  WidgetTester tester,
  Size size,
  double scale,
  Brightness brightness,
) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(() {
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
  });
}

Future<void> _show(
  WidgetTester tester,
  DashboardRepository repository, {
  DateTime? day,
}) async {
  await tester.pumpWidget(
    DersDefteriApp(repository: repository, day: day ?? _day),
  );
  await tester.pump();
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  final target = tester.getRect(finder);
  final menu = tester.getRect(find.byIcon(Icons.home_outlined));
  expect(target.bottom, lessThanOrEqualTo(menu.top));
  expect(target.top, greaterThanOrEqualTo(0));
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    for (final family in ['Fraunces', 'DM Sans']) {
      final file = family.replaceAll(' ', '');
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });

  test('scenario overrides only apply to debug builds', () {
    for (final scenario in DashboardScenario.values) {
      expect(resolveDashboardScenario(scenario.name, debug: true), scenario);
      expect(
        resolveDashboardScenario(scenario.name, debug: false),
        DashboardScenario.full,
      );
    }
    expect(
      resolveDashboardScenario('invalid', debug: true),
      DashboardScenario.full,
    );
  });

  test('font manifest registers both offline families', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final family in ['Fraunces', 'DM Sans']) {
      final record = manifest.singleWhere((item) => item['family'] == family);
      final file = family.replaceAll(' ', '');
      expect(
        record['fonts'],
        contains(containsPair('asset', 'assets/fonts/$file.ttf')),
      );
    }
  });

  testWidgets('Turkish app and Material locale on an English device', (
    tester,
  ) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'US');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await _show(tester, FakeDashboardRepository(), day: DateTime(2026, 2, 8));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(DashboardPage));
    expect(Localizations.localeOf(context).languageCode, 'tr');
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'İptal');
    expect(find.text('8 Şubat'), findsOneWidget);
    expect(find.text('14.00 · Elif Yılmaz'), findsOneWidget);
  });

  testWidgets('daily program has one accessible label', (tester) async {
    await _show(tester, FakeDashboardRepository());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp(r'Bugünkü program\s+3 ders')),
      findsOneWidget,
    );
  });

  testWidgets('timeout allows one retry and ignores a late first response', (
    tester,
  ) async {
    final repository = _PendingRepository();
    await _show(tester, repository);
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    final button = find.text('Yeniden dene');
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(repository.days, [_day, _day]);
    expect(find.text('Program yükleniyor…'), findsOneWidget);
    repository.retry.complete(
      DashboardSummary(
        day: _day,
        teacher: 'Deniz',
        todayCount: 3,
        studentCount: 12,
        weekCount: 18,
      ),
    );
    await tester.pumpAndSettle();
    repository.result.complete(
      DashboardSummary(
        day: _day,
        teacher: 'Eski',
        todayCount: 0,
        studentCount: 0,
        weekCount: 0,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, Deniz'), findsOneWidget);
    expect(find.text('3 ders'), findsOneWidget);
    expect(repository.days, [_day, _day]);
  });

  testWidgets('inactive controls expose no tap action or navigation', (
    tester,
  ) async {
    _configure(tester, const Size(390, 844), 1, Brightness.light);
    await _show(tester, FakeDashboardRepository());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    final bloc = tester
        .element(find.byType(DashboardPage))
        .read<DashboardBloc>();
    final loaded = bloc.state;
    for (final label in [
      'Bildirimler',
      'Ana sayfa',
      'Öğrenciler',
      'Ekle',
      'Takvim',
      'Cüzdan',
    ]) {
      final item = find.bySemanticsLabel(label).last;
      expect(
        tester.getSemantics(item).flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      await tester.tapAt(tester.getCenter(item));
    }
    await tester.tapAt(tester.getCenter(find.byType(NextLessonCard)));
    await tester.pumpAndSettle();
    expect(bloc.state, same(loaded));
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('D01 $brightness first viewport matches Figma card bounds', (
      tester,
    ) async {
      _configure(tester, const Size(390, 844), 1, brightness);
      await _show(tester, FakeDashboardRepository());
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(TodaySummaryCard)),
        const Rect.fromLTWH(16, 245, 358, 185),
      );
      expect(
        tester.getRect(find.byType(SummaryCards)),
        const Rect.fromLTWH(20, 444, 350, 128),
      );
      expect(
        tester.getRect(find.byType(NextLessonCard)),
        const Rect.fromLTWH(20, 646, 350, 81),
      );
      final icons = [
        Icons.home_outlined,
        Icons.people_outline_rounded,
        Icons.add_rounded,
        Icons.calendar_today_outlined,
        Icons.account_balance_wallet_outlined,
      ];
      final centers = icons
          .map((icon) => tester.getCenter(find.byIcon(icon).last))
          .toList();
      for (var i = 1; i < centers.length; i++) {
        expect(centers[i].dx, greaterThan(centers[i - 1].dx));
        expect(centers[i].dy, 783);
      }
      final home = tester.getSemantics(find.bySemanticsLabel('Ana sayfa'));
      expect(home.flagsCollection.isSelected, Tristate.isTrue);
      final icon = tester.widget<Icon>(find.byIcon(Icons.home_outlined));
      expect(
        icon.color,
        brightness == Brightness.light
            ? const Color(0xFF262326)
            : const Color(0xFFFBF3EA),
      );
    });
    for (final (size, scale) in const [
      (Size(390, 844), 1.0),
      (Size(320, 568), 1.0),
      (Size(390, 844), 2.0),
    ]) {
      for (final scenario in [
        DashboardScenario.slow,
        DashboardScenario.full,
        DashboardScenario.empty,
        DashboardScenario.retry,
        DashboardScenario.finished,
      ]) {
        testWidgets('${scenario.name} ${brightness.name} $size x$scale', (
          tester,
        ) async {
          _configure(tester, size, scale, brightness);
          await _show(tester, FakeDashboardRepository(scenario: scenario));
          expect(find.text('Program yükleniyor…'), findsOneWidget);
          expect(find.text('0 ders'), findsNothing);
          expect(find.text('19 Aralık'), findsOneWidget);
          expect(
            Theme.of(tester.element(find.byType(DashboardPage))).brightness,
            brightness,
          );
          expect(find.bySemanticsLabel('Ana sayfa'), findsOneWidget);
          expect(find.bySemanticsLabel('Bildirimler'), findsOneWidget);
          expect(find.byIcon(Icons.add_rounded), findsOneWidget);
          expect(tester.takeException(), isNull);

          if (scenario == DashboardScenario.slow) {
            await _reveal(tester, find.text('Program yükleniyor…'));
            await tester.pump(const Duration(seconds: 8));
            await tester.pumpAndSettle();
            expect(find.text('3 ders'), findsOneWidget);
            return;
          }
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          if (scenario == DashboardScenario.retry) {
            expect(find.text('Program yüklenemedi.'), findsOneWidget);
            expect(find.textContaining('Exception'), findsNothing);
            final button = find.text('Yeniden dene');
            await _reveal(tester, button);
            await tester.tap(button);
            await tester.tap(button);
            await tester.pump();
            await tester.pump();
            expect(button, findsNothing);
            expect(find.text('Program yükleniyor…'), findsOneWidget);
            await tester.pump(const Duration(milliseconds: 500));
            await tester.pumpAndSettle();
          }
          expect(find.text('Merhaba, Deniz'), findsOneWidget);
          expect(find.text('12'), findsOneWidget);
          expect(find.text('18'), findsOneWidget);
          if (scenario == DashboardScenario.empty) {
            expect(find.text('Bugün planlanmış ders yok.'), findsOneWidget);
            expect(find.byType(NextLessonCard), findsNothing);
            await _reveal(tester, find.text('18'));
          } else if (scenario == DashboardScenario.finished) {
            expect(find.text('3 ders'), findsOneWidget);
            expect(find.byType(NextLessonCard), findsNothing);
            await _reveal(tester, find.text('Bugün başka ders yok.'));
          } else {
            expect(find.text('3 ders'), findsOneWidget);
            expect(find.text('14.00 · Elif Yılmaz'), findsOneWidget);
            expect(find.text('Matematik  ·  Türev'), findsOneWidget);
            await _reveal(tester, find.byType(NextLessonCard));
          }
        });
      }
    }
  }

  testWidgets('theme changes keep a pending request and loaded state', (
    tester,
  ) async {
    final repository = _PendingRepository();
    await _show(tester, repository);
    final context = tester.element(find.byType(DashboardPage));
    final theme = context.read<ThemeCubit>();
    final bloc = context.read<DashboardBloc>();
    expect(theme.state, ThemeMode.system);
    theme.select(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(find.text('Program yükleniyor…'), findsOneWidget);
    repository.result.complete(
      DashboardSummary(
        day: _day,
        teacher: 'Deniz',
        todayCount: 3,
        studentCount: 12,
        weekCount: 18,
      ),
    );
    await tester.pumpAndSettle();
    final loaded = bloc.state;
    expect(loaded, isA<DashboardLoaded>());
    theme.select(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(Theme.of(context).brightness, Brightness.light);
    expect(context.read<DashboardBloc>(), same(bloc));
    expect(bloc.state, same(loaded));
    expect(repository.days, [_day]);
    expect(find.text('3 ders'), findsOneWidget);
    expect(find.text('Bugün başka ders yok.'), findsOneWidget);
  });

  testWidgets('long Turkish data and three digits can scroll at 200%', (
    tester,
  ) async {
    _configure(tester, const Size(320, 568), 2, Brightness.dark);
    final day = DateTime(2026, 8, 30);
    final repository = _PendingRepository();
    await _show(tester, repository, day: day);
    repository.result.complete(
      DashboardSummary(
        day: day,
        teacher: 'Gülşah Çiğdem Öztürk',
        todayCount: 123,
        studentCount: 987,
        weekCount: 321,
        nextLesson: NextLesson(
          start: DateTime(2026, 8, 30, 9, 5),
          participant: 'Çok uzun bir öğrenci grubu adı',
          subject: 'İngilizce',
          topic: 'Sözcük çalışması',
        ),
      ),
    );
    await tester.pumpAndSettle();
    final date = tester.renderObject<RenderBox>(find.text('30 Ağustos'));
    final bounds = MatrixUtils.transformRect(
      date.getTransformTo(null),
      date.paintBounds,
    );
    expect(
      bounds.top,
      greaterThan(tester.getBottomLeft(find.text('Bugün\nneler var?')).dy),
    );
    expect(bounds.left, greaterThanOrEqualTo(0));
    expect(bounds.right, lessThanOrEqualTo(320));
    expect(find.text('123 ders'), findsOneWidget);
    expect(find.text('987'), findsOneWidget);
    expect(find.textContaining('09.05'), findsOneWidget);
    await _reveal(tester, find.textContaining('Sözcük'));
  });
}
