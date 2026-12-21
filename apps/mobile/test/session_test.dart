import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:student_tracker/app/session_cubit.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/account/domain/account.dart';

import 'fake_sessions.dart';

class MemoryStore implements SessionStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> save(String? token) async {
    value = token;
  }
}

class FailingStore extends MemoryStore {
  bool failRead = false;
  bool failDelete = false;
  int deletes = 0;
  @override
  Future<String?> read() async {
    if (failRead) throw StateError('read');
    return value;
  }

  @override
  Future<void> save(String? token) async {
    deletes++;
    if (failDelete) throw StateError('delete');
    await super.save(token);
  }
}

class InterruptedSessions extends FakeSessions {
  InterruptedSessions() : super(FakeSessions.teacher);
  Failure? failure;

  @override
  Future<Account?> restore() async {
    if (failure != null) throw failure!;
    return value;
  }

  @override
  Future<void> createWorkspace(String name) async => throw Failure.conflict;
}

class SlowSessions extends FakeSessions {
  final pending = Completer<Account?>();
  int restores = 0;
  @override
  Future<Account?> restore() {
    restores++;
    return pending.future;
  }
}

void main() {
  test('verification sends code with the password entered again', () async {
    final api = SessionApi(
      Uri.parse('https://example.test'),
      MockClient((req) async {
        expect(req.url.path, '/auth/verify-email');
        expect(jsonDecode(req.body), {
          'code': 'a' * 32,
          'password': 'synthetic-password',
        });
        return http.Response('', 204);
      }),
      MemoryStore(),
    );
    final cubit = SessionCubit(api);
    addTearDown(cubit.close);
    cubit.open(StepId.verify);
    await cubit.submit(code: 'a' * 32, password: 'synthetic-password');
    expect(cubit.state.notice, Notice.verified);
  });

  test('resume preserves dashboard, selection and offline state, but never expired access', () async {
    final repo = InterruptedSessions();
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);
    await cubit.start();
    final steps = <StepId>[];
    final subscription = cubit.stream.listen((s) => steps.add(s.step));
    addTearDown(subscription.cancel);
    repo.failure = Failure.offline;
    await cubit.resume();
    expect(cubit.state.step, StepId.dashboard);
    expect(cubit.state.error, Failure.offline);
    repo.failure = null;
    cubit.open(StepId.choose);
    await cubit.resume();
    expect(cubit.state.step, StepId.choose);
    expect(steps, isNot(contains(StepId.checking)));
    repo.failure = Failure.expired;
    await cubit.resume();
    expect(cubit.state.step, StepId.welcome);
    expect(cubit.state.account, isNull);
  });

  test('forbidden selection and conflicting creation clear stale account until retry', () async {
    final repo = InterruptedSessions();
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);
    await cubit.start();
    await cubit.select((membershipId: 'lost', role: Role.teacher));
    expect(cubit.state.error, Failure.forbidden);
    expect(cubit.state.account, isNull);
    repo.value = const Account('a@example.test', [], null);
    await cubit.start();
    cubit.open(StepId.create);
    await cubit.submit(name: 'Fen');
    expect(cubit.state.error, Failure.conflict);
    expect(cubit.state.account, isNull);
    repo.value = FakeSessions.teacher;
    await cubit.start();
    expect(cubit.state.step, StepId.dashboard);
  });

  test(
    'unknown roles and selection never grant access or hide supported roles',
    () async {
      final api = SessionApi(
        Uri.parse('https://example.test'),
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'user': {'email': 'a@example.test'},
              'memberships': [
                {
                  'id': 'a',
                  'workspace': {'name': 'A'},
                  'roles': ['teacher', 'future'],
                },
                {
                  'id': 'b',
                  'workspace': {'name': 'B'},
                  'roles': ['future'],
                },
              ],
              'context': {'membershipId': 'b', 'role': 'future'},
            }),
            200,
          ),
        ),
        MemoryStore()..value = 'synthetic',
      );
      final account = (await api.restore())!;
      expect(account.memberships.single.roles, [Role.teacher]);
      expect(account.selected, isNull);
    },
  );

  for (final canDelete in [true, false]) {
    test(
      'unreadable storage still attempts deletion and returns to welcome, delete=$canDelete',
      () async {
        final store = FailingStore()
          ..failRead = true
          ..failDelete = !canDelete;
        final api = SessionApi(
          Uri.parse('https://example.test'),
          MockClient((_) async => fail('unexpected request')),
          store,
        );
        final cubit = SessionCubit(api);
        addTearDown(cubit.close);
        await cubit.start();
        expect(cubit.state.error, Failure.storage);
        await cubit.logout();
        expect(store.deletes, 1);
        expect(cubit.state.step, StepId.welcome);
        expect(
          cubit.state.error,
          canDelete ? Failure.localLogout : Failure.incompleteLogout,
        );
      },
    );
  }

  test(
    'API maps verification mismatch separately from login failure',
    () async {
      final api = SessionApi(
        Uri.parse('https://example.test'),
        MockClient((_) async => http.Response('{"code":"INVALID_CODE"}', 400)),
        MemoryStore(),
      );
      await expectLater(
        api.verify('a' * 32, 'other-password'),
        throwsA(Failure.code),
      );
    },
  );

  test('a token that could neither be read nor deleted is checked again on restart', () async {
    final store = FailingStore()
      ..value = 'synthetic'
      ..failRead = true
      ..failDelete = true;
    var valid = true;
    var checks = 0;
    final api = SessionApi(
      Uri.parse('https://example.test'),
      MockClient((req) async {
        checks++;
        expect(req.url.path, '/me');
        expect(req.headers['authorization'], 'Bearer synthetic');
        return valid
            ? http.Response(
                '{"user":{"email":"a@example.test"},"memberships":[],"context":null}',
                200,
              )
            : http.Response('{}', 401);
      }),
      store,
    );
    final first = SessionCubit(api);
    await first.start();
    await first.logout();
    expect(first.state.error, Failure.incompleteLogout);
    expect(checks, 0);
    await first.close();
    store.failRead = false;
    store.failDelete = false;
    final second = SessionCubit(api);
    await second.start();
    expect(checks, 1);
    expect(second.state.step, StepId.choose);
    valid = false;
    await second.resume();
    expect(second.state.step, StepId.welcome);
    expect(store.value, isNull);
    await second.close();
  });

  test('failed local deletion still revokes a readable token', () async {
    final store = FailingStore()
      ..value = 'synthetic'
      ..failDelete = true;
    var revoked = false;
    final api = SessionApi(
      Uri.parse('https://example.test'),
      MockClient((req) async {
        revoked =
            req.url.path == '/auth/logout' &&
            req.headers['authorization'] == 'Bearer synthetic';
        return http.Response('', 204);
      }),
      store,
    );
    await expectLater(api.logout(), throwsA(Failure.incompleteLogout));
    expect(revoked, isTrue);
  });

  test('multiple workspaces for one role require a choice; retry cannot retain revoked access', () async {
    final repo = FakeSessions(
      const Account('a@example.test', [
        Membership('1', 'A', [Role.student]),
        Membership('2', 'B', [Role.student]),
      ], null),
    );
    final cubit = SessionCubit(repo);
    addTearDown(cubit.close);
    await cubit.start();
    expect(cubit.state.step, StepId.choose);
    expect(repo.calls, 0);
    await cubit.select((membershipId: '2', role: Role.student));
    expect(cubit.state.step, StepId.account);
    expect(cubit.state.account!.current?.membershipId, '2');
    repo.value = const Account('a@example.test', [], null);
    await cubit.resume();
    expect(cubit.state.step, StepId.choose);
    expect(cubit.state.account!.current, isNull);
  });

  test('single role selects only its own workspace', () async {
    final repo = FakeSessions(
      const Account('a@example.test', [
        Membership('1', 'A', [Role.guardian]),
      ], null),
    );
    final cubit = SessionCubit(repo);
    await cubit.start();
    expect(repo.calls, 1);
    expect(cubit.state.step, StepId.account);
    await cubit.logout();
    expect(cubit.state.account, isNull);
    await cubit.close();
  });

  test('duplicate taps and a late restore after close', () async {
    final repo = SlowSessions();
    final cubit = SessionCubit(repo);
    final first = cubit.start();
    await cubit.start();
    expect(repo.restores, 1);
    await cubit.close();
    repo.pending.complete(FakeSessions.teacher);
    await first;
    expect(cubit.state.account, isNull);
  });

  test(
    'restore passes bearer, parses UTF-8 and clears revoked credentials',
    () async {
      final storage = MemoryStore();
      var revoked = false;
      final client = MockClient((req) async {
        if (req.url.path.endsWith('/login')) {
          expect(req.headers['authorization'], isNull);
          return http.Response('{"token":"synthetic"}', 200);
        }
        expect(req.headers['authorization'], 'Bearer synthetic');
        expect(req.url.path, '/api/v1/me');
        if (revoked) return http.Response('{}', 401);
        return http.Response.bytes(
          utf8.encode(
            '{"user":{"email":"a@example.test"},"memberships":[{"id":"a","workspace":{"name":"Öğretmen"},"roles":["teacher"]}],"context":{"membershipId":"a","role":"teacher"}}',
          ),
          200,
        );
      });
      final api = SessionApi(
        Uri.parse('https://example.test/api/v1'),
        client,
        storage,
      );
      expect(await api.restore(), isNull);
      await api.login('a@example.test', 'synthetic-only');
      expect((await api.restore())!.memberships.single.name, 'Öğretmen');
      revoked = true;
      await expectLater(api.restore(), throwsA(Failure.expired));
      expect(storage.value, isNull);
    },
  );

  test('offline logout removes local credential and reports unconfirmed server revocation', () async {
    final store = MemoryStore()..value = 'synthetic';
    final api = SessionApi(
      Uri.parse('https://example.test'),
      MockClient((_) => throw http.ClientException('offline')),
      store,
    );
    await expectLater(api.logout(), throwsA(Failure.localLogout));
    expect(store.value, isNull);
  });
}
