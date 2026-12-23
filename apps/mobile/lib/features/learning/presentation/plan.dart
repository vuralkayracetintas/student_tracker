part of 'learning_page.dart';

String _planDay(DateTime day) => DateFormat('d MMMM EEEE', 'tr').format(day);

extension _PlanViews on _LearningPageState {
  Widget planRow(LearnerBoard board, StudyItem item) {
    final linked = board.homework
        .where((h) => h.id == item.homeworkId)
        .firstOrNull;
    return Row(
      children: [
        Expanded(
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: item.done,
            onChanged: (done) => bloc.add(
              SaveLearning(LearningAction.changePlan, {
                'action': 'mark',
                'done': done!,
              }, id: item.id),
            ),
            title: Text(item.title),
            subtitle: linked == null ? null : Text(linked.title),
          ),
        ),
        if (view == _View.plan)
          IconButton(
            tooltip: s.learnPlanRemove,
            onPressed: () => bloc.add(
              SaveLearning(LearningAction.changePlan, {
                'action': 'remove',
              }, id: item.id),
            ),
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    );
  }

  List<Widget> plan(LearnerBoard board) {
    final today = DateUtils.dateOnly(widget.now());
    final before = board.plan.where((p) => p.day.isBefore(today));
    final overdue = before.where((p) => !p.done).toList();
    final past = before.where((p) => p.done).toList().reversed;
    final days = <DateTime, List<StudyItem>>{today: []};
    for (final item in board.plan.where((p) => !p.day.isBefore(today))) {
      days.putIfAbsent(item.day, () => []).add(item);
    }
    return [
      if (overdue.isNotEmpty) ...[
        AccountSection(s.learnPlanOverdue),
        for (final item in overdue) planRow(board, item),
      ],
      for (final day in days.entries) ...[
        AccountSection(_planDay(day.key)),
        if (day.value.isEmpty) Text(s.learnPlanEmpty),
        for (final item in day.value) planRow(board, item),
      ],
      if (past.isNotEmpty)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(s.learnPlanPast),
          children: [for (final item in past) planRow(board, item)],
        ),
    ];
  }
}

class _PlanForm extends StatefulWidget {
  const _PlanForm(this.board, this.today);
  final LearnerBoard board;
  final DateTime today;
  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  final title = TextEditingController();
  late DateTime day = DateUtils.dateOnly(widget.today);
  String? homeworkId;

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  void save() => context.read<LearningBloc>().add(
    SaveLearning(LearningAction.addPlan, {
      'studentId': widget.board.student.id,
      'title': title.text.trim(),
      'day': DateFormat('yyyy-MM-dd', 'en').format(day),
      'recipientId': ?homeworkId,
    }),
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final open = widget.board.openHomework;
    final linked = open.where((h) => h.id == homeworkId).firstOrNull;
    return BlocListener<LearningBloc, LearningState>(
      listenWhen: (_, next) => next.saved == LearningAction.addPlan,
      listener: (_, _) => setState(() {
        title.clear();
        homeworkId = null;
      }),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.learnPlanPrivate),
          const SizedBox(height: 12),
          TextField(
            controller: title,
            maxLength: 120,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: s.learnPlanTitle,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              final value = await showDatePicker(
                context: context,
                initialDate: day,
                firstDate: DateTime(2000),
                lastDate: DateTime(2099, 12, 31),
              );
              if (mounted && value != null) setState(() => day = value);
            },
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(_planDay(day)),
          ),
          if (open.isNotEmpty)
            ExpansionTile(
              key: ValueKey(linked?.id),
              tilePadding: EdgeInsets.zero,
              title: Text(linked?.title ?? s.learnPlanLink),
              children: [
                for (final h in open)
                  ListTile(
                    title: Text(h.title),
                    subtitle: Text(workDate(h.due)),
                    trailing: h.id == linked?.id
                        ? const Icon(Icons.check_rounded)
                        : null,
                    onTap: () => setState(
                      () => homeworkId = h.id == homeworkId ? null : h.id,
                    ),
                  ),
              ],
            ),
          FilledButton(
            onPressed: title.text.trim().isEmpty ? null : save,
            child: Text(s.learnPlanAdd),
          ),
        ],
      ),
    );
  }
}
