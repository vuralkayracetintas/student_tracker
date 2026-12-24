import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/finance.dart';

/// Expenses stay encrypted on this device, also after signing out.
class SecureExpenseStore implements ExpenseStore {
  const SecureExpenseStore();
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  static String _key(String area) => 'dd.expenses.v1.$area';

  @override
  Future<List<Expense>> read(String area) async =>
      decodeExpenses(await _storage.read(key: _key(area)));

  @override
  Future<void> write(String area, List<Expense> items) =>
      _storage.write(key: _key(area), value: encodeExpenses(items));
}

String encodeExpenses(List<Expense> items) => jsonEncode([
  for (final e in items)
    {
      'id': e.id,
      'kind': e.kind.name,
      'title': e.title,
      'amount': e.amount,
      'day': e.day.toIso8601String().substring(0, 10),
    },
]);

/// Throws on unreadable data so that it is never replaced by an empty list.
List<Expense> decodeExpenses(String? text) => [
  if (text != null)
    for (final row in (jsonDecode(text) as List).cast<Map<String, dynamic>>())
      (
        id: row['id'] as String,
        kind: ExpenseKind.values.byName(row['kind']),
        title: row['title'] as String,
        amount: row['amount'] as int,
        day: DateTime.parse(row['day']),
      ),
];
