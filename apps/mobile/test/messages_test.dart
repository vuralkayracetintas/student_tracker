import 'dart:async';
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
import 'package:student_tracker/features/messages/data/message_api.dart';
import 'package:student_tracker/features/messages/domain/messages.dart';
import 'package:student_tracker/features/messages/presentation/chat_cubit.dart';
import 'package:student_tracker/features/notifications/domain/notifications.dart';

import 'fake_invitations.dart';
import 'fake_sessions.dart';
import 'fake_students.dart';
import 'test_fonts.dart';

final _now = DateTime(2026, 12, 24, 13);
const _pixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

Message message(
  int n, {
  bool mine = false,
  String? text,
  bool hasImage = false,
  DateTime? at,
}) => (
  id: 'm$n',
  mine: mine,
  text: text ?? 'Mesaj $n',
  hasImage: hasImage,
  withdrawn: false,
  at: at ?? _now.subtract(Duration(minutes: 200 - n)),
);

const _student = (
  id: 's',
  guardian: false,
  student: 'Ada Işık',
  subject: 'Matematik',
  workspace: 'Deniz Yıldız',
  email: 'ada@example.test',
);
const _guardian = (
  id: 'g',
  guardian: true,
  student: 'Ada Işık',
  subject: 'Matematik',
  workspace: 'Deniz Yıldız',
  email: 'veli@example.test',
);

/// Behaves like the server: a key stores one message, pages hold [size].
class _Messages implements MessageRepository {
  _Messages([List<Message>? items]) : items = items ?? [];
  List<Message> items;
  int size = 50, reads = 0, listed = 0;
  bool empty = false, loseAnswer = false;
  Failure? failure, sendFailure;
  Completer<void>? gate, sendGate;
  final stored = <String>{};
  final keys = <String>[], marks = <String>[], images = <String?>[];

  @override
  Future<List<Conversation>> threads() async {
    listed++;
    if (failure case final failure?) throw failure;
    return empty
        ? []
        : [
            (thread: _student, last: items.lastOrNull, unread: 2),
            (thread: _guardian, last: null, unread: 0),
          ];
  }

  @override
  Future<MessagePage> read(String thread, {String? before}) async {
    reads++;
    if (failure case final failure?) throw failure;
    final end = before == null
        ? items.length
        : items.indexWhere((m) => m.id == before);
    final from = end > size ? end - size : 0;
    final page = (
      thread: thread == 'g' ? _guardian : _student,
      items: items.sublist(from, end),
      more: from > 0,
    );
    await gate?.future;
    return page;
  }

  @override
  Future<void> send(
    String thread,
    String text,
    String? image,
    String key,
  ) async {
    keys.add(key);
    await sendGate?.future;
    if (sendFailure case final failure?) throw failure;
    if (stored.add(key)) {
      images.add(image);
      items = [...items, message(items.length + 1, mine: true, text: text)];
    }
    if (loseAnswer) {
      loseAnswer = false;
      throw Failure.offline;
    }
  }

  @override
  Future<void> seen(String thread, String until) async => marks.add(until);

  @override
  Future<void> withdraw(String thread, String id) async {
    items = [
      for (final m in items)
        if (m.id == id)
          (
            id: id,
            mine: m.mine,
            text: '',
            hasImage: false,
            withdrawn: true,
            at: m.at,
          )
        else
          m,
    ];
  }

  @override
  Future<String> image(String thread, String message) async {
    if (failure case final failure?) throw failure;
    final row = items.firstWhere((m) => m.id == message);
    return row.hasImage ? _pixel : throw Failure.notFound;
  }
}

