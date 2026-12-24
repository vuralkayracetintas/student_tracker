import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/student_avatar.dart';
import '../../../design_system/teacher_navigation.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/finance.dart';
import 'finance_bloc.dart';
import 'statement_view.dart';

part 'finance_forms.dart';

enum _View {
  home,
  ledger,
  student,
  packages,
  moves,
  payment,
  package,
  period,
  price,
  expenses,
  expenseAdd,
  reports,
}

class FinancePage extends StatefulWidget {
  const FinancePage({super.key, this.studentId});

  /// Set when opened from a student's profile.
  final String? studentId;
  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  late final bloc = context.read<FinanceBloc>();
  late _View view = widget.studentId == null ? _View.home : _View.student;
  late String? studentId = widget.studentId;
  DateTime? month;
  int draft = 0;
  final parents = <_View, _View>{};
  AppLocalizations get s => AppLocalizations.of(context);
  AppColors get c => AppColors.of(context);

  static const _forms = {
    _View.payment,
    _View.package,
    _View.period,
    _View.price,
    _View.expenseAdd,
  };

  void show(_View next) {
    if (bloc.state.failure != null && bloc.state.board != null) {
      bloc.add(const DismissFinance());
    }
    setState(() => view = next);
  }

  /// Opens a screen that returns to this one.
  void open(_View next) {
    parents[next] = view;
    show(next);
  }

  void openStudent(String id) {
    studentId = id;
    open(_View.student);
    bloc.add(OpenFinance(id));
  }

  /// D37 without a chosen student.
  void openPayment() {
    studentId = null;
    open(_View.payment);
  }

  void choose(String id) {
    setState(() {
      // A note or an amount written for one student is not kept for another.
      if (studentId != null) draft++;
      studentId = id;
    });
    bloc.add(OpenFinance(id));
  }

  _View get parent => parents[view] ?? _View.home;

  void back() {
    if (bloc.state.busy && bloc.state.board != null) return;
    if (view == _View.home || view == _View.student && parents[view] == null) {
      context.read<SessionCubit>().back();
    } else {
      show(parent);
    }
  }

  void listen(BuildContext context, FinanceState state) {
    if (state.busy) return;
    if (state.failure == Failure.expired ||
        state.failure == Failure.forbidden) {
      context.read<SessionCubit>().accessLost(state.failure!);
    } else if (state.saved && _forms.contains(view)) {
      show(parent);
    }
  }

  String get title => switch (view) {
    _View.home => s.finHome,
    _View.ledger => s.finTracking,
    _View.student => s.finStudent,
    _View.packages => s.finPackage,
    _View.moves => s.finLessonMoves,
    _View.payment => s.finAddPayment,
    _View.package => s.finNewPackage,
    _View.period => s.finAddPeriod,
    _View.price => s.finPricing,
    _View.expenses => s.finExpenses,
    _View.expenseAdd => s.finAddExpense,
    _View.reports => s.finReports,
  };

  Color get rays => switch (view) {
    _View.ledger || _View.price => c.sun,
    _View.expenses || _View.expenseAdd => c.pink,
    _View.home || _View.payment || _View.reports => c.mint,
    _ => c.lavender,
  };

  String message(FinanceState state) => state.recheck
      ? s.classRecheck
      : switch (state.failure!) {
          Failure.conflict => s.finConflict,
          Failure.notFound => s.studentMissing,
          Failure.storage => s.finStorage,
          final other => failureText(s, other),
        };

