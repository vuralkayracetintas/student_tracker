part of 'learning_page.dart';

String _clock(Duration left) {
  // Round up so that a running timer shows its full length first.
  final seconds = (left.inMilliseconds / 1000).ceil();
  return '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
}

extension _FocusViews on _LearningPageState {
  String planLabel(FocusPlan plan) =>
      s.focusPair(plan.minutes, plan.breakMinutes);

  Widget focusBanner(String top, Widget time, String bottom) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: CustomPaint(
      painter: ProgramBackground(c.sun),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
        child: Column(
          children: [
            Text(
              top,
              textAlign: TextAlign.center,
              style: AppType.body(16, 22, c.cardInk),
            ),
            const SizedBox(height: 12),
            FittedBox(child: time),
            InkMark(Mark.underline, c.cardInk, 156, 14),
            const SizedBox(height: 12),
            Text(
              bottom,
              textAlign: TextAlign.center,
              style: AppType.body(15, 20, c.cardInk),
            ),
          ],
        ),
      ),
    ),
  );

  Widget bigTime(String value) =>
      Text(value, style: AppType.display(68, 76, c.cardInk));

  List<Widget> focus(LearnerBoard board) {
    final practice = board.practice;
    String? titleOf(String? id) =>
        board.homework.where((h) => h.id == id).firstOrNull?.title;
    if (practice.open case final open?) {
      final left = Duration(minutes: open.minutes) - open.spent;
      return [
        focusBanner(
          titleOf(open.homeworkId) ?? s.focusFree,
          _Countdown(
            key: ValueKey((open.id, open.at, open.running)),
            left: left,
            from: open.at,
            running: open.running,
            now: widget.now,
            builder: bigTime,
            onEnd: () => finishExpired(open),
          ),
          open.running ? s.focusRunning : s.focusPaused,
        ),
        OutlinedButton.icon(
          onPressed: () => changeFocus(open, open.running ? 'pause' : 'resume'),
          icon: Icon(
            open.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
          label: Text(open.running ? s.ddPause : s.ddResume),
        ),
        const SizedBox(height: 10),
        AccountAction(s.focusFinish, () => changeFocus(open, 'finish')),
        const SizedBox(height: 12),
        Text(s.focusFinishInfo),
      ];
    }
    final now = widget.now();
    final plan = practice.plan;
    final pause = breakStart;
    if (pause != null) {
      return [
        focusBanner(
          s.focusDone,
          _Countdown(
            key: ValueKey(pause),
            left: Duration(minutes: plan.breakMinutes),
            from: pause,
            running: true,
            now: widget.now,
            builder: bigTime,
            onEnd: endBreak,
          ),
          s.focusBreak,
        ),
        AccountAction(s.focusBreakEnd, endBreak),
      ];
    }
    final linked = board.openHomework
        .where((h) => h.id == focusWorkId)
        .firstOrNull;
    final recent = practice.focus.reversed.take(5).toList();
    return [
      focusBanner(
        linked?.title ?? s.focusFree,
        bigTime(_clock(Duration(minutes: plan.minutes))),
        s.focusRound(practice.on(now).length + 1, plan.breakMinutes),
      ),
      AccountSection(s.focusSetup),
      AccountTile(
        planLabel(plan),
        s.focusOther,
        Icons.timer_outlined,
        c.sun,
        () => show(_View.focusTime),
      ),
      AccountTile(
        s.focusGoal,
        s.focusToday(practice.minutesOn(now), plan.goal),
        Icons.insert_chart_outlined,
        c.mint,
        () => show(_View.focusTime),
      ),
      if (board.openHomework.isNotEmpty)
        _HomeworkLink(board.openHomework, linked?.id, linkFocus),
      AccountTile(
        s.focusStart,
        linked?.title ?? s.focusFree,
        Icons.play_arrow_rounded,
        c.sun,
        () => bloc.add(
          SaveLearning(LearningAction.startFocus, {
            'studentId': board.student.id,
            'minutes': plan.minutes,
            'recipientId': ?linked?.id,
          }),
        ),
      ),
      Text(s.focusPrivate),
      if (recent.isNotEmpty) AccountSection(s.focusRecent),
      for (final f in recent)
        AccountTile(
          titleOf(f.homeworkId) ?? s.focusFree,
          [
            workDate(f.start),
            s.focusMinutes(f.seconds ~/ 60),
            if (!f.completed) s.focusEarly,
          ].join(' · '),
          f.completed ? Icons.check_rounded : Icons.timelapse_rounded,
          f.completed ? c.mint : c.lavender,
          null,
          compact: true,
        ),
    ];
  }
}