class _Alerts implements NotificationRepository {
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<AlertFeed> feed() async => AlertFeed(
    't',
    (
      lessonLead: 15,
      homeworkLead: 1440,
      payments: true,
      requests: true,
      quietStart: null,
      quietEnd: null,
    ),
    items: [
      (
        kind: AlertKind.message,
        at: _now,
        person: 'Ada Işık',
        title: 'veli@example.test',
        when: _now,
        late: null,
        target: 'g',
        unread: true,
      ),
    ],
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Device implements ReminderDevice {
  @override
  Future<bool> allowed() async => false;
  @override
  Future<bool> request() async => false;
  @override
  Future<void> plan(List<DeviceNote> value) async {}
  @override
  Future<void> clear() async {}
}

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'test';
  @override
  Future<void> save(String? value) async {}
}

Future<void> _open(
  WidgetTester tester,
  MessageRepository repository, {
  Role role = Role.teacher,
  Size size = const Size(390, 844),
  double scale = 1,
  Brightness brightness = Brightness.light,
  bool fromAlert = false,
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
      day: _now,
      now: () => _now,
      sessions: FakeSessions(
        Account(
          'user@example.test',
          [
            Membership('m', 'Deniz Yıldız', [role]),
          ],
          (membershipId: 'm', role: role),
        ),
      ),
      invitations: FakeInvitations(),
      students: FakeStudents(),
      messages: repository,
      notifications: fromAlert ? _Alerts() : null,
      reminders: fromAlert ? _Device() : null,
    ),
  );
  await tester.pumpAndSettle();
  if (fromAlert) {
    await tester.tap(find.byIcon(Icons.notifications_none_rounded).first);
    await tester.pumpAndSettle();
    return;
  }
  final tile = find.widgetWithText(AccountTile, 'Mesajlar');
  if (tile.evaluate().isEmpty) {
    await tester.tap(find.byTooltip('Hesabım'));
    await tester.pumpAndSettle();
  }
  await _tap(tester, tile);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final _field = find.byType(TextField);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
    await loadAppFonts();
  });

  group('ChatCubit', () {
    Future<ChatCubit> start(_Messages repo) async {
      final cubit = ChatCubit(repo, 's');
      addTearDown(cubit.close);
      await pumpEventQueue();
      return cubit;
    }

    test('joins older pages and keeps them while polling', () async {
      final repo = _Messages([for (var i = 1; i <= 5; i++) message(i)])
        ..size = 2;
      final cubit = await start(repo);
      expect(cubit.state.items.map((m) => m.id), ['m4', 'm5']);
      expect(cubit.state.more, isTrue);
      await cubit.older();
      repo.items = [...repo.items, message(6)];
      await cubit.poll();
      expect(cubit.state.items.map((m) => m.id), [
        'm2',
        'm3',
        'm4',
        'm5',
        'm6',
      ]);
      expect(cubit.state.more, isTrue);
      await cubit.older();
      expect(cubit.state.items.first.id, 'm1');
      expect(cubit.state.more, isFalse);
      // Too many new ones to connect: start again from the newest page.
      repo.items = [...repo.items, for (var i = 7; i <= 9; i++) message(i)];
      await cubit.poll();
      expect(cubit.state.items.map((m) => m.id), ['m8', 'm9']);
      expect(cubit.state.more, isTrue);
    });

    test('marks the newest foreign message once', () async {
      final repo = _Messages([message(1), message(2, mine: true)]);
      final cubit = await start(repo);
      await cubit.poll();
      expect(repo.marks, ['m1']);
      repo.items = [...repo.items, message(3)];
      await cubit.poll();
      expect(repo.marks, ['m1', 'm3']);
    });

    test('a repeated send after a lost answer keeps its key', () async {
      final repo = _Messages()..loseAnswer = true;
      final cubit = await start(repo);
      expect(await cubit.send('Merhaba', null), isFalse);
      expect(cubit.state.failure, Failure.offline);
      expect(await cubit.send('Merhaba', null), isTrue);
      expect(repo.keys.toSet(), hasLength(1));
      expect(repo.items, hasLength(1));
      // The same words later are a new message.
      expect(await cubit.send('Merhaba', null), isTrue);
      expect(repo.items, hasLength(2));
    });

    test('an old poll answer cannot bring a withdrawn message back', () async {
      final repo = _Messages([message(1, mine: true, hasImage: true)]);
      final cubit = await start(repo);
      await cubit.open(cubit.state.items.single);
      expect(cubit.state.pictures, {'m1': _pixel});
      repo.gate = Completer();
      final poll = cubit.poll();
      await cubit.withdraw(cubit.state.items.single);
      repo.gate!.complete();
      await poll;
      expect(cubit.state.items.single.withdrawn, isTrue);
      expect(cubit.state.pictures, isEmpty);
    });

    test('an image withdrawn by the other side is forgotten', () async {
      final repo = _Messages([message(1, hasImage: true)]);
      final cubit = await start(repo);
      await cubit.open(cubit.state.items.single);
      expect(cubit.state.pictures, {'m1': _pixel});
      await repo.withdraw('s', 'm1');
      await cubit.poll();
      expect(cubit.state.items.single.withdrawn, isTrue);
      expect(cubit.state.pictures, isEmpty);
    });

    test('opening a just withdrawn image does not close the chat', () async {
      final repo = _Messages([message(1, hasImage: true)])..size = 1;
      final cubit = await start(repo);
      final old = cubit.state.items.single;
      await repo.withdraw('s', 'm1');
      // Also when the message is no longer on the newest page.
      repo.items = [...repo.items, message(2)];
      await cubit.open(old);
      expect(cubit.state.thread, isNotNull);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.items.any((m) => m.hasImage), isFalse);
      repo.failure = Failure.notFound;
      await cubit.open(old);
      expect(cubit.state.failure, Failure.notFound);
      expect(cubit.state.items, isEmpty);
    });

    test('polling is quiet offline but a closed chat is emptied', () async {
      final repo = _Messages([message(1)]);
      final cubit = await start(repo);
      repo.failure = Failure.offline;
      await cubit.poll();
      expect(cubit.state.failure, isNull);
      expect(cubit.state.items, hasLength(1));
      repo.failure = Failure.notFound;
      await cubit.poll();
      expect(cubit.state.failure, Failure.notFound);
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.thread, isNull);
    });
  });

  test('the API sends what the server contract expects', () async {
    final requests = <http.Request>[];
    final sessions = SessionApi(
      Uri.parse('https://example.test/api/v1'),
      MockClient((request) async {
        requests.add(request);
        final path = request.url.path;
        final row = {
          'id': 'm1',
          'mine': true,
          'text': 'a',
          'hasImage': false,
          'withdrawn': false,
          'createdAt': '2026-12-24T10:00:00.000Z',
        };
        final thread = {
          'id': 't',
          'role': 'guardian',
          'fullName': 'Ada',
          'subject': 'Fen',
          'workspace': 'Alan',
        };
        return http.Response(
          jsonEncode(
            path.endsWith('/messages')
                ? {
                    'threads': [
                      {...thread, 'last': null, 'unread': 3},
                    ],
                  }
                : path.endsWith('/image')
                ? {'image': _pixel}
                : request.method == 'GET'
                ? {
                    'thread': thread,
                    'items': [row],
                    'more': true,
                  }
                : {'id': 'm1'},
          ),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
      _Store(),
    );
    await sessions.restore().then((_) {}, onError: (_) {});
    requests.clear();
    final api = MessageApi(sessions);
    final item = (await api.threads()).single;
    expect(item.thread.guardian, isTrue);
    expect(item.thread.email, isNull);
    expect((item.last, item.unread), (null, 3));
    final page = await api.read('t', before: 'm9');
    expect(page.items.single.at.toUtc(), DateTime.utc(2026, 12, 24, 10));
    expect(page.more, isTrue);
    await api.send('t', 'Selam', null, 'k');
    await api.seen('t', 'm1');
    await api.withdraw('t', 'm1');
    expect(await api.image('t', 'm1'), _pixel);
    expect(
      [
        for (final r in requests)
          '${r.method} ${r.url.path.substring(r.url.path.indexOf('/messages'))}'
              '${r.url.hasQuery ? '?${r.url.query}' : ''} ${r.body}',
      ],
      [
        'GET /messages ',
        'GET /messages/t?before=m9 ',
        'POST /messages/t {"key":"k","text":"Selam"}',
        'POST /messages/t/seen {"until":"m1"}',
        'POST /messages/t/m1/withdraw {}',
        'GET /messages/t/m1/image ',
      ],
    );
  });

  testWidgets('teacher lists, filters, reads and answers', (tester) async {
    final repo = _Messages([message(1, text: 'Yarın geliyor muyuz?')]);
    await _open(tester, repo);
    expect(find.text('2 yeni · Yarın geliyor muyuz?'), findsOneWidget);
    expect(find.text('Ada Işık velisi'), findsOneWidget);
    await _tap(tester, find.text('Okunmamış'));
    expect(find.text('Ada Işık velisi'), findsNothing);
    await _tap(tester, find.widgetWithText(AccountTile, 'Ada Işık'));
    expect(find.text('Yarın geliyor muyuz?'), findsOneWidget);
    expect(find.textContaining('ada@example.test'), findsOneWidget);
    expect(repo.marks, ['m1']);

    // Nothing to send yet.
    await _tap(tester, find.text('Gönder'));
    expect(repo.keys, isEmpty);
    await tester.enterText(_field, '  Evet, 17.00 ');
    await _tap(tester, find.text('Gönder'));
    expect(repo.items.last.text, 'Evet, 17.00');
    expect(tester.widget<TextField>(_field).controller!.text, '');
    expect(find.textContaining('Sen · '), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sohbetler'), findsOneWidget);
    // The list was read again behind the chat.
    expect(find.textContaining('Sen: Evet, 17.00'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sohbetler'), findsNothing);
  });

  testWidgets('a failed message stays in the field', (tester) async {
    final repo = _Messages()..sendFailure = Failure.offline;
    await _open(tester, repo);
    await _tap(tester, find.widgetWithText(AccountTile, 'Ada Işık'));
    await tester.enterText(_field, 'Merhaba');
    await _tap(tester, find.text('Gönder'));
    expect(find.text('Merhaba'), findsOneWidget);
    expect(find.text('Yeniden dene'), findsOneWidget);
    repo.sendFailure = null;
    await _tap(tester, find.text('Gönder'));
    expect(repo.items.single.text, 'Merhaba');
    expect(find.text('Yeniden dene'), findsNothing);
  });

  testWidgets('words typed while a message is sent are kept', (tester) async {
    final repo = _Messages()..sendGate = Completer();
    await _open(tester, repo);
    await _tap(tester, find.widgetWithText(AccountTile, 'Ada Işık'));
    await tester.enterText(_field, 'Bir');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gönder'));
    await tester.pump();
    // The keyboard stays: the field is never locked.
    expect(tester.widget<TextField>(_field).readOnly, isFalse);
    await tester.enterText(_field, 'İki');
    repo.sendGate!.complete();
    await tester.pumpAndSettle();
    expect(repo.items.single.text, 'Bir');
    expect(tester.widget<TextField>(_field).controller!.text, 'İki');
    await _tap(tester, find.text('Gönder'));
    expect(repo.items.map((m) => m.text), ['Bir', 'İki']);
    expect(tester.widget<TextField>(_field).controller!.text, '');
  });

  testWidgets('sending from among older messages shows the new one', (
    tester,
  ) async {
    final repo = _Messages([for (var i = 1; i <= 30; i++) message(i)]);
    await _open(tester, repo);
    await _tap(tester, find.widgetWithText(AccountTile, 'Ada Işık'));
    await tester.drag(find.text('Mesaj 30'), const Offset(0, 1500));
    await tester.pumpAndSettle();
    expect(find.text('Mesaj 30'), findsNothing);
    await tester.enterText(_field, 'Yeni');
    await _tap(tester, find.text('Gönder'));
    expect(find.text('Yeni').hitTestable(), findsOneWidget);
  });

  testWidgets('withdraws an own message after a question', (tester) async {
    final repo = _Messages([
      message(1, text: 'Onun'),
      message(2, mine: true, text: 'Yanlış yazdım'),
    ]);
    await _open(tester, repo);
    await _tap(tester, find.widgetWithText(AccountTile, 'Ada Işık'));
    final undo = find.byTooltip('Geri çek');
    expect(undo, findsOneWidget);
    await _tap(tester, undo);
    await _tap(tester, find.text('Vazgeç'));
    expect(find.text('Yanlış yazdım'), findsOneWidget);
    await _tap(tester, undo);
    await _tap(tester, find.widgetWithText(FilledButton, 'Geri çek'));
    expect(find.text('Yanlış yazdım'), findsNothing);
    expect(find.text('Mesaj geri çekildi'), findsOneWidget);
    expect(undo, findsNothing);
  });

  testWidgets('new messages arrive only while the app is visible', (
    tester,
  ) async {
    final repo = _Messages([message(1)]);
    await _open(tester, repo, role: Role.student);
    await _tap(tester, find.widgetWithText(AccountTile, 'Deniz Yıldız'));
    repo.items = [...repo.items, message(2, text: 'Yeni haber')];
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Yeni haber'), findsOneWidget);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    final reads = repo.reads;
    await tester.pump(const Duration(minutes: 1));
    expect(repo.reads, reads);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(repo.reads, greaterThan(reads));
  });

  testWidgets('a removed link closes the open chat', (tester) async {
    final repo = _Messages([message(1)]);
    await _open(tester, repo, role: Role.student);
    await _tap(tester, find.widgetWithText(AccountTile, 'Deniz Yıldız'));
    repo.failure = Failure.notFound;
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.textContaining('artık açık değil'), findsOneWidget);
    expect(find.text('Mesaj 1'), findsNothing);
    expect(_field, findsNothing);
  });

  testWidgets('a notification opens its chat and back returns there', (
    tester,
  ) async {
    await _open(tester, _Messages([message(1)]), fromAlert: true);
    await _tap(tester, find.textContaining('Yeni mesaj'));
    expect(find.text('Ada Işık velisi'), findsWidgets);
    expect(find.text('Mesaj 1'), findsOneWidget);
    await _tap(tester, find.byTooltip('Geri dön'));
    expect(find.text('Sohbetler'), findsNothing);
    expect(find.textContaining('Yeni mesaj'), findsOneWidget);
  });

  testWidgets('explains an account without conversations', (tester) async {
    await _open(tester, _Messages()..empty = true, role: Role.guardian);
    expect(find.textContaining('Bağlı hesap yok'), findsOneWidget);
    expect(find.text('Okunmamış'), findsNothing);
  });

  for (final brightness in Brightness.values) {
    testWidgets('fits a small screen with large text, ${brightness.name}', (
      tester,
    ) async {
      final repo = _Messages([
        message(1, text: 'Uzun bir mesaj ' * 12, hasImage: true),
        message(2, mine: true),
      ]);
      await _open(
        tester,
        repo,
        size: const Size(320, 640),
        scale: 2,
        brightness: brightness,
      );
      await _tap(tester, find.widgetWithText(AccountTile, 'Ada Işık velisi'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await tester.enterText(_field, 'Satır\n' * 6);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  }
}
