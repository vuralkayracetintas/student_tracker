part of 'finance_page.dart';

Map<String, String> priceLabels(AppLocalizations s) => {
  'free': s.ddFree,
  'package': s.ddPackage,
  'fixed': s.ddFixed,
  'hourly': s.ddHourly,
};
Map<ExpenseKind, String> expenseLabels(AppLocalizations s) => {
  ExpenseKind.rent: s.finRent,
  ExpenseKind.material: s.finMaterial,
  ExpenseKind.travel: s.finTravel,
  ExpenseKind.other: s.finOther,
};
final _border = OutlineInputBorder(borderRadius: BorderRadius.circular(16));

class _TextField extends StatelessWidget {
  _TextField(
    this.label,
    this.onChanged, {
    this.initial = '',
    this.max,
    this.money = false,
    this.number = false,
    this.helper,
  }) : super(key: ValueKey(label));
  final String label, initial;
  final String? helper;
  final int? max;
  final bool money, number;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      initialValue: initial,
      onChanged: onChanged,
      maxLength: max,
      keyboardType: money
          ? const TextInputType.numberWithOptions(decimal: true)
          : number
          ? TextInputType.number
          : null,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 3,
        suffixText: money ? 'TL' : null,
        border: _border,
      ),
    ),
  );
}

class _DayButton extends StatelessWidget {
  const _DayButton(this.day, this.today, this.onChanged);
  final DateTime day, today;
  final ValueChanged<DateTime> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: OutlinedButton.icon(
      onPressed: () async {
        final value = await showDatePicker(
          context: context,
          initialDate: day,
          firstDate: DateTime(2000),
          lastDate: today,
        );
        if (value != null && context.mounted) onChanged(value);
      },
      icon: const Icon(Icons.calendar_today_outlined),
      label: Text(financeDay(day)),
    ),
  );
}

class _Balance extends StatelessWidget {
  const _Balance(this.label, this.balance);
  final String label;
  final int balance;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return InputDecorator(
      decoration: InputDecoration(labelText: label, border: _border),
      child: Text(
        balance < 0 ? '${s.finAdvance} ${money(-balance)}' : money(balance),
      ),
    );
  }
}

/// D37, D39 and the period charge.
class _EntryForm extends StatefulWidget {
  const _EntryForm(
    this.kind,
    this.statement,
    this.today, {
    super.key,
    this.students = const [],
    this.studentId,
    this.onStudent,
  });
  final LineKind kind;