/// Ticks on its own so that the page is not rebuilt every second.
class _Countdown extends StatefulWidget {
  const _Countdown({
    super.key,
    required this.left,
    required this.from,
    required this.running,
    required this.now,
    required this.builder,
    required this.onEnd,
  });
  final Duration left;
  final DateTime from;
  final bool running;
  final DateTime Function() now;
  final Widget Function(String) builder;

  /// Called on every tick after the end, so the receiver may wait.
  final VoidCallback onEnd;
  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? timer;

  Duration get left {
    if (!widget.running) return widget.left;
    final passed = widget.now().difference(widget.from);
    final rest = widget.left - (passed.isNegative ? Duration.zero : passed);
    return rest.isNegative ? Duration.zero : rest;
  }

  @override
  void initState() {
    super.initState();
    if (!widget.running) return;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
      if (left == Duration.zero) widget.onEnd();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_clock(left));
}

class _FocusForm extends StatefulWidget {
  const _FocusForm(this.board);
  final LearnerBoard board;
  @override
  State<_FocusForm> createState() => _FocusFormState();
}

class _FocusFormState extends State<_FocusForm> {
  static const presets = [(25, 5), (50, 10)];
  late final plan = widget.board.practice.plan;
  late int? minutes = plan.minutes, pause = plan.breakMinutes, goal = plan.goal;
  late bool custom = !presets.contains((minutes, pause));

  bool _in(int? v, int min, int max) => v != null && v >= min && v <= max;
  bool get valid =>
      _in(minutes, 1, 180) && _in(pause, 1, 60) && _in(goal, 5, 720);

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (work, rest) in presets)
              AccountChip(
                s.focusPair(work, rest),
                c.sun,
                !custom && minutes == work,
                () => setState(() {
                  custom = false;
                  minutes = work;
                  pause = rest;
                }),
              ),
            AccountChip(
              s.focusCustom,
              c.lavender,
              custom,
              () => setState(() => custom = true),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (custom) ...[
          _NumberField(
            s.focusWorkLength,
            minutes,
            (v) => setState(() => minutes = v),
            helper: s.focusRange(1, 180),
          ),
          _NumberField(
            s.focusBreakLength,
            pause,
            (v) => setState(() => pause = v),
            helper: s.focusRange(1, 60),
          ),
        ],
        _NumberField(
          s.focusGoalLength,
          goal,
          (v) => setState(() => goal = v),
          helper: s.focusRange(5, 720),
        ),
        FilledButton(
          onPressed: valid
              ? () => context.read<LearningBloc>().add(
                  SaveLearning(LearningAction.setFocus, {
                    'studentId': widget.board.student.id,
                    'minutes': minutes!,
                    'breakMinutes': pause!,
                    'goal': goal!,
                  }),
                )
              : null,
          child: Text(s.ddSave),
        ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  // Keyed by label: a field must not take over the text of one that moved.
  _NumberField(this.label, this.initial, this.onChanged, {this.helper})
    : super(key: ValueKey(label));
  final String label;
  final String? helper;
  final int? initial;
  final ValueChanged<int?> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      initialValue: initial?.toString(),
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      onChanged: (v) => onChanged(int.tryParse(v)),
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}

class _HomeworkLink extends StatelessWidget {
  const _HomeworkLink(this.open, this.selected, this.onChanged);
  final List<Homework> open;
  final String? selected;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final linked = open.where((h) => h.id == selected).firstOrNull;
    return ExpansionTile(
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
            onTap: () => onChanged(h.id == selected ? null : h.id),
          ),
      ],
    );
  }
}
