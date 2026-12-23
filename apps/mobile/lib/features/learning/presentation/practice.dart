part of 'learning_page.dart';

String _net(num value) => NumberFormat('0.##', 'tr').format(value);
String _examDay(DateTime day) => DateFormat('d MMM yyyy', 'tr').format(day);

extension _PracticeViews on _LearningPageState {
  List<Widget> practiceTiles(LearnerBoard board) {
    final p = board.practice;
    final earned = p.badges.where((b) => b.value >= b.target).length;
    return [
      AccountTile(
        s.mistakes,
        s.mistakeCount(p.mistakes.where((m) => !m.solved).length),
        Icons.bookmark_border_rounded,
        c.pink,
        () => show(_View.mistakes),
      ),
      AccountTile(
        s.exams,
        s.examCount(p.exams.length),
        Icons.fact_check_outlined,
        c.lavender,
        () => show(_View.exams),
      ),
      AccountTile(
        s.badges,
        s.badgeCount(earned, p.badges.length),
        Icons.emoji_events_outlined,
        c.sun,
        () => show(_View.badges),
      ),
    ];
  }

  Future<void> remove(LearningAction action, String id, String title) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.practiceRemoveAsk),
        content: Text(title),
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
    if (sure == true && mounted) {
      bloc.add(SaveLearning(action, {'action': 'remove'}, id: id));
    }
  }

  List<Widget> mistakes(LearningState state, LearnerBoard board) {
    final items = board.practice.mistakes;
    final open = items.where((m) => !m.solved).toList();
    final solved = items.where((m) => m.solved).toList();
    return [
      Text(s.mistakePrivate),
      const SizedBox(height: 12),
      AccountAction(s.mistakeAdd, () => show(_View.mistakeAdd)),
      if (items.isEmpty) ...[const SizedBox(height: 14), Text(s.mistakeEmpty)],
      if (open.isNotEmpty) AccountSection(s.mistakeOpen),
      for (final m in open) mistake(state, board, m),
      if (solved.isNotEmpty) AccountSection(s.mistakeSolved),
      for (final m in solved) mistake(state, board, m),
    ];
  }

  /// Shown above a draft whose earlier answer was lost.
  List<Widget> storedMistakes(LearnerBoard board) => [
    if (board.practice.mistakes.isEmpty) Text(s.mistakeEmpty),
    for (final m in board.practice.mistakes.take(3))
      AccountTile(
        m.title,
        _examDay(m.date),
        Icons.bookmark_border_rounded,
        c.pink,
        null,
        compact: true,
      ),
    const SizedBox(height: 12),
  ];

  Widget mistake(LearningState state, LearnerBoard board, Mistake m) {
    final linked = board.homework
        .where((h) => h.id == m.homeworkId)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: m.solved,
                onChanged: (solved) => bloc.add(
                  SaveLearning(LearningAction.changeMistake, {
                    'action': 'mark',
                    'solved': solved!,
                  }, id: m.id),
                ),
                title: Text(m.title),
                subtitle: Text([_examDay(m.date), ?linked?.title].join(' · ')),
              ),
            ),
            IconButton(
              tooltip: s.practiceRemove,
              onPressed: () =>
                  remove(LearningAction.changeMistake, m.id, m.title),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        if (m.text.isNotEmpty) SelectableText(m.text),
        if (m.hasImage)
          picture(state, (of: PictureOf.mistake, id: m.id, version: null)),
        const Divider(),
      ],
    );
  }

  List<Widget> exams(LearnerBoard board) {
    final items = board.practice.exams;
    final last = items.firstOrNull;
    return [
      if (last != null) ...[
        AccountBanner(
          '${s.examLast} · ${last.title}',
          s.examNet(_net(netScore(last.correct, last.wrong, last.penalty))),
          compact: true,
        ),
        const SizedBox(height: 14),
      ],
      Text(s.examPrivate),
      const SizedBox(height: 12),
      AccountAction(s.examAdd, () => show(_View.examAdd)),
      const SizedBox(height: 14),
      if (items.isEmpty) Text(s.examEmpty),
      for (final e in items)
        Row(
          children: [
            Expanded(
              child: AccountTile(
                e.title,
                [
                  _examDay(e.day),
                  s.examNet(_net(netScore(e.correct, e.wrong, e.penalty))),
                  s.learnScore(e.correct, e.wrong, e.blank),
                  examRule(s, e.penalty),
                ].join(' · '),
                Icons.fact_check_outlined,
                c.lavender,
                null,
              ),
            ),
            IconButton(
              tooltip: s.practiceRemove,
              onPressed: () => remove(LearningAction.removeExam, e.id, e.title),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
    ];
  }

  // Ordered by exam day, so the entry in question may be anywhere.
  List<Widget> storedExams(LearnerBoard board) => [
    if (board.practice.exams.isEmpty) Text(s.examEmpty),
    for (final e in board.practice.exams)
      AccountTile(
        e.title,
        '${_examDay(e.day)} · ${s.learnScore(e.correct, e.wrong, e.blank)}',
        Icons.fact_check_outlined,
        c.lavender,
        null,
        compact: true,
      ),
    const SizedBox(height: 12),
  ];

  List<Widget> badges(LearnerBoard board) => [
    Text(s.badgeInfo),
    const SizedBox(height: 14),
    for (final b in board.practice.badges)
      AccountTile(
        switch (b.kind) {
          BadgeKind.firstFocus => s.badgeFirstFocus,
          BadgeKind.tenFocus => s.badgeTenFocus,
          BadgeKind.tenHours => s.badgeTenHours,
          BadgeKind.week => s.badgeWeek,
          BadgeKind.firstExam => s.badgeFirstExam,
          BadgeKind.tenSolved => s.badgeTenSolved,
        },
        b.value >= b.target ? s.badgeEarned : s.badgeStep(b.value, b.target),
        b.value >= b.target
            ? Icons.emoji_events_rounded
            : Icons.lock_outline_rounded,
        b.value >= b.target ? c.sun : c.lavender,
        null,
      ),
  ];
}

String examRule(AppLocalizations s, int penalty) =>
    penalty == 0 ? s.examNoPenalty : s.examPenalty(penalty);

class _MistakeForm extends StatefulWidget {
  const _MistakeForm(this.board, {super.key});
  final LearnerBoard board;
  @override
  State<_MistakeForm> createState() => _MistakeFormState();
}

class _MistakeFormState extends State<_MistakeForm> {
  String title = '', text = '';
  String? image, homeworkId;
  bool picking = false;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(16));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.mistakePrivate),
        const SizedBox(height: 12),
        TextFormField(
          onChanged: (v) => setState(() => title = v),
          maxLength: 120,
          decoration: InputDecoration(
            labelText: s.mistakeTitle,
            border: border,
          ),
        ),
        TextFormField(
          onChanged: (v) => text = v,
          maxLines: 4,
          maxLength: 1000,
          decoration: InputDecoration(labelText: s.mistakeNote, border: border),
        ),
        _PictureField((value, busy) {
          setState(() {
            image = value;
            picking = busy;
          });
        }),
        if (widget.board.homework.isNotEmpty)
          _HomeworkLink(
            widget.board.homework,
            homeworkId,
            (id) => setState(() => homeworkId = id),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: picking || title.trim().isEmpty
              ? null
              : () => context.read<LearningBloc>().add(
                  SaveLearning(LearningAction.addMistake, {
                    'studentId': widget.board.student.id,
                    'title': title.trim(),
                    'text': text.trim(),
                    'image': ?image,
                    'recipientId': ?homeworkId,
                  }),
                ),
          child: Text(s.ddSave),
        ),
      ],
    );
  }
}

