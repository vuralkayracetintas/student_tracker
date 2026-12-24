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
        if (l.groupName case final name?) ...[
          heading(name),
          Text(s.classPersonal),
          Wrap(
            spacing: 8,
            children: [
              for (final p in l.participants)
                ChoiceChip(
                  label: Text(
                    [
                      p.name,
                      if (p.attended != null)
                        p.attended! ? s.ddAttended : s.ddAbsent,
                    ].join(' · '),
                  ),
                  selected: p.id == l.id,
                  onSelected: (_) => bloc.add(Refresh(state.day, p.id)),
                ),
            ],
          ),
        ],
        if (finished && l.homework.isNotEmpty) ...[
          heading(s.classWork),
          for (final title in l.homework) Text(title),
        ],
        if (active && l.checks.isNotEmpty) ...[
          heading(s.classSubmitted),
          for (final title in l.checks) Text(title),
        ],
        if (active || l.status == LessonStatus.planned)
          _Pricing(l, key: ValueKey(l.version)),
        if (l.status == LessonStatus.planned) ...[
          if (l.pending)
            FilledButton(
              onPressed: () => show(_View.finish),
              child: Text(l.groupName == null ? s.ddFinish : s.classAttendance),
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
            child: Text(l.groupName == null ? s.ddFinish : s.classAttendance),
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
          if (context.read<SessionCubit>().hasSummaries) ...[
            const SizedBox(height: 10),
            tile(
              s.sumTitle,
              s.sumEntry,
              () => context.read<SessionCubit>().summary(l.id),
              icon: Icons.auto_awesome_outlined,
            ),
          ],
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
      if (l.summary case final summary?) ...[
        heading(s.sumFromTeacher),
        if (summary.evaluation.isNotEmpty)
          ListTile(
            title: Text(s.sumEvaluation),
            subtitle: Text(summary.evaluation),
          ),
        if (summary.practice.isNotEmpty)
          ListTile(
            title: Text(s.sumPractice),
            subtitle: Text(summary.practice),
          ),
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
  const _RecordForm(this.lesson, {required this.note, this.draft});
  final Lesson lesson;
  final _RecordDraft? draft;
  final bool note;
  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _AttendanceDraft {
  bool attended = true, charge = false;
  String evaluation = '', goal = '';
  Fields serialize(Participant p) => {
    'id': p.id,
    'version': p.version,
    'attended': attended,
    'chargeAbsent': !attended && charge,
    'evaluation': evaluation,
    'goal': goal,
  };
}

class _RecordDraft {
  _RecordDraft(Lesson l)
    : attended = l.attended,
      chargeAbsent = !l.attended && l.billable,
      topic = l.topic,
      evaluation = l.evaluation,
      goal = l.goal,
      seconds = l.status == LessonStatus.completed ? '${l.seconds}' : '',
      drafts = {for (final p in l.participants) p.id: _AttendanceDraft()},
      assigned = {for (final p in l.participants) p.id};
  bool attended, chargeAbsent, manual = false, assign = false;
  String topic, evaluation, goal, seconds;
  String workTitle = '', workText = '', workType = 'questions';
  DateTime deadline = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 1, hours: 18));
  final Map<String, _AttendanceDraft> drafts;
  final Set<String> assigned;
}

class _RecordFormState extends State<_RecordForm> {
  Lesson get l => widget.lesson;
  late final correcting = l.status == LessonStatus.completed;
  late final group = !widget.note && !correcting && l.participants.isNotEmpty;
  late final draft = widget.draft ?? _RecordDraft(l);
  bool get manual =>
      correcting ||
      l.status == LessonStatus.planned ||
      l.seconds > 86400 ||
      draft.manual;
  bool get needsSeconds =>
      manual &&
      (group
          ? l.participants.map(entry).any((d) => d.attended || d.charge)
          : correcting || draft.attended || draft.chargeAbsent);
  String note = '', visibility = 'private', reason = '';
  // A refresh may drop a participant while the draft still remembers them.
  List<String> get recipients => [
    for (final p in l.participants)
      if (draft.assigned.contains(p.id)) p.id,
  ];
  _AttendanceDraft entry(Participant p) =>
      draft.drafts.putIfAbsent(p.id, _AttendanceDraft.new);
  Fields get homework => {
    'title': draft.workTitle,
    'text': draft.workText,
    'type': draft.workType,
    'dueAt': draft.deadline.toUtc().toIso8601String(),
    if (group) 'lessonIds': recipients,
  };
  String? attachment;
  bool imageError = false, picking = false;

  Widget attendanceRow(AppLocalizations s, Participant p, _AttendanceDraft d) =>
      Card(
        key: ValueKey(p.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                p.name,
                style: AppType.body(18, 24, AppColors.of(context).ink),
              ),
              Text(
                '${s.ddPriceType} · ${_priceLabels(s)[p.pricing]}',
                style: AppType.body(
                  14,
                  20,
                  AppColors.of(context).muted,
                  bold: false,
                ),
              ),
              _choices(
                {'yes': s.ddAttended, 'no': s.ddAbsent},
                d.attended ? 'yes' : 'no',
                (v) => setState(() {
                  d.attended = v == 'yes';
                  d.charge = false;
                }),
              ),
              if (!d.attended)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: d.charge,
                  onChanged: (v) => setState(() => d.charge = v!),
                  title: Text(s.ddCharge),
                ),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(s.ddEvaluation),
                children: [
                  _field(
                    s.ddEvaluation,
                    d.evaluation,
                    (v) => d.evaluation = v,
                    lines: 2,
                  ),
                  const SizedBox(height: 10),
                  _field(s.ddGoal, d.goal, (v) => d.goal = v),
                ],
              ),
            ],
          ),
        ),
      );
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
        : group
        ? Submit(Operation.attendance, {
            'topic': draft.topic,
            if (draft.assign) 'homework': homework,
            if (needsSeconds) 'seconds': int.parse(draft.seconds),
            'participants': [
              for (final p in l.participants) entry(p).serialize(p),
            ],
          }, id: l.id)
        : Submit(correcting ? Operation.correct : Operation.complete, {
            'version': l.version,
            'attended': draft.attended,
            'chargeAbsent': !draft.attended && draft.chargeAbsent,
            'topic': draft.topic,
            if (draft.assign) 'homework': homework,
            'evaluation': draft.evaluation,
            'goal': draft.goal,
            if (needsSeconds) 'seconds': int.parse(draft.seconds),
            if (correcting) 'reason': reason,
          }, id: l.id);
    context.read<LessonBloc>().add(event);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final parsed = int.tryParse(draft.seconds);
    final invalid =
        !widget.note &&
        ((draft.assign &&
                (draft.workTitle.trim().isEmpty ||
                    draft.workTitle.trim().length > 120 ||
                    (group && recipients.isEmpty))) ||
            (correcting && reason.trim().isEmpty) ||
            (needsSeconds &&
                (parsed == null ||
                    parsed < (correcting ? 0 : 1) ||
                    parsed > 86400)));
    return BlocListener<LessonBloc, LessonState>(
      listenWhen: (_, next) => next.failure == Failure.durationRequired,
      listener: (_, next) => setState(() => draft.manual = true),
      child: _FormColumn([
        Text(
          group ? l.groupName! : l.name,
          style: AppType.display(22, 28, colors.ink),
        ),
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
          if (!group)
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
          if (group)
            for (final p in l.participants) attendanceRow(s, p, entry(p))
          else
            _choices(
              {'yes': s.ddAttended, 'no': s.ddAbsent},
              draft.attended ? 'yes' : 'no',
              (v) => setState(() => draft.attended = v == 'yes'),
            ),
          if (!group && !draft.attended)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: draft.chargeAbsent,
              onChanged: (v) => setState(() => draft.chargeAbsent = v!),
              title: Text(s.ddCharge),
            ),
          if (needsSeconds) ...[
            if (!correcting) Text(s.ddDurationRequired),
            _field(
              s.ddSeconds,
              draft.seconds,
              (v) => setState(() => draft.seconds = v),
              number: true,
            ),
          ],
          if (!correcting && draft.attended && l.status == LessonStatus.active)
            Text(s.ddWhat, style: AppType.display(23, 28, colors.ink)),
          _field(s.ddTopics, draft.topic, (v) => draft.topic = v, lines: 2),
          if (!group)
            _field(
              s.ddEvaluation,
              draft.evaluation,
              (v) => draft.evaluation = v,
              lines: 2,
            ),
          if (!group) _field(s.ddGoal, draft.goal, (v) => draft.goal = v),
          if (!correcting)
            CheckboxListTile(
              title: Text(s.classAssign),
              value: draft.assign,
              onChanged: (v) => setState(() => draft.assign = v!),
              contentPadding: EdgeInsets.zero,
            ),
          if (draft.assign) ...[
            if (group) ...[
              Text(s.classTarget),
              Wrap(
                spacing: 6,
                children: [
                  for (final p in l.participants)
                    FilterChip(
                      label: Text(p.name),
                      selected: draft.assigned.contains(p.id),
                      onSelected: (v) => setState(() {
                        if (v) {
                          draft.assigned.add(p.id);
                        } else {
                          draft.assigned.remove(p.id);
                        }
                      }),
                    ),
                ],
              ),
            ],
            _field(
              s.classTitle,
              draft.workTitle,
              (v) => setState(() => draft.workTitle = v),
              limit: 120,
            ),
            _field(
              s.classText,
              draft.workText,
              (v) => draft.workText = v,
              lines: 2,
            ),
            _choices(
              workTypes(s),
              draft.workType,
              (v) => setState(() => draft.workType = v),
            ),
            Text(s.classDue),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () async {
                    final d = await _pickDay(context, draft.deadline);
                    if (mounted && d != null) {
                      setState(
                        () => draft.deadline = DateTime(
                          d.year,
                          d.month,
                          d.day,
                          draft.deadline.hour,
                          draft.deadline.minute,
                        ),
                      );
                    }
                  },
                  child: Text(DateFormat.yMMMd('tr').format(draft.deadline)),
                ),
                OutlinedButton(
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(draft.deadline),
                    );
                    if (mounted && t != null) {
                      setState(
                        () => draft.deadline = DateTime(
                          draft.deadline.year,
                          draft.deadline.month,
                          draft.deadline.day,
                          t.hour,
                          t.minute,
                        ),
                      );
                    }
                  },
                  child: Text(
                    TimeOfDay.fromDateTime(draft.deadline).format(context),
                  ),
                ),
              ],
            ),
          ],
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
  late String rate = widget.lesson.rate > 0
      ? moneyText(widget.lesson.rate)
      : '';
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final labels = _priceLabels(s);
    final lesson = widget.lesson;
    final paid = pricing == 'fixed' || pricing == 'hourly';
    return ExpansionTile(
      title: Text(labels[lesson.pricing]!),
      subtitle: lesson.rate > 0 ? Text(money(lesson.rate)) : null,
      children: [
        _choices(labels, pricing, (v) => setState(() => pricing = v)),
        if (paid) _field(s.ddRate, rate, (v) => rate = v),
        OutlinedButton(
          onPressed: () => context.read<LessonBloc>().add(
            Submit(Operation.transition, {
              'version': lesson.version,
              'action': 'price',
              'pricing': pricing,
              'rate': paid ? parseMoney(rate) ?? 0 : 0,
            }, id: lesson.id),
          ),
          child: Text(s.ddSave),
        ),
      ],
    );
  }
}
