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
import 'package:student_tracker/features/subscription/data/subscription_api.dart';
import 'package:student_tracker/features/subscription/domain/subscription.dart';
import 'package:student_tracker/l10n/app_localizations.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

class _Subscriptions implements SubscriptionRepository {
  _Subscriptions([this.value]);
  Subscription? value;
  Failure? error;
  int reads = 0;
  @override
  Future<Subscription?> read() async {
    reads++;
    return error == null ? value : throw error!;
  }
}

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'test';
  @override
  Future<void> save(String? value) async {}
}

Subscription plan({
  Plan plan = Plan.yearly,
  bool active = true,
  bool renews = true,
}) =>
    (plan: plan, active: active, renews: renews, endsAt: DateTime(2027, 1, 12));

Future<void> _start(
  WidgetTester tester,
  _Subscriptions repository, {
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
      day: DateTime(2026, 12, 24),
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
      students: FakeStudents(),
      subscription: repository,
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

  Future<void> open(WidgetTester tester) async {
    await press(tester, find.byTooltip(s.account));
    await press(tester, find.text(s.plusTitle));
  }

  for (final brightness in Brightness.values) {
    testWidgets('D10 fits a small screen with large text, ${brightness.name}', (
      tester,
    ) async {
      await _start(
        tester,
        _Subscriptions(plan()),
        size: const Size(320, 640),
        scale: 2,
        brightness: brightness,
      );
      await open(tester);
      expect(find.text(s.plusMembership), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(s.plusSoon),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('without a membership nothing can be bought or restored yet', (
    tester,
  ) async {
    await _start(tester, _Subscriptions());
    await open(tester);
    expect(find.text(s.plusNone), findsOneWidget);
    expect(find.text(s.plusMine), findsNothing);
    expect(find.text(s.plusFree), findsOneWidget);
    final tiles = tester.widgetList<AccountTile>(find.byType(AccountTile));
    expect(tiles, hasLength(4));
    expect(tiles.every((t) => t.onTap == null), isTrue);
    final action = tester.widget<AccountAction>(find.byType(AccountAction));
    expect((action.label, action.action), (s.plusSoon, null));
    // The whole screen is visible at the size of the design.
    expect(
      tester.getBottomLeft(find.byType(AccountAction)).dy,
      lessThanOrEqualTo(844 - 24),
    );

    await press(tester, find.byTooltip(s.goBack));
    expect(find.text(s.appearance), findsOneWidget);
  });

  testWidgets('a renewing, a cancelled and an ended membership differ', (
    tester,
  ) async {
    final repository = _Subscriptions(plan());
    await _start(tester, repository);
    await open(tester);
    expect(find.text('12 Ocak 2027 tarihinde yenilenir'), findsOneWidget);

    repository.value = plan(renews: false);
    await press(tester, find.byTooltip(s.goBack));
    await press(tester, find.text(s.plusTitle));
    expect(
      find.text('12 Ocak 2027 tarihinde sona erer, yenilenmez'),
      findsOneWidget,
    );
    expect(find.text(s.plusEnded), findsNothing);

    repository.value = plan(active: false);
    await press(tester, find.byTooltip(s.goBack));
    await press(tester, find.text(s.plusTitle));
    expect(find.text(s.plusEnded), findsOneWidget);
    expect(find.text('12 Ocak 2027 tarihinde sona erdi'), findsOneWidget);
  });

  testWidgets('a gift has its own name and end', (tester) async {
    await _start(tester, _Subscriptions(plan(plan: Plan.gift, renews: false)));
    await open(tester);
    expect(find.text('Hediye üyelik'), findsNWidgets(2));
    expect(
      find.text('12 Ocak 2027 tarihinde sona erer, yenilenmez'),
      findsOneWidget,
    );
  });

  testWidgets('a failed read can be retried', (tester) async {
    final repository = _Subscriptions()..error = Failure.unavailable;
    await _start(tester, repository);
    await open(tester);
    expect(find.text(s.plusNone), findsNothing);
    repository.error = null;
    await press(tester, find.text(s.retry));
    expect(find.text(s.plusNone), findsOneWidget);
    expect(repository.reads, 2);
  });

  testWidgets('an expired session leaves the screen', (tester) async {
    await _start(tester, _Subscriptions()..error = Failure.expired);
    await open(tester);
    expect(find.text(s.plusTitle), findsNothing);
    expect(find.text(s.signIn), findsWidgets);
  });

  testWidgets('returning to the app reads the membership again', (
    tester,
  ) async {
    final repository = _Subscriptions();
    await _start(tester, repository);
    await open(tester);
    repository.value = plan();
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
    expect(repository.reads, 2);
    expect(find.text(s.plusMine), findsOneWidget);
  });

  for (final role in [Role.student, Role.guardian]) {
    testWidgets('a ${role.name} is never offered a membership', (tester) async {
      final repository = _Subscriptions();
      await _start(tester, repository, role: role);
      expect(find.text(s.appearance), findsOneWidget);
      expect(find.text(s.plusTitle), findsNothing);
      expect(repository.reads, 0);
    });
  }

  test('the API answer becomes a membership in local time', () async {
    Object? membership;
    final api = SubscriptionApi(
      SessionApi(
        Uri.parse('https://example.test/api/v1'),
        MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/v1/subscription');
          return http.Response(jsonEncode({'membership': membership}), 200);
        }),
        _Store(),
      ),
    );
    expect(await api.read(), isNull);
    membership = {
      'plan': 'monthly',
      'active': true,
      'renews': false,
      'endsAt': '2027-01-12T09:00:00.000Z',
    };
    expect(await api.read(), (
      plan: Plan.monthly,
      active: true,
      renews: false,
      endsAt: DateTime.utc(2027, 1, 12, 9).toLocal(),
    ));
    membership = {
      'plan': 'gift',
      'active': true,
      'renews': false,
      'endsAt': '2027-01-12T09:00:00.000Z',
    };
    expect((await api.read())!.plan, Plan.gift);
  });
}
