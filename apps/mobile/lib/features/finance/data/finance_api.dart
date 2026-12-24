import '../../auth/data/session_api.dart';
import '../../students/domain/student_repository.dart';
import '../domain/finance.dart';

typedef _Json = Map<String, dynamic>;

class FinanceApi implements FinanceRepository {
  FinanceApi(this.api);
  final SessionApi api;
  static const path = '/finance';

  static List<_Json> _rows(dynamic list) => (list as List).cast<_Json>();
  static DateTime? _day(dynamic value) =>
      value == null ? null : DateTime.parse(value);
  static Student _student(_Json row, [_Json? price]) => Student(
    row['id'],
    row['fullName'],
    row['subject'],
    pricing: price?['pricing'] ?? 'free',
    rate: price?['rate'] ?? 0,
  );

  @override
  Future<FinanceBoard> board() async {
    final data = await api.authenticated(path);
    return FinanceBoard(
      DateTime.parse(data['today']),
      students: [
        for (final row in _rows(data['students']))
          (
            student: _student(row),
            credits: row['credits'] as int,
            balance: row['balance'] as int,
            overdue: row['overdue'] as int,
            due: _day(row['due']),
          ),
      ],
      months: [
        for (final row in _rows(data['months']))
          (
            month: DateTime.parse('${row['month']}-01'),
            charged: row['charged'] as int,
            collected: row['collected'] as int,
            weeks: (row['weeks'] as List).cast<int>(),
          ),
      ],
    );
  }

  @override
  Future<Statement> statement(String studentId) async {
    final data = await api.authenticated('$path/students/$studentId');
    return Statement(
      _student(data['student'], data['price']),
      credits: data['credits'],
      balance: data['balance'],
      overdue: data['overdue'],
      due: _day(data['due']),
      lines: [
        for (final row in _rows(data['lines']))
          (
            id: row['id'] as String,
            kind: LineKind.values.byName(row['kind']),
            day: DateTime.parse(row['day']),
            title: row['title'] as String,
            amount: row['amount'] as int,
            credits: row['credits'] as int,
            left: row['left'] as int?,
            // Absent for a guardian.
            note: row['note'] as String? ?? '',
            method: switch (row['method']) {
              final String name => PaymentMethod.values.byName(name),
              _ => null,
            },
            voided: row['voided'] as bool? ?? false,
            reason: row['reason'] as String? ?? '',
          ),
      ],
    );
  }

  @override
  Future<void> save(
    FinanceAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  ) async {
    await api.authenticated(
      switch (action) {
        FinanceAction.addEntry => '$path/entries',
        FinanceAction.voidEntry => '$path/entries/$id/void',
        FinanceAction.setPrice => '$path/students/$id/price',
      },
      body: {...fields, 'key': key},
    );
  }
}