  @override
  Widget build(BuildContext context) => BlocConsumer<FinanceBloc, FinanceState>(
    listener: listen,
    builder: (context, state) {
      final board = state.board;
      final statement = state.statement;
      final perStudent = switch (view) {
        _View.student ||
        _View.packages ||
        _View.moves ||
        _View.package ||
        _View.period ||
        _View.price => true,
        _ => false,
      };
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) back();
        },
        child: AccountLayout(
          key: ValueKey(view),
          title: title,
          rays: rays,
          caption: perStudent
              ? statement?.student.fullName ?? s.teacher
              : s.teacher,
          onBack: back,
          busy: state.busy && board != null,
          action: switch (view) {
            _View.ledger when board != null => AccountAction(
              s.finAddPayment,
              openPayment,
            ),
            _View.packages when statement != null => AccountAction(
              s.finNewPackage,
              () => open(_View.package),
            ),
            _View.expenses when board != null && state.expenses != null =>
              AccountAction(s.finAddExpense, () => open(_View.expenseAdd)),
            _ => null,
          },
          bottom:
              _forms.contains(view) ||
                  view == _View.ledger ||
                  view == _View.packages ||
                  view == _View.expenses ||
                  MediaQuery.viewInsetsOf(context).bottom > 0
              ? null
              : SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: TeacherNavigation(wallet: true),
                    ),
                  ),
                ),
          children: [
            if (state.busy && board == null)
              LinearProgressIndicator(semanticsLabel: s.waiting),
            if (state.failure != null) ...[
              Text(
                message(state),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => bloc.add(state.retry!),
                  child: Text(
                    state.retry is OpenFinance ? s.classReload : s.retry,
                  ),
                ),
              ),
            ],
            if (board != null)
              if (perStudent) ...[
                if (statement != null) ...studentView(state, statement),
              ] else
                ...switch (view) {
                  _View.home => home(state, board),
                  _View.ledger => ledger(board),
                  _View.payment => payment(state, board),
                  _View.expenses => expenses(state),
                  _View.expenseAdd => [_ExpenseForm(board.today)],
                  _ => reports(state, board),
                },
            const SizedBox(height: 16),
          ],
        ),
      );
    },
  );

  List<Widget> home(FinanceState state, FinanceBoard board) {
    final total = board.month(board.today);
    final spent = expensesIn(state.expenses ?? const [], board.today);
    return [
      _WeekCard(total, board.today),
      AccountSection(
        s.finSummary(DateFormat('MMMM', 'tr').format(board.today)),
      ),
      AccountTile(
        '${s.finPending} · ${money(board.outstanding)}',
        s.finChargedTotal(money(total.charged)),
        Icons.schedule,
        c.mint,
        () => open(_View.ledger),
        compact: true,
      ),
      AccountTile(
        state.expenses == null
            ? s.finExpenses
            : '${s.finExpense} · ${money(spent)}',
        state.expenses == null ? s.finStorage : s.finExpenseInfo,
        Icons.remove_rounded,
        c.pink,
        () => open(_View.expenses),
        compact: true,
      ),
      AccountTile(
        '${s.finNet} · ${net(state, total, spent)}',
        s.finOpenReport,
        Icons.insert_chart_outlined,
        c.sun,
        () => open(_View.reports),
        compact: true,
      ),
      AccountTile(
        s.finAddPaymentTile,
        s.finAddPaymentInfo,
        Icons.add_rounded,
        c.lavender,
        openPayment,
        compact: true,
      ),
      Text(s.finOutside),
    ];
  }

  /// Unknown while the expenses of this device cannot be read.
  String net(FinanceState state, MonthTotal total, int spent) =>
      state.expenses == null ? '—' : money(total.collected - spent);

  List<Widget> ledger(FinanceBoard board) => [
    AccountBanner(
      s.finPendingTotal,
      money(board.outstanding),
      compact: true,
      color: c.sun,
      trailing: const TrendArt(),
    ),
    AccountSection(s.finAccounts),
    if (board.students.isEmpty) Text(s.noStudents),
    for (final row in board.byUrgency)
      AccountTile(
        '${row.student.fullName} · ${row.student.subject}',
        [
          if (row.balance > 0)
            money(row.balance)
          else if (row.balance < 0)
            '${s.finAdvance} ${money(-row.balance)}'
          else
            s.finNoDebt,
          if (row.balance > 0) ?dueText(s, row.due, board.today),
          if (row.credits > 0) s.finLessonsLeft(row.credits),
        ].join(' · '),
        Icons.person_outline,
        c.mint,
        () => openStudent(row.student.id),
        leading: StudentAvatar(
          row.student.fullName,
          row.overdue > 0
              ? c.pink
              : row.balance > 0
              ? c.sun
              : c.mint,
        ),
      ),
    Text(s.finLateRule),
  ];

  /// Shown above a draft whose earlier answer was lost.
  /// Lists every entry, because the lost one may carry an earlier day.
  List<Widget> stored(FinanceState state, Statement v) => [
    if (state.recheck) ...[
      if (v.lines.every((l) => l.kind == LineKind.lesson)) Text(s.finNoMoves),
      for (final line in v.lines)
        if (line.kind != LineKind.lesson) LineTile(line),
      const SizedBox(height: 12),
    ],
  ];

  List<Widget> studentView(FinanceState state, Statement v) => switch (view) {
    _View.moves => [
      AccountSection(s.finPackageUse),
      if (v.packageMoves.isEmpty) Text(s.finNoMoves),
      for (final line in v.packageMoves) LineTile(line, left: line.left),
    ],
    _View.packages => packages(v),
    _View.package || _View.period => [
      ...stored(state, v),
      _EntryForm(
        view == _View.package ? LineKind.package : LineKind.period,
        v,
        state.board!.today,
        key: const ValueKey('entry'),
      ),
    ],
    _View.price => [_PriceForm(v)],
    _ => [
      BalanceBanner(v),
      AccountTile(
        s.finAddPayment,
        s.finAddPaymentInfo,
        Icons.payments_outlined,
        c.mint,
        () => open(_View.payment),
      ),
      AccountTile(
        s.finPackage,
        s.finCreditsLeft(v.credits),
        Icons.confirmation_number_outlined,
        c.sun,
        () => open(_View.packages),
      ),
      AccountTile(
        s.finAddPeriod,
        s.finPeriodInfo,
        Icons.date_range_outlined,
        c.lavender,
        () => open(_View.period),
      ),
      AccountTile(
        s.finPricing,
        priceText(v),
        Icons.sell_outlined,
        c.pink,
        () => open(_View.price),
      ),
      AccountSection(s.finMoves),
      if (v.lines.isEmpty) Text(s.finNoMoves),
      for (final line in v.lines)
        LineTile(
          line,
          onTap: line.voided || line.kind == LineKind.lesson
              ? null
              : () => cancel(v, line),
        ),
      Text(s.finVoidInfo),
    ],
  };

  /// D37. The student can be changed here.
  List<Widget> payment(FinanceState state, FinanceBoard board) {
    final v = state.statement?.student.id == studentId ? state.statement : null;
    return [
      if (v != null) ...stored(state, v),
      _EntryForm(
        LineKind.payment,
        v,
        board.today,
        key: ValueKey(('entry', draft)),
        students: board.students,
        studentId: studentId,
        onStudent: choose,
      ),
    ];
  }

  /// D39.
  List<Widget> packages(Statement v) => [
    AccountBanner(
      v.student.fullName,
      s.finLessonsLeft(v.credits),
      compact: true,
      color: c.lavender,
      trailing: StudentAvatar(v.student.fullName, c.mint, large: true),
    ),
    AccountSection(s.finPackageOfSubject(v.student.subject)),
    if (v.used + v.credits > 0)
      AccountTile(
        s.finUsedOf(v.used, v.used + v.credits),
        s.finUsedInfo,
        Icons.calendar_today_outlined,
        c.lavender,
        null,
      ),
    if (v.lastPackage case final last?)
      AccountTile(
        money(last.amount),
        '${s.finLastPackage} · ${s.finPackageOf(last.credits)} · '
        '${financeDay(last.day)}',
        Icons.check_rounded,
        c.mint,
        null,
      ),
    AccountTile(
      s.finPricing,
      priceText(v),
      Icons.account_balance_wallet_outlined,
      c.sun,
      () => open(_View.price),
    ),
    AccountTile(
      s.finLessonMoves,
      s.finPackageUse,
      Icons.schedule,
      c.pink,
      () => open(_View.moves),
    ),
  ];

  String priceText(Statement v) => [
    priceLabels(s)[v.student.pricing]!,
    if (v.student.rate > 0) money(v.student.rate),
  ].join(' · ');

  Future<void> cancel(Statement v, LedgerLine line) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _VoidDialog(money(line.amount)),
    );
    if (reason != null && mounted) {
      bloc.add(
        SaveFinance(FinanceAction.voidEntry, v.student.id, {
          'reason': reason,
        }, id: line.id),
      );
    }
  }

  List<Widget> expenses(FinanceState state) {
    final items = state.expenses;
    return [
      Text(s.finDeviceOnly),
      const SizedBox(height: 12),
      if (items == null)
        Text(s.finStorage)
      else ...[
        if (items.isEmpty) Text(s.finNoExpenses),
        for (final e in items)
          Row(
            children: [
              Expanded(
                child: AccountTile(
                  e.title.isEmpty ? expenseLabels(s)[e.kind]! : e.title,
                  [
                    financeDay(e.day),
                    if (e.title.isNotEmpty) expenseLabels(s)[e.kind]!,
                    money(e.amount),
                  ].join(' · '),
                  Icons.north_east_rounded,
                  c.pink,
                  null,
                  compact: true,
                ),
              ),
              IconButton(
                tooltip: s.practiceRemove,
                onPressed: () => removeExpense(e),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
      ],
    ];
  }

  Future<void> removeExpense(Expense e) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.practiceRemoveAsk),
        content: Text('${financeDay(e.day)} · ${money(e.amount)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.practiceKeep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.practiceRemove),
          ),
        ],
      ),
    );
    if (sure == true && mounted) bloc.add(RemoveExpense(e.id));
  }

  List<Widget> reports(FinanceState state, FinanceBoard board) {
    final current = month ?? DateTime(board.today.year, board.today.month);
    final total = board.month(current);
    final items = (state.expenses ?? const <Expense>[]).where(
      (e) => e.day.year == current.year && e.day.month == current.month,
    );
    final spent = expensesIn(items, current);
    void move(int by) =>
        setState(() => month = DateTime(current.year, current.month + by));
    return [
      Row(
        children: [
          IconButton(
            tooltip: s.ddPrev,
            onPressed: () => move(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              DateFormat('MMMM yyyy', 'tr').format(current),
              textAlign: TextAlign.center,
              style: AppType.body(17, 23, c.ink),
            ),
          ),
          IconButton(
            tooltip: s.ddNext,
            onPressed: () => move(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      const SizedBox(height: 10),
      AccountBanner(
        s.finNet,
        net(state, total, spent),
        compact: true,
        trailing: const TrendArt(),
      ),
      const SizedBox(height: 14),
      AccountTile(
        s.finCharged,
        money(total.charged),
        Icons.receipt_long_outlined,
        c.lavender,
        null,
      ),
      AccountTile(
        s.finIncome,
        money(total.collected),
        Icons.south_west_rounded,
        c.mint,
        null,
      ),
      AccountTile(
        s.finExpenses,
        state.expenses == null ? s.finStorage : money(spent),
        Icons.north_east_rounded,
        c.pink,
        null,
      ),
      if (items.isNotEmpty) AccountSection(s.finByKind),
      for (final kind in ExpenseKind.values)
        if (items.any((e) => e.kind == kind))
          AccountTile(
            expenseLabels(s)[kind]!,
            money(expensesIn(items.where((e) => e.kind == kind), current)),
            Icons.label_outline_rounded,
            c.sun,
            null,
            compact: true,
          ),
      Text(s.finNetInfo),
    ];
  }
}

/// What was collected in each week of this month.
class _WeekCard extends StatelessWidget {
  const _WeekCard(this.total, this.today);
  final MonthTotal total;
  final DateTime today;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final days = DateTime(today.year, today.month + 1, 0).day;
    final weeks = total.weeks.take(days > 28 ? 5 : 4).toList();
    final top = weeks.fold(1, (max, v) => v > max ? v : max);
    final current = (today.day - 1) ~/ 7;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.edge),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.finWeekly, style: AppType.body(15, 20, c.ink)),
                  Text(
                    money(total.collected),
                    style: AppType.display(30, 36, c.ink),
                  ),
                ],
              ),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.mint,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Text(
                    DateFormat('MMMM yyyy', 'tr').format(today),
                    style: AppType.body(14, 18, c.cardInk),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, value) in weeks.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    label: '${s.finWeek(i + 1)}: ${money(value)}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        FittedBox(
                          child: Text(
                            NumberFormat.compact(locale: 'tr')
                                .format(value / 100),
                            style: AppType.body(13, 18, c.ink),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 6 + 40 * value / top,
                          decoration: BoxDecoration(
                            color: i == current ? c.mint : c.soft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          child: Text(
                            s.finWeek(i + 1),
                            style: AppType.body(13, 18, c.muted, bold: false),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
