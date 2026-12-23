part of 'lesson_page.dart';

Map<String, String> _visibility(AppLocalizations s) => {
  'private': s.ddPrivate,
  'student': s.student,
  'guardian': s.guardian,
  'both': s.ddBoth,
};

extension _Record on _LessonPageState {
  String statusLabel(Lesson l) => switch (l.status) {
    LessonStatus.planned => s.ddPlanned,
    LessonStatus.active => s.ddActive,
    LessonStatus.completed => s.ddCompleted,
    LessonStatus.cancelled => s.ddCancelled,
    LessonStatus.postponed => s.ddPostponed,
  };

  Future<bool> confirmAction(String title, String hint, String action) async {
    final cancel = s.cancelAction;
    return await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: Text(title),
            content: Text(hint),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(action),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> changeVisibility(Lesson lesson, LessonNote note) async {
    String? audience;
    if (note.visibility == 'private') {
      final strings = s;
      String? selected;
      audience = await showDialog<String>(
        context: context,
        builder: (dialog) => StatefulBuilder(
          builder: (_, update) => AlertDialog(
            scrollable: true,
            title: Text(strings.ddVisibility),
            content: _choices(
              _visibility(strings)..remove('private'),
              selected ?? '',
              (v) => update(() => selected = v),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(strings.cancelAction),
              ),
              FilledButton(
                onPressed: selected == null
                    ? null
                    : () => Navigator.pop(dialog, selected),
                child: Text(strings.ddShareAction),
              ),
            ],
          ),
        ),
      );
    } else if (await confirmAction(
      s.ddRevokeTitle,
      s.ddRevokeHint,
      s.ddRevokeNote,
    )) {
      audience = 'private';
    }
    if (!mounted || audience == null) return;
    bloc.add(
      Submit(Operation.transition, {
        'action': 'noteVisibility',
        'version': lesson.version,
        'noteId': note.id,
        'visibility': audience,
      }, id: lesson.id),
    );
  }

  List<Widget> record(Lesson l) {
    final active = l.status == LessonStatus.active;
    final finished = l.status == LessonStatus.completed;
    void act(String action) => bloc.add(
      Submit(Operation.transition, {
        'action': action,
        'version': l.version,
      }, id: l.id),
    );
    return [
      CustomPaint(
        painter: ProgramBackground(finished ? c.mint : c.lavender),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StudentAvatar(l.name, finished ? c.lavender : c.mint),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.name,
                      style: AppType.display(26, 31, c.cardInk),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${l.subject} · ${statusLabel(l)}',
                style: AppType.body(17, 24, c.cardInk),
              ),
              Text(
                '${date(l.start)} · ${l.minutes} ${s.ddMin}',
                style: AppType.body(16, 24, c.cardInk),
              ),
              SelectableText(
                [
                  l.online ? s.ddOnline : s.ddPlace,
                  if (l.location.isNotEmpty) l.location,
                ].join(' · '),
                style: AppType.body(15, 22, c.cardInk),
              ),
              if (bloc.teaching && (active || finished)) ...[
                Center(child: _Clock(l, key: ObjectKey(l))),
                Center(child: InkMark(Mark.underline, c.cardInk, 140, 12)),
              ],
              if (l.pending)
                Text(s.ddPending, style: AppType.body(15, 20, c.cardInk)),
            ],
          ),
        ),
      ),
      if (bloc.teaching) ...[
        const SizedBox(height: 12),
        if (active || l.status == LessonStatus.planned)
          _Pricing(l, key: ValueKey(l.version)),
        if (l.status == LessonStatus.planned) ...[
          if (l.pending)
            FilledButton(
              onPressed: () => show(_View.finish),
              child: Text(s.ddFinish),
            ),
          FilledButton(onPressed: () => act('start'), child: Text(s.ddStart)),
          OutlinedButton(
            onPressed: () => show(_View.reschedule),
            child: Text(s.ddMove),
          ),
          _Cancel(l),
        ] else if (active) ...[
          OutlinedButton(
            onPressed: () => act(l.running ? 'pause' : 'resume'),
            child: Text(l.running ? s.ddPause : s.ddResume),
          ),
          FilledButton(
            onPressed: () => show(_View.finish),
            child: Text(s.ddFinish),
          ),
          TextButton.icon(
            icon: const Icon(Icons.undo_rounded),
            label: Text(s.ddUndoStart),
            onPressed: () async {
              final confirmed = await confirmAction(
                s.ddUndoTitle,
                s.ddUndoHint,
                s.ddUndoStart,
              );
              if (!mounted || !confirmed) return;
              bloc.add(
                Submit(Operation.transition, {
                  'action': 'undoStart',
                  'confirmed': true,
                  'version': l.version,
                }, id: l.id),
              );
            },
          ),
        ] else if (finished) ...[
          if (l.evaluation.isNotEmpty)
            ListTile(title: Text(s.ddEvaluation), subtitle: Text(l.evaluation)),
          if (l.goal.isNotEmpty)
            ListTile(title: Text(s.ddGoal), subtitle: Text(l.goal)),
          if (l.credits > 0)
            Text(s.ddDebited)
          else
            Text(
              NumberFormat.currency(
                locale: 'tr_TR',
                symbol: '₺',
              ).format(l.amount / 100),
            ),
          OutlinedButton(
            onPressed: () => show(_View.finish),
            child: Text(s.ddCorrect),
          ),
        ] else if (!l.hasMakeup)
          FilledButton(
            onPressed: () => show(_View.makeup),
            child: Text(s.ddMakeup),
          ),
      ],
      if (finished) ...[
        if (l.topic.isNotEmpty) ...[heading(s.ddTopics), Text(l.topic)],
        Text(l.attended ? s.ddAttended : s.ddAbsent),
      ],
      if (l.topics.isNotEmpty)
        ExpansionTile(
          title: Text(s.ddTopicHistory),
          children: [
            for (final entry in l.topics)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: c.mint,
                  child: Icon(Icons.check_rounded, color: c.cardInk),
                ),
                title: Text(entry.topic),
                subtitle: Text(date(entry.start)),
              ),
          ],
        ),
      heading(s.ddNotes),
      for (final note in l.notes)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bloc.teaching)
                  Text(
                    _visibility(s)[note.visibility]!,
                    style: AppType.body(13, 19, c.muted),
                  ),
                Text(note.text),
                if (bloc.teaching)
                  TextButton.icon(
                    onPressed: () => changeVisibility(l, note),
                    icon: Icon(
                      note.visibility == 'private'
                          ? Icons.share_outlined
                          : Icons.lock_outline,
                    ),
                    label: Text(
                      note.visibility == 'private'
                          ? s.ddShareNote
                          : s.ddRevokeNote,
                    ),
                  ),
                if (note.hasAttachment)
                  TextButton.icon(
                    onPressed: () => bloc.add(OpenAttachment(l.id, note.id)),
                    icon: const Icon(Icons.image_outlined),
                    label: Text(s.ddOpenImage),
                  ),
              ],
            ),
          ),
        ),
      if (state.image case final image?)
        Image.memory(
          base64Decode(image),
          cacheWidth: 640,
          errorBuilder: (_, _, _) => Text(s.serviceError),
        ),
      if (bloc.teaching)
        OutlinedButton.icon(
          onPressed: () => show(_View.note),
          icon: const Icon(Icons.add),
          label: Text(s.ddNote),
        ),
      if (l.previous.isNotEmpty) ...[
        heading(s.ddPrevious),
        for (final text in l.previous) Text(text),
      ],
    ];
  }
}

