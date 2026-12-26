import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

abstract interface class SessionStore {
  Future<String?> read();
  Future<void> save(String? value);
}

/// Keeps the session in the secure storage of the device.
///
/// The iOS keychain outlives the app. Its files do not, so a missing [_mark]
/// means a new installation, which must not open the session of an old one.
/// Expenses and calendar choices are left alone: expenses exist nowhere else,
/// and both appear only after their owner signs in.
class SecureSessionStore implements SessionStore {
  SecureSessionStore({this.files = getApplicationSupportDirectory});

  final Future<Directory> Function() files;
  Future<void>? _checked;

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  static const _key = 'dd.session.v1';
  static const _mark = 'dd.installed.v1';

  @override
  Future<String?> read() async {
    await _check();
    return _storage.read(key: _key);
  }

  @override
  Future<void> save(String? value) async {
    if (value == null) return _storage.delete(key: _key);
    // Marks the installation first, or the next start would drop this session.
    await _check();
    await _storage.write(key: _key, value: value);
  }

  /// Once per start. A failure is not remembered, so the next call retries.
  Future<void> _check() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await (_checked ??= _dropOldSession());
    } catch (_) {
      _checked = null;
      rethrow;
    }
  }

  Future<void> _dropOldSession() async {
    final mark = File('${(await files()).path}/$_mark');
    if (await mark.exists()) return;
    // The mark comes last: an interrupted start deletes again.
    await _storage.delete(key: _key);
    await mark.create(recursive: true);
  }
}
