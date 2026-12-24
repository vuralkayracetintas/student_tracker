part of 'notifications_page.dart';

typedef _Option<T> = (T value, String label);

class _ReminderForm extends StatelessWidget {
  const _ReminderForm(
    this.value,
    this.role, {
    required this.allowed,
    required this.onAllow,
    required this.onChanged,
  });
  final AlertSettings value;
  final Role role;
  final bool allowed;
  final VoidCallback onAllow;
  final ValueChanged<AlertSettings> onChanged;

  void change({
    (int?,)? lessonLead,
    (int?,)? homeworkLead,
    bool? payments,
    bool? requests,
    (int?, int?)? quiet,
  }) => onChanged((
    lessonLead: lessonLead == null ? value.lessonLead : lessonLead.$1,
    homeworkLead: homeworkLead == null ? value.homeworkLead : homeworkLead.$1,
    payments: payments ?? value.payments,
    requests: requests ?? value.requests,
    quietStart: quiet == null ? value.quietStart : quiet.$1,
    quietEnd: quiet == null ? value.quietEnd : quiet.$2,
  ));

  /// The record tells an off choice apart from a dismissed sheet.
  Future<(T,)?> choose<T>(
    BuildContext context,
    String title,
    T current,
    List<_Option<T>> options, {
    String? hint,
  }) => showModalBottomSheet<(T,)>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _Sheet(title, hint, [
      for (final (option, label) in options)
        ListTile(
          title: Text(label),
          selected: option == current,
          trailing: option == current ? const Icon(Icons.check_rounded) : null,
          onTap: () => Navigator.pop(context, (option,)),
        ),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    String before(int? lead) =>
        lead == null ? s.alertOff : s.alertBefore(spanText(s, lead));
    List<_Option<int?>> leads(List<int> values) => [
      for (final lead in [...values, null]) (lead, before(lead)),
    ];
    final (start, end) = (value.quietStart, value.quietEnd);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountSection(s.alertWhen),
        if (!allowed)
          AccountTile(
            s.alertBlocked,
            s.alertBlockedInfo,
            Icons.notifications_off_outlined,
            c.pink,
            onAllow,
          ),
        _SettingTile(s.alertLesson, before(value.lessonLead), () async {
          final lead = await choose(
            context,
            s.alertLesson,
            value.lessonLead,
            leads(lessonLeads),
          );
          if (lead != null) change(lessonLead: lead);
        }),
        _SettingTile(s.alertHomework, before(value.homeworkLead), () async {
          final lead = await choose(
            context,
            s.alertHomework,
            value.homeworkLead,
            leads(homeworkLeads),
            hint: s.alertHomeworkHint,
          );
          if (lead != null) change(homeworkLead: lead);
        }),
        if (role == Role.teacher)
          _SettingTile(
            s.alertPayments,
            value.payments ? s.alertOnDue : s.alertOff,
            () async {
              final on = await choose(
                context,
                s.alertPayments,
                value.payments,
                [(true, s.alertOnDue), (false, s.alertOff)],
              );
              if (on != null) change(payments: on.$1);
            },
          ),
        if (role != Role.guardian)
          _SettingTile(
            s.alertRequests,
            value.requests ? s.alertInstant : s.alertOff,
            () async {
              final on = await choose(
                context,
                s.alertRequests,
                value.requests,
                [(true, s.alertInstant), (false, s.alertOff)],
              );
              if (on != null) change(requests: on.$1);
            },
          ),
        _SettingTile(
          s.alertQuiet,
          start == null || end == null
              ? s.alertOff
              : '${clockText(start)} – ${clockText(end)}',
          () async {
            final quiet = await showModalBottomSheet<(int?, int?)>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => _QuietSheet(start, end),
            );
            if (quiet != null) change(quiet: quiet);
          },
        ),
        const SizedBox(height: 4),
        Text(
          s.alertPhoneInfo,
          style: AppType.body(14, 20, c.muted, bold: false),
        ),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile(this.label, this.value, this.onTap);
  final String label, value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.edge),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppType.body(14, 19, c.muted)),
                      const SizedBox(height: 3),
                      Text(
                        value,
                        style: AppType.body(17, 22, c.ink, bold: false),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.edit_outlined, size: 20, color: c.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet(this.title, this.hint, this.children);
  final String title;
  final String? hint;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppType.display(23, 28, c.ink)),
            if (hint case final text?) ...[
              const SizedBox(height: 8),
              Text(text, style: AppType.body(14, 20, c.muted, bold: false)),
            ],
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _QuietSheet extends StatefulWidget {
  const _QuietSheet(this.start, this.end);
  final int? start, end;
  @override
  State<_QuietSheet> createState() => _QuietSheetState();
}

class _QuietSheetState extends State<_QuietSheet> {
  late bool on = widget.start != null && widget.end != null;
  late int start = widget.start ?? 22 * 60, end = widget.end ?? 8 * 60;

  Future<void> pick(bool first) async {
    final value = first ? start : end;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: value ~/ 60, minute: value % 60),
    );
    if (time == null || !mounted) return;
    final minutes = time.hour * 60 + time.minute;
    setState(() => first ? start = minutes : end = minutes);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return _Sheet(s.alertQuiet, s.alertQuietHint, [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(s.alertQuiet),
        value: on,
        onChanged: (value) => setState(() => on = value),
      ),
      if (on)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => pick(true),
              child: Text('${s.alertQuietStart} · ${clockText(start)}'),
            ),
            OutlinedButton(
              onPressed: () => pick(false),
              child: Text('${s.alertQuietEnd} · ${clockText(end)}'),
            ),
          ],
        ),
      const SizedBox(height: 16),
      AccountAction(
        s.alertDone,
        on && start == end
            ? null
            : () => Navigator.pop(context, on ? (start, end) : (null, null)),
      ),
    ]);
  }
}