class _Cancel extends StatefulWidget {
  const _Cancel(this.lesson);
  final Lesson lesson;
  @override
  State<_Cancel> createState() => _CancelState();
}

class _CancelState extends State<_Cancel> {
  String scope = 'one';
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return ExpansionTile(
      title: Text(s.ddChange),
      children: [
        if (widget.lesson.series)
          _choices(_scope(s), scope, (v) => setState(() => scope = v)),
        Text(s.ddNoCharge),
        for (final action in ['postpone', 'cancel'])
          OutlinedButton(
            onPressed: () => context.read<LessonBloc>().add(
              Submit(Operation.transition, {
                'version': widget.lesson.version,
                'action': action,
                'scope': scope,
              }, id: widget.lesson.id),
            ),
            child: Text(action == 'postpone' ? s.ddPostpone : s.ddCancel),
          ),
      ],
    );
  }
}

class _Clock extends StatefulWidget {
  const _Clock(this.lesson, {super.key});
  final Lesson lesson;
  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  final watch = Stopwatch();
  Timer? timer;
  @override
  void initState() {
    super.initState();
    if (widget.lesson.running) {
      watch.start();
      timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        Duration(seconds: widget.lesson.seconds + watch.elapsed.inSeconds)
            .toString()
            .split('.')
            .first,
        textAlign: TextAlign.center,
        style: AppType.display(48, 54, AppColors.of(context).cardInk),
      ),
    ),
  );
}

class _RecordForm extends StatefulWidget {
  const _RecordForm(this.lesson, {required this.note});
  final Lesson lesson;
  final bool note;
  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  late final l = widget.lesson;
  late final correcting = l.status == LessonStatus.completed;
  late bool attended = l.attended, chargeAbsent = !l.attended && l.billable;
  late String topic = l.topic,
      evaluation = l.evaluation,
      goal = l.goal,
      seconds = correcting ? '${l.seconds}' : '';
  late bool manual =
      correcting || l.status == LessonStatus.planned || l.seconds > 86400;
  bool get needsSeconds => manual && (correcting || attended || chargeAbsent);
  String note = '', visibility = 'private', reason = '';
  String? attachment;
  bool imageError = false, picking = false;