  /// Null until a student is chosen and read.
  final Statement? statement;
  final List<StudentBalance> students;
  final String? studentId;
  final ValueChanged<String>? onStudent;
  final DateTime today;
  @override
  State<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<_EntryForm> {
  late DateTime day = widget.today;
  String amount = '', count = '', title = '', note = '';
  PaymentMethod method = PaymentMethod.cash;

  bool get package => widget.kind == LineKind.package;
  bool get period => widget.kind == LineKind.period;
  int? get credits => switch (int.tryParse(count)) {
    final v? when v >= 1 && v <= 200 => v,
    _ => null,
  };
  bool get valid =>
      widget.statement != null &&
      parseMoney(amount) != null &&
      (!package || credits != null) &&
      (!period || title.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final v = widget.statement;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (package || period)
          Text(package ? s.finPackageInfo : s.finPeriodInfo)
        else ...[
          DropdownButtonFormField<String>(
            initialValue: widget.studentId,
            isExpanded: true,
            decoration: InputDecoration(labelText: s.student, border: _border),
            items: [
              for (final row in widget.students)
                DropdownMenuItem(
                  value: row.student.id,
                  child: Text(
                    '${row.student.fullName} · ${row.student.subject}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (id) {
              if (id != null && id != widget.studentId) widget.onStudent!(id);
            },
          ),
          if (v != null) ...[
            const SizedBox(height: 14),
            _Balance(s.finOpenBalance, v.balance),
          ],
        ],
        const SizedBox(height: 14),
        if (period)
          _TextField(
            s.finPeriodTitle,
            (x) => setState(() => title = x),
            max: 120,
          ),
        if (package)
          _TextField(
            s.finPackageCount,
            (x) => setState(() => count = x),
            number: true,
            helper: s.focusRange(1, 200),
          ),
        _TextField(
          s.finAmount,
          (x) => setState(() => amount = x),
          money: true,
          helper: s.finAmountHint,
        ),
        if (!package && !period) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(:key, :value) in methodLabels(s).entries)
                AccountChip(
                  value,
                  AppColors.of(context).mint,
                  method == key,
                  () => setState(() => method = key),
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        _DayButton(day, widget.today, (x) => setState(() => day = x)),
        _TextField(s.finNote, (x) => note = x, max: 500),
        if (parseMoney(amount) case final value?
            when v != null && !package && !period) ...[
          _Balance(s.finAfter, v.balance - value),
          const SizedBox(height: 14),
        ],
        AccountAction(
          s.ddSave,
          valid
              ? () => context.read<FinanceBloc>().add(
                  SaveFinance(FinanceAction.addEntry, v!.student.id, {
                    'studentId': v.student.id,
                    'kind': widget.kind.name,
                    'day': DateFormat('yyyy-MM-dd', 'en').format(day),
                    'amount': parseMoney(amount)!,
                    'note': note.trim(),
                    if (package) 'credits': credits!,
                    if (period) 'title': title.trim(),
                    if (!package && !period) 'method': method.name,
                  }),
                )
              : null,
        ),
      ],
    );
  }
}

/// D69. A suggestion for new lessons. Planned lessons keep their price.
class _PriceForm extends StatefulWidget {
  const _PriceForm(this.statement);
  final Statement statement;
  @override
  State<_PriceForm> createState() => _PriceFormState();
}

class _PriceFormState extends State<_PriceForm> {
  late final student = widget.statement.student;
  late String pricing = student.pricing;
  late String rate = student.rate > 0 ? moneyText(student.rate) : '';
  bool get paid => pricing == 'fixed' || pricing == 'hourly';

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.finPricingInfo),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(:key, :value) in priceLabels(s).entries)
              AccountChip(
                value,
                c.lavender,
                pricing == key,
                () => setState(() => pricing = key),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (paid)
          _TextField(
            s.finAmount,
            (x) => setState(() => rate = x),
            initial: rate,
            money: true,
            helper: s.finAmountHint,
          ),
        AccountAction(
          s.ddSave,
          !paid || parseMoney(rate) != null
              ? () => context.read<FinanceBloc>().add(
                  SaveFinance(FinanceAction.setPrice, student.id, {
                    'pricing': pricing,
                    'rate': paid ? parseMoney(rate)! : 0,
                  }, id: student.id),
                )
              : null,
        ),
      ],
    );
  }
}

/// D38. Never sent to the server.
class _ExpenseForm extends StatefulWidget {
  const _ExpenseForm(this.today);
  final DateTime today;
  @override
  State<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<_ExpenseForm> {
  // Kept for the whole draft, so a repeated save replaces the same record.
  final id = const Uuid().v4();
  late DateTime day = widget.today;
  ExpenseKind kind = ExpenseKind.material;
  String amount = '', title = '';

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final value = parseMoney(amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.finDeviceOnly),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(:key, value: label) in expenseLabels(s).entries)
              AccountChip(
                label,
                c.pink,
                kind == key,
                () => setState(() => kind = key),
              ),
          ],
        ),
        const SizedBox(height: 18),
        _TextField(
          s.finAmount,
          (x) => setState(() => amount = x),
          money: true,
          helper: s.finAmountHint,
        ),
        _DayButton(day, widget.today, (x) => setState(() => day = x)),
        _TextField(s.finExpenseTitle, (x) => title = x, max: 120),
        AccountAction(
          s.ddSave,
          value == null
              ? null
              : () => context.read<FinanceBloc>().add(
                  AddExpense((
                    id: id,
                    kind: kind,
                    title: title.trim(),
                    amount: value,
                    day: DateTime(day.year, day.month, day.day),
                  )),
                ),
        ),
      ],
    );
  }
}

class _VoidDialog extends StatefulWidget {
  const _VoidDialog(this.amount);
  final String amount;
  @override
  State<_VoidDialog> createState() => _VoidDialogState();
}

class _VoidDialogState extends State<_VoidDialog> {
  String reason = '';
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(s.finVoidAsk),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.amount),
          const SizedBox(height: 12),
          TextField(
            maxLength: 300,
            onChanged: (v) => setState(() => reason = v),
            decoration: InputDecoration(
              labelText: s.finVoidReason,
              border: _border,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.practiceKeep),
        ),
        TextButton(
          onPressed: reason.trim().isEmpty
              ? null
              : () => Navigator.pop(context, reason.trim()),
          child: Text(s.finVoid),
        ),
      ],
    );
  }
}
