import '../../students/domain/student_repository.dart';

/// All amounts are whole kuruş. Money is never kept as a floating point number.
enum LineKind { lesson, package, period, payment }

enum PaymentMethod { cash, transfer, card, other }

typedef LedgerLine = ({
  String id,
  LineKind kind,
  DateTime day,
  String title,
  int amount,
  int credits,
  int? left,
  String note,
  PaymentMethod? method,
  bool voided,
  String reason,
});
typedef StudentBalance = ({
  Student student,
  int credits,
  int balance,
  int overdue,
  DateTime? due,
});

/// [weeks] holds what was collected on days 1-7, 8-14, 15-21, 22-28 and 29-31.
typedef MonthTotal = ({
  DateTime month,
  int charged,
  int collected,
  List<int> weeks,
});

/// Whole days since [due], never negative.
int daysLate(DateTime? due, DateTime today) => due == null || due.isAfter(today)
    ? 0
    : DateTime.utc(
        today.year,
        today.month,
        today.day,
      ).difference(DateTime.utc(due.year, due.month, due.day)).inDays;

class FinanceBoard {
  const FinanceBoard(
    this.today, {
    this.students = const [],
    this.months = const [],
  });
  final DateTime today;
  final List<StudentBalance> students;
  final List<MonthTotal> months;

  int get outstanding =>
      students.fold(0, (sum, s) => sum + (s.balance > 0 ? s.balance : 0));
  int get overdue => students.fold(0, (sum, s) => sum + s.overdue);

  /// Overdue first, then the largest debt.
  List<StudentBalance> get byUrgency => [...students]
    ..sort((a, b) {
      final late = b.overdue.compareTo(a.overdue);
      return late != 0 ? late : b.balance.compareTo(a.balance);
    });
  MonthTotal month(DateTime month) => months.firstWhere(
    (m) => m.month == DateTime(month.year, month.month),
    orElse: () => (
      month: DateTime(month.year, month.month),
      charged: 0,
      collected: 0,
      weeks: const [0, 0, 0, 0, 0],
    ),
  );
}

class Statement {
  const Statement(
    this.student, {
    this.credits = 0,
    this.balance = 0,
    this.overdue = 0,
    this.due,
    this.lines = const [],
  });
  final Student student;
  final int credits, balance, overdue;
  final DateTime? due;
  // Newest first.
  final List<LedgerLine> lines;

  /// Lessons already taken from packages.
  int get used => lines.fold(
    0,
    (sum, l) => sum + (!l.voided && l.credits < 0 ? -l.credits : 0),
  );
  LedgerLine? get lastPackage =>
      lines.where((l) => l.kind == LineKind.package && !l.voided).firstOrNull;

  Iterable<LedgerLine> get packageMoves =>
      lines.where((l) => l.credits != 0 && !l.voided);
}

enum ExpenseKind { rent, material, travel, other }

/// Kept only on this device. It is never part of a request.
typedef Expense = ({
  String id,
  ExpenseKind kind,
  String title,
  int amount,
  DateTime day,
});

int expensesIn(Iterable<Expense> items, DateTime month) => items
    .where((e) => e.day.year == month.year && e.day.month == month.month)
    .fold(0, (sum, e) => sum + e.amount);

const maxAmount = 100000000;

/// Reads "1250", "1.250" and "1.250,50" as kuruş. Returns null when unclear.
int? parseMoney(String input) {
  final text = input.trim();
  final grouped = RegExp(r'^\d{1,3}(\.\d{3}){1,3}(,\d{1,2})?$').hasMatch(text);
  final plain = RegExp(r'^\d{1,9}([.,]\d{1,2})?$').hasMatch(text);
  if (!grouped && !plain) return null;
  final parts = (grouped ? text.replaceAll('.', '') : text).split(
    RegExp('[.,]'),
  );
  final value =
      int.parse(parts[0]) * 100 +
      (parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0);
  return value > 0 && value <= maxAmount ? value : null;
}

/// The form [parseMoney] reads back unchanged: "1250" or "1250,50".
String moneyText(int kurus) => kurus % 100 == 0
    ? '${kurus ~/ 100}'
    : '${kurus ~/ 100},${'${kurus % 100}'.padLeft(2, '0')}';

enum FinanceAction { addEntry, voidEntry, setPrice }

abstract interface class FinanceRepository {
  Future<FinanceBoard> board();
  Future<Statement> statement(String studentId);
  Future<void> save(
    FinanceAction action,
    String? id,
    Map<String, Object> fields,
    String key,
  );
}

/// One list per teaching area on this device.
abstract interface class ExpenseStore {
  Future<List<Expense>> read(String area);
  Future<void> write(String area, List<Expense> items);
}