  Future<void> pick() async {
    setState(() => picking = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 65,
        requestFullMetadata: false,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        imageError = bytes.length > 60000;
        attachment = imageError ? null : base64Encode(bytes);
      });
    } catch (_) {
      if (mounted) setState(() => imageError = true);
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  void submit() {
    final event = widget.note
        ? Submit(Operation.notes, {
            'text': note,
            'visibility': visibility,
            'attachment': ?attachment,
          }, id: l.id)
        : Submit(correcting ? Operation.correct : Operation.complete, {
            'version': l.version,
            'attended': attended,
            'chargeAbsent': !attended && chargeAbsent,
            'topic': topic,
            'evaluation': evaluation,
            'goal': goal,
            if (needsSeconds) 'seconds': int.parse(seconds),
            if (correcting) 'reason': reason,
          }, id: l.id);
    context.read<LessonBloc>().add(event);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final parsed = int.tryParse(seconds);
    final invalid =
        !widget.note &&
        ((correcting && reason.trim().isEmpty) ||
            (needsSeconds &&
                (parsed == null ||
                    parsed < (correcting ? 0 : 1) ||
                    parsed > 86400)));
    return BlocListener<LessonBloc, LessonState>(
      listenWhen: (_, next) => next.failure == Failure.durationRequired,
      listener: (_, next) => setState(() => manual = true),
      child: _FormColumn([
        Text(l.name, style: AppType.display(22, 28, colors.ink)),
        if (widget.note) ...[
          _field(s.ddNotes, note, (v) => note = v, lines: 4),
          Text(s.ddVisibility),
          _choices(
            _visibility(s),
            visibility,
            (v) => setState(() => visibility = v),
          ),
          OutlinedButton(
            onPressed: picking ? null : pick,
            child: Text(s.ddImage),
          ),
          if (imageError) Text(s.ddImageError),
          if (attachment != null) ...[
            Image.memory(base64Decode(attachment!), height: 100),
            TextButton(
              onPressed: () => setState(() => attachment = null),
              child: Text(s.ddRemove),
            ),
          ],
        ] else ...[
          Text(
            '${s.ddPriceType} · ${_priceLabels(s)[l.pricing]}',
            style: AppType.body(16, 22, colors.ink),
          ),
          if (!manual) ...[
            Text(s.ddRecordedTime),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.mint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: _Clock(widget.lesson, key: ObjectKey(widget.lesson)),
            ),
          ],
          _choices(
            {'yes': s.ddAttended, 'no': s.ddAbsent},
            attended ? 'yes' : 'no',
            (v) => setState(() => attended = v == 'yes'),
          ),
          if (!attended)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: chargeAbsent,
              onChanged: (v) => setState(() => chargeAbsent = v!),
              title: Text(s.ddCharge),
            ),
          if (needsSeconds) ...[
            if (!correcting) Text(s.ddDurationRequired),
            _field(
              s.ddSeconds,
              seconds,
              (v) => setState(() => seconds = v),
              number: true,
            ),
          ],
          if (!correcting && attended && l.status == LessonStatus.active)
            Text(s.ddWhat, style: AppType.display(23, 28, colors.ink)),
          _field(s.ddTopics, topic, (v) => topic = v, lines: 2),
          _field(s.ddEvaluation, evaluation, (v) => evaluation = v, lines: 2),
          _field(s.ddGoal, goal, (v) => goal = v),
          if (correcting)
            _field(s.ddReason, reason, (v) => setState(() => reason = v)),
        ],
        FilledButton(
          onPressed: picking || invalid ? null : submit,
          child: Text(widget.note || correcting ? s.ddSave : s.ddComplete),
        ),
      ]),
    );
  }
}

Map<String, String> _priceLabels(AppLocalizations s) => {
  'free': s.ddFree,
  'fixed': s.ddFixed,
  'hourly': s.ddHourly,
  'package': s.ddPackage,
};

class _Pricing extends StatefulWidget {
  const _Pricing(this.lesson, {super.key});
  final Lesson lesson;
  @override
  State<_Pricing> createState() => _PricingState();
}

class _PricingState extends State<_Pricing> {
  late String pricing = widget.lesson.pricing;
  late String rate = widget.lesson.rate.toString();
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final labels = _priceLabels(s);
    final lesson = widget.lesson;
    final paid = pricing == 'fixed' || pricing == 'hourly';
    return ExpansionTile(
      title: Text(labels[lesson.pricing]!),
      subtitle: lesson.rate > 0
          ? Text(
              NumberFormat.currency(
                locale: 'tr_TR',
                symbol: '₺',
              ).format(lesson.rate / 100),
            )
          : null,
      children: [
        _choices(labels, pricing, (v) => setState(() => pricing = v)),
        if (paid) _field(s.ddRate, rate, (v) => rate = v, number: true),
        OutlinedButton(
          onPressed: () => context.read<LessonBloc>().add(
            Submit(Operation.transition, {
              'version': lesson.version,
              'action': 'price',
              'pricing': pricing,
              'rate': paid ? int.tryParse(rate) ?? 0 : 0,
            }, id: lesson.id),
          ),
          child: Text(s.ddSave),
        ),
      ],
    );
  }
}
