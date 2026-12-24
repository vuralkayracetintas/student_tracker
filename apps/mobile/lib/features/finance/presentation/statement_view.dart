import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/student_avatar.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/finance.dart';

String money(int kurus) {
  final format = NumberFormat(kurus % 100 == 0 ? '#,##0' : '#,##0.00', 'tr');
  return '${format.format(kurus / 100)} TL';
}

Map<PaymentMethod, String> methodLabels(AppLocalizations s) => {
  PaymentMethod.cash: s.finCash,
  PaymentMethod.transfer: s.finTransfer,
  PaymentMethod.card: s.finCard,
  PaymentMethod.other: s.finOther,
};

/// "2 gün gecikti", or the day on which an open debt becomes overdue.
String? dueText(AppLocalizations s, DateTime? due, DateTime today) {
  if (due == null) return null;
  if (due.isAfter(today)) return s.finDue(financeDay(due));
  final days = daysLate(due, today);
  return days == 0 ? s.finLateToday : s.finLate(days);
}

String financeDay(DateTime day) => DateFormat('d MMM yyyy', 'tr').format(day);

/// The rising line of the finance cards.
class TrendArt extends StatelessWidget {
  const TrendArt({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(104, 88),
    painter: _TrendPainter(AppColors.of(context).cardInk),
  );
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * .12, h * .95)
        ..lineTo(w * .42, h * .56)
        ..lineTo(w * .6, h * .74)
        ..lineTo(w * .97, h * .06)
        ..moveTo(w * .68, h * .12)
        ..lineTo(w * .97, h * .06)
        ..lineTo(w * .97, h * .4),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.color != color;
}

class BalanceBanner extends StatelessWidget {
  const BalanceBanner(this.statement, {super.key});
  final Statement statement;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final v = statement;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountBanner(
          v.balance < 0
              ? s.finAdvance
              : v.balance > 0
              ? s.finBalance
              : v.student.subject,
          // Without any entry nothing was paid yet either.
          v.balance == 0
              ? (v.lines.isEmpty ? s.finNoDebt : s.finSettled)
              : money(v.balance.abs()),
          compact: true,
          color: v.balance > 0 ? c.sun : c.mint,
          trailing: StudentAvatar(v.student.fullName, c.lavender, large: true),
        ),
        const SizedBox(height: 14),
        if (v.overdue > 0)
          AccountTile(
            s.finOverdue,
            s.finOverdueInfo(money(v.overdue)),
            Icons.schedule,
            c.pink,
            null,
          ),
        AccountTile(
          s.finCreditsLeft(v.credits),
          s.finUsed(v.used),
          Icons.calendar_today_outlined,
          c.mint,
          null,
        ),
      ],
    );
  }
}

class LineTile extends StatelessWidget {
  const LineTile(this.line, {super.key, this.onTap, this.left});
  final LedgerLine line;
  final VoidCallback? onTap;

  /// Lessons left after it. Shows the package movement instead of the amount.
  final int? left;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final l = line;
    final payment = l.kind == LineKind.payment;
    final count = l.credits > 0 ? '+${l.credits}' : '${l.credits}';
    return AccountTile(
      switch (l.kind) {
        LineKind.lesson => l.title,
        LineKind.package => s.finPackageOf(l.credits),
        LineKind.period => l.title,
        LineKind.payment => s.finPayment,
      },
      [
        financeDay(l.day),
        if (left case final left?) ...[
          s.finMove(count),
          s.finLeft(left),
        ] else if (l.amount > 0)
          payment ? s.finPaid(money(l.amount)) : s.finDebt(money(l.amount))
        else
          s.finFromPackage,
        if (l.method case final method?) methodLabels(s)[method]!,
        if (l.voided) s.finVoided(l.reason),
        if (l.note.isNotEmpty) l.note,
      ].join(' · '),
      l.voided
          ? Icons.block_rounded
          : switch (l.kind) {
              LineKind.lesson => Icons.menu_book_outlined,
              LineKind.package => Icons.confirmation_number_outlined,
              LineKind.period => Icons.date_range_outlined,
              LineKind.payment => Icons.payments_outlined,
            },
      payment ? c.mint : c.lavender,
      onTap,
      compact: true,
    );
  }
}

typedef _ChildState = ({Statement? statement, Failure? failure});

class _ChildCubit extends Cubit<_ChildState> {
  _ChildCubit(this.repository, this.studentId)
    : super((statement: null, failure: null)) {
    load();
  }
  final FinanceRepository repository;
  final String studentId;

  Future<void> load() async {
    emit((statement: null, failure: null));
    _ChildState next;
    try {
      next = (statement: await repository.statement(studentId), failure: null);
    } catch (e) {
      next = (statement: null, failure: e is Failure ? e : Failure.unavailable);
    }
    if (!isClosed) emit(next);
  }
}

/// D56. The payments of one linked child, read-only.
class ChildPayments extends StatelessWidget {
  const ChildPayments(this.repository, this.studentId, {super.key});
  final FinanceRepository repository;
  final String studentId;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => _ChildCubit(repository, studentId),
      child: BlocConsumer<_ChildCubit, _ChildState>(
        listener: (context, state) {
          if (state.failure == Failure.expired ||
              state.failure == Failure.forbidden) {
            context.read<SessionCubit>().accessLost(state.failure!);
          }
        },
        builder: (context, state) {
          final failure = state.failure;
          final statement = state.statement;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (failure != null) ...[
                Text(
                  failure == Failure.notFound
                      ? s.learnUnlinked
                      : failureText(s, failure),
                ),
                TextButton(
                  onPressed: context.read<_ChildCubit>().load,
                  child: Text(s.retry),
                ),
              ] else if (statement == null)
                LinearProgressIndicator(semanticsLabel: s.waiting)
              else ...[
                BalanceBanner(statement),
                Text(s.finOutside),
                AccountSection(s.finMoves),
                if (statement.lines.isEmpty) Text(s.finNoMoves),
                for (final line in statement.lines) LineTile(line),
              ],
            ],
          );
        },
      ),
    );
  }
}
