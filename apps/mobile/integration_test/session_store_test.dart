import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:student_tracker/features/auth/data/session_store.dart';

/// The real keychain of an iOS simulator. Needs no server. Run it once with
/// DD_KEEP=true, delete the app, then run it with DD_REINSTALLED=true.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const reinstalled = bool.fromEnvironment('DD_REINSTALLED');
  testWidgets('a session ends with the installation', (tester) async {
    const keychain = FlutterSecureStorage(
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.unlocked_this_device,
      ),
    );
    if (reinstalled) {
      // iOS has kept it, so the store is what removes it.
      expect(await keychain.read(key: 'dd.session.v1'), 'synthetic');
      expect(await SecureSessionStore().read(), isNull);
      expect(await keychain.read(key: 'dd.session.v1'), isNull);
    }
    await SecureSessionStore().save('synthetic');
    expect(await SecureSessionStore().read(), 'synthetic');
    if (!const bool.fromEnvironment('DD_KEEP')) {
      await SecureSessionStore().save(null);
      expect(await SecureSessionStore().read(), isNull);
    }
  });
}
