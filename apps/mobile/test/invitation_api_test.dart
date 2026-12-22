import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:student_tracker/features/auth/data/session_api.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';
import 'package:student_tracker/features/invitations/presentation/join_cubit.dart';
import 'package:student_tracker/features/invitations/data/invitation_api.dart';
import 'package:student_tracker/features/invitations/domain/invitation_repository.dart';

class _Store implements SessionStore {
  @override
  Future<String?> read() async => 'synthetic';
  @override
  Future<void> save(String? value) async {}
}

void main() {
  for (final status in [500, 502, 504]) {
    test(
      'HTTP $status permits preview retry but blocks acceptance replay',
      () async {
        var previews = 0;
        var accepts = 0;
        final client = MockClient((req) async {
          if (req.url.path.endsWith('/preview')) {
            if (++previews == 1) return http.Response('Unavailable', status);
            return http.Response('{"workspace":"Test","role":"guardian"}', 200);
          }
          accepts++;
          return http.Response('Unavailable', status);
        });
        final flow = JoinCubit(
          InvitationApi(
            SessionApi(
              Uri.parse('https://example.test/api/v1'),
              client,
              _Store(),
            ),
          ),
        );
        addTearDown(flow.close);
        const code = 'ABCD2345EFGH6789';
        await flow.submit(code);
        expect(flow.state.error, Failure.unavailable);
        expect(flow.state.refreshRequired, isFalse);
        await flow.submit(code);
        expect(flow.state.preview?.role, InviteRole.guardian);
        await flow.submit(code);
        expect(flow.state.refreshRequired, isTrue);
        expect(flow.state.joined, isFalse);
        flow.edit();
        await flow.submit(code);
        expect(previews, 2);
        expect(accepts, 1);
      },
    );
  }

  test(
    'bearer, code only in POST body, strict role and boolean revoke intent',
    () async {
      const code = 'ABCD2345EFGH6789';
      const email = 'test@example.test';
      const row = {
        'id': 'i',
        'role': 'student',
        'email': email,
        'linked': false,
        'expiresAt': '2026-12-23T01:00:00Z',
      };
      final requests = <http.Request>[];
      final client = MockClient((req) async {
        requests.add(req);
        expect(req.headers['authorization'], 'Bearer synthetic');
        expect(req.url.hasQuery, isFalse);
        expect(req.url.toString(), isNot(contains(code)));
        if (req.method == 'GET') {
          return http.Response(
            jsonEncode({
              'items': [row],
            }),
            200,
          );
        }
        if (req.url.path.endsWith('/preview')) {
          return http.Response(
            jsonEncode({'workspace': 'Alan', 'role': 'student'}),
            200,
          );
        }
        if (req.url.path.endsWith('/invitations')) {
          return http.Response(
            jsonEncode({'invitation': row, 'code': code}),
            201,
          );
        }
        return http.Response('', 204);
      });
      final api = InvitationApi(
        SessionApi(Uri.parse('https://example.test/api/v1'), client, _Store()),
      );
      expect((await api.create('a', InviteRole.student, email)).code, code);
      final invitation = (await api.list('a')).single;
      expect((await api.preview(code)).role, InviteRole.student);
      await api.accept(code);
      await api.revoke('a', invitation);
      expect(jsonDecode(requests[0].body), {'email': email, 'role': 'student'});
      for (final req in requests.sublist(2, 4)) {
        expect(req.method, 'POST');
        expect(jsonDecode(req.body), {'code': code});
      }
      expect(requests.last.url.path, '/api/v1/students/a/invitations/i/revoke');
      expect(jsonDecode(requests.last.body), {'linked': false});
    },
  );
}
