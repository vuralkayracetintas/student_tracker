import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../account/domain/account.dart';
import '../domain/session_repository.dart';

abstract interface class SessionStore {
  Future<String?> read();
  Future<void> save(String? value);
}

class SecureSessionStore implements SessionStore {
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  static const _key = 'dd.session.v1';

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> save(String? value) => value == null
      ? _storage.delete(key: _key)
      : _storage.write(key: _key, value: value);
}

class SessionApi implements SessionRepository {
  SessionApi(this.base, this.client, this.store);

  factory SessionApi.configured() {
    const url = String.fromEnvironment('DD_API_URL');
    final local = defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    return SessionApi(
      Uri.parse(url.isEmpty && kDebugMode ? 'http://$local:3000/api/v1' : url),
      http.Client(),
      SecureSessionStore(),
    );
  }

  final Uri base;
  final http.Client client;
  final SessionStore store;

  Future<T> _storage<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (_) {
      throw Failure.storage;
    }
  }

  Future<void> _clearRejectedToken(String rejected) async {
    // Retry a transient read failure. Never delete an unverified newer login.
    for (var attempt = 0; attempt < 2; attempt++) {
      final String? current;
      try {
        current = await store.read();
      } catch (_) {
        continue;
      }
      if (current == rejected) {
        try {
          await store.save(null);
        } catch (_) {
          // The server rejects it even if local deletion fails.
        }
      }
      return;
    }
  }

  Future<Map<String, dynamic>> _send(
    String path, {
    Map<String, Object?>? body,
    Map<String, String>? query,
    String? token,
    String method = 'POST',
  }) async {
    final local =
        kDebugMode &&
        base.scheme == 'http' &&
        const {'localhost', '127.0.0.1', '10.0.2.2'}.contains(base.host);
    if ((!local && base.scheme != 'https') ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment) {
      throw Failure.unavailable;
    }
    final req = http.Request(
      method,
      base.replace(
        path: base.path.replaceFirst(RegExp(r'/$'), '') + path,
        queryParameters: query,
      ),
    )..followRedirects = false;
    req.headers['Content-Type'] = 'application/json';
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    if (body != null) req.body = jsonEncode(body);
    final http.Response response;
    try {
      response = await client
          .send(req)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 12));
    } catch (_) {
      throw Failure.offline;
    }
    final status = response.statusCode;
    if (status == 401 && token != null) {
      // A confirmed invalid session must not keep protected content visible.
      if (path != '/auth/logout') await _clearRejectedToken(token);
      throw Failure.expired;
    }
    if (status == 409 && path.startsWith('/lessons/')) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is Map && data['code'] == 'PACKAGE_EMPTY') {
          final ids = data['lessonIds'];
          if (ids is List && ids.every((e) => e is String)) {
            throw PackageEmptyFailure(ids.cast<String>());
          }
          throw Failure.packageEmpty;
        }
        throw switch (data) {
          {'code': 'DURATION_REQUIRED'} => Failure.durationRequired,
          _ => Failure.conflict,
        };
      } on FormatException {
        throw Failure.conflict;
      }
    }
    if (status < 200 || status >= 300) {
      throw switch (status) {
        400
            when path == '/auth/password/reset' ||
                path == '/auth/verify-email' =>
          Failure.code,
        400 => Failure.invalid,
        401 => Failure.credentials,
        403 => Failure.forbidden,
        404 => Failure.notFound,
        409 => Failure.conflict,
        429 => Failure.limit,
        _ => Failure.unavailable,
      };
    }
    if (response.bodyBytes.isEmpty) return {};
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<String> _token() async =>
      await _storage<String?>(store.read) ?? (throw Failure.expired);

  final _changes = StreamController<String>.broadcast();

  /// The path of each write that the server accepted.
  Stream<String> get changes => _changes.stream;

  Future<Map<String, dynamic>> authenticated(
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    final result = await _send(
      path,
      method: body == null ? 'GET' : 'POST',
      query: query,
      body: body,
      token: await _token(),
    );
    if (body != null) _changes.add(path);
    return result;
  }

  @override
  Future<Account?> restore() async {
    final token = await _storage(store.read);
    if (token == null) return null;
    final json = await _send('/me', method: 'GET', token: token);
    final list = <Membership>[];
    final roles = Role.values.asNameMap();
    for (final m in json['memberships'] as List) {
      final known = (m['roles'] as List)
          .map((r) => roles[r])
          .whereType<Role>()
          .toList();
      if (known.isNotEmpty) {
        list.add(Membership(m['id'], m['workspace']['name'], known));
      }
    }
    final selected = json['context'];
    final role = roles[selected?['role']];
    return Account(
      json['user']['email'],
      list,
      role == null
          ? null
          : (membershipId: selected['membershipId'] as String, role: role),
      links: [
        for (final student in json['linkedStudents'] as List? ?? const [])
          (
            fullName: student['fullName'] as String,
            subject: student['subject'] as String,
          ),
      ],
    );
  }

  @override
  Future<void> login(String email, String password) async {
    final data = await _send(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    final token = data['token'] as String;
    try {
      await _storage(() => store.save(token));
    } on Failure {
      try {
        await _send('/auth/logout', token: token);
      } catch (_) {}
      rethrow;
    }
  }

  @override
  Future<void> register(String email, String password) async {
    await _send('/auth/register', body: {'email': email, 'password': password});
  }

  @override
  Future<void> verify(String code, String password) async {
    await _send(
      '/auth/verify-email',
      body: {'code': code, 'password': password},
    );
  }

  @override
  Future<void> forgot(String email) async {
    await _send('/auth/password/forgot', body: {'email': email});
  }

  @override
  Future<void> reset(String code, String password) async {
    await _send(
      '/auth/password/reset',
      body: {'code': code, 'password': password},
    );
  }

  @override
  Future<void> createWorkspace(String name) async {
    await _send('/workspaces', token: await _token(), body: {'name': name});
  }

  @override
  Future<void> select(Choice choice) async {
    await _send(
      '/me/context',
      method: 'PUT',
      token: await _token(),
      body: {'membershipId': choice.membershipId, 'role': choice.role.name},
    );
  }

  @override
  Future<void> logout() async {
    String? token;
    var readFailed = false;
    var cleared = false;
    try {
      token = await store.read();
    } catch (_) {
      readFailed = true;
    }
    try {
      await store.save(null);
      cleared = true;
    } catch (_) {
      // Still revoke a readable token, even if local deletion failed.
    }
    var confirmed = !readFailed;
    if (token != null) {
      try {
        await _send('/auth/logout', token: token);
      } catch (error) {
        confirmed = error == Failure.expired;
      }
    }
    if (!cleared) throw Failure.incompleteLogout;
    if (!confirmed) throw Failure.localLogout;
  }
}