class _ExamForm extends StatefulWidget {
  const _ExamForm(this.board, this.today, {super.key});
  final LearnerBoard board;
  final DateTime today;
  @override
  State<_ExamForm> createState() => _ExamFormState();
}

class _ExamFormState extends State<_ExamForm> {
  String title = '';
  late DateTime day = DateUtils.dateOnly(widget.today);
  int? correct, wrong, blank;
  int penalty = 4;

  bool get valid {
    final counts = [correct ?? 0, wrong ?? 0, blank ?? 0];
    return title.trim().isNotEmpty &&
        counts.every((v) => v <= 1000) &&
        counts.any((v) => v > 0);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          onChanged: (v) => setState(() => title = v),
          maxLength: 120,
          decoration: InputDecoration(
            labelText: s.examTitle,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () async {
            final value = await showDatePicker(
              context: context,
              initialDate: day,
              firstDate: DateTime(2000),
              lastDate: DateUtils.dateOnly(widget.today),
            );
            if (mounted && value != null) setState(() => day = value);
          },
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(_examDay(day)),
        ),
        const SizedBox(height: 14),
        _NumberField(
          s.classCorrect,
          correct,
          (v) => setState(() => correct = v),
        ),
        _NumberField(s.classWrong, wrong, (v) => setState(() => wrong = v)),
        _NumberField(s.classBlank, blank, (v) => setState(() => blank = v)),
        Text(s.examRule),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in const [4, 3, 0])
              AccountChip(
                examRule(s, value),
                c.lavender,
                penalty == value,
                () => setState(() => penalty = value),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          s.examNet(_net(netScore(correct ?? 0, wrong ?? 0, penalty))),
          style: AppType.display(28, 34, c.ink),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: valid
              ? () => context.read<LearningBloc>().add(
                  SaveLearning(LearningAction.addExam, {
                    'studentId': widget.board.student.id,
                    'title': title.trim(),
                    'day': DateFormat('yyyy-MM-dd', 'en').format(day),
                    'correct': correct ?? 0,
                    'wrong': wrong ?? 0,
                    'blank': blank ?? 0,
                    'penalty': penalty,
                  }),
                )
              : null,
          child: Text(s.ddSave),
        ),
      ],
    );
  }
}
