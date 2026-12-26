import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_tracker/features/auth/data/session_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const key = 'dd.session.v1', other = 'dd.expenses.v1.a';
  const keychain = FlutterSecureStorage();
  late Directory root;
  // Deleting the app removes this folder, but not the keychain.
  Directory files() => Directory('${root.path}/support');
  SecureSessionStore start() => SecureSessionStore(files: () async => files());

  setUp(() {
    root = Directory.systemTemp.createTempSync('dd-store-');
    FlutterSecureStorage.setMockInitialValues({key: 'old', other: 'kept'});
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    root.deleteSync(recursive: true);
  });

  test('a new installation on iOS drops only the old session', () async {
    expect(await start().read(), isNull);
    expect(await keychain.read(key: key), isNull);
    expect(await keychain.read(key: other), 'kept');
  });

  test('a session survives restarts but not a reinstallation', () async {
    await start().save('new');
    expect(await start().read(), 'new');
    expect(await start().read(), 'new');
    files().deleteSync(recursive: true);
    expect(await start().read(), isNull);
  });

  test('calls at the same time do not drop a session just saved', () async {
    final store = start();
    await Future.wait([store.read(), store.save('new'), store.read()]);
    expect(await store.read(), 'new');
    expect(await start().read(), 'new');
  });

  test('without the folder nothing opens, and a retry works', () async {
    var broken = true;
    final store = SecureSessionStore(
      files: () async => broken ? throw const FileSystemException() : files(),
    );
    await expectLater(store.read(), throwsA(isA<FileSystemException>()));
    await expectLater(store.save('new'), throwsA(isA<FileSystemException>()));
    broken = false;
    expect(await store.read(), isNull);
  });

  test('Android removes its storage itself and needs no mark', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(await start().read(), 'old');
    expect(files().existsSync(), isFalse);
  });
}
