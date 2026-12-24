import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:student_tracker/features/finance/data/secure_expense_store.dart';
import 'package:student_tracker/features/finance/domain/finance.dart';

/// The real secure storage of a device. Needs no server.
/// Run twice with DD_KEEP=true, then DD_EXPECT=true, to cover a restart.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const store = SecureExpenseStore(), area = 'integration-test';
  const keep = bool.fromEnvironment('DD_KEEP'),
      expected = bool.fromEnvironment('DD_EXPECT');
  final items = <Expense>[
    (
      id: '1',
      kind: ExpenseKind.material,
      title: 'Örnek gider',
      amount: 12550,
      day: DateTime(2026, 12, 24),
    ),
  ];
  testWidgets('expenses are kept in secure storage by area', (tester) async {
    if (!expected) {
      await store.write(area, const []);
      await store.write(area, items);
    }
    expect(await const SecureExpenseStore().read(area), items);
    expect(await store.read('another-area'), isEmpty);
    if (!keep) {
      await store.write(area, const []);
      expect(await store.read(area), isEmpty);
    }
  });
}
