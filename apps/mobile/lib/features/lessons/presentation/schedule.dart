part of 'lesson_page.dart';

extension _Schedule on _LessonPageState {
  List<Widget> calendar(CalendarWeek week) {
    final day = state.day;
    DateTime offset(int days) => DateTime(day.year, day.month, day.day + days);
    void go(DateTime value) {
      deferredDay = null;
      bloc.add(Refresh(value));
    }

    final items = week.on(day);
    Widget row(Lesson l, bool pending) => tile(
      '${pending ? date(l.start) : DateFormat.Hm().format(l.start)}  ·  ${l.name}',
      '${l.subject} · ${statusLabel(l)} · ${l.minutes} ${s.ddMin}',
      () => bloc.add(Refresh(day, l.id)),
      name: l.name,
      color: pending ? c.sun : c.mint,
    );
    return [
      Container(
        decoration: BoxDecoration(
          color: c.soft,
          borderRadius: BorderRadius.circular(22),
        ),
        padding: const EdgeInsets.all(6),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final size = (bounds.maxWidth / 7).clamp(46.0, 74.0);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 1; i <= 7; i++)
                    Builder(
                      builder: (context) {
                        final d = offset(i - day.weekday);
                        final selected = i == day.weekday;
                        final ink = selected ? c.cardInk : c.ink;
                        return Semantics(
                          selected: selected,
                          button: true,
                          child: InkWell(
                            onTap: () => go(d),
                            child: Container(
                              width: size,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: selected ? c.lavender : null,
                                borderRadius: BorderRadius.circular(19),
                              ),
                              child: Column(
                                children: [
                                  FittedBox(
                                    child: Text(
                                      DateFormat.E('tr').format(d),
                                      style: AppType.body(12, 16, ink),
                                    ),
                                  ),
                                  Text(
                                    '${d.day}',
                                    style: AppType.display(21, 27, ink),
                                  ),
                                  CircleAvatar(
                                    radius: 2.5,
                                    backgroundColor: week.on(d).isEmpty
                                        ? Colors.transparent
                                        : ink,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
      Row(
        children: [
          IconButton(
            onPressed: () => go(offset(-7)),
            tooltip: s.ddPrev,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: TextButton(
              onPressed: () async {
                final value = await _pickDay(context, day);
                if (value != null && !bloc.isClosed) go(value);
              },
              child: Text(
                DateFormat('EEEE · yyyy', 'tr').format(day),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          IconButton(
            onPressed: () => go(offset(7)),
            tooltip: s.ddNext,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      if (items.isEmpty)
        Padding(padding: const EdgeInsets.all(14), child: Text(s.noLessons)),
      for (final l in items) row(l, false),
      if (bloc.teaching || bloc.requesting) ...[
        tile(
          s.ddRequests,
          '${week.requests.length} · ${s.ddWaiting}',
          () => show(_View.requests),
          color: c.pink,
        ),
        if (bloc.teaching)
          tile(
            s.ddHours,
            s.ddEditWeek,
            () => show(_View.hours),
            icon: Icons.calendar_today_outlined,
          ),
        FilledButton.icon(
          onPressed: () => show(_View.plan),
          icon: const Icon(Icons.add),
          label: Text(bloc.teaching ? s.ddPlan : s.ddRequest),
        ),
      ],
      if (week.pending.isNotEmpty) ...[
        heading(s.ddPending),
        for (final l in week.pending) row(l, true),
      ],
    ];
  }

  List<Widget> sent(CalendarWeek week) => [
    CustomPaint(
      painter: ProgramBackground(c.mint),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        child: Text(s.learnSentInfo, style: AppType.body(17, 24, c.cardInk)),
      ),
    ),
    const SizedBox(height: 14),
    FilledButton(
      onPressed: () => show(_View.requests),
      child: Text(s.ddRequests),
    ),
    TextButton(
      onPressed: () => bloc.add(Refresh(calendarDay)),
      child: Text(s.calendar),
    ),
  ];

  List<Widget> requests(CalendarWeek week) => [
    if (week.requests.isEmpty) Text(s.ddEmpty),
    for (final r in week.requests) ...[
      CustomPaint(
        painter: ProgramBackground(c.lavender),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Row(
            children: [
              StudentAvatar(r.name, c.mint),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name, style: AppType.display(22, 28, c.cardInk)),
                    Text(
                      '${date(r.start)} · ${r.minutes} ${s.ddMin}',
                      style: AppType.body(15, 21, c.cardInk),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      if (r.proposed == bloc.teaching)
        Text(s.ddWaiting)
      else
        Wrap(
          spacing: 8,
          children: [
            for (final act in ['accept', 'reject'])
              OutlinedButton(
                onPressed: () => bloc.add(
                  Submit(Operation.answer, {'action': act}, id: r.id),
                ),
                child: Text(act == 'accept' ? s.ddAccept : s.ddReject),
              ),
            if (bloc.teaching)
              FilledButton(
                onPressed: () {
                  proposal = r;
                  show(_View.proposal);
                },
                child: Text(s.ddPropose),
              ),
          ],
        ),
    ],
  ];
}

Future<DateTime?> _pickDay(BuildContext context, DateTime initial) =>
    showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2099, 12, 31),
    );

class _PlanForm extends StatefulWidget {
  const _PlanForm(this.view, this.proposal);
  final _View view;
  final LessonRequest? proposal;
  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  late final bloc = context.read<LessonBloc>();
  late final lesson = bloc.state.detail;
  late final proposing = widget.view == _View.proposal;
  late final initial = proposing
      ? widget.proposal!.start
      : lesson?.start ?? bloc.state.day;
  late DateTime day = initial;
  late TimeOfDay time = lesson != null || proposing
      ? TimeOfDay.fromDateTime(initial)
      : const TimeOfDay(hour: 14, minute: 0);
  late String minutes =
      '${proposing ? widget.proposal!.minutes : lesson?.minutes ?? 60}';
  late String location = lesson?.location ?? '';
  late bool online = lesson?.online ?? false;
  String count = '1',
      interval = '1',
      pricing = 'free',
      rate = '',
      scope = 'one';
  Student? selected;
  GroupSummary? group;
  // Membership may have changed since the group was picked.
  GroupSummary? get currentGroup =>
      bloc.state.week?.groups.where((g) => g.id == group?.id).firstOrNull ??
      group;
  late final students = context.read<StudentsCubit>();

  @override
  void initState() {
    super.initState();
    if (widget.view == _View.plan) {
      if (bloc.teaching) {
        students.load();
      } else {
        selected = bloc.state.week!.students.firstOrNull;
      }
    }
  }

  void submit() {
    final start = DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
    );
    final slot = <String, Object>{
      'startsAt': start.toUtc().toIso8601String(),
      'minutes': int.tryParse(minutes) ?? 0,
    };
    if (proposing) {
      bloc.add(
        Submit(Operation.answer, {
          ...slot,
          'action': 'propose',
        }, id: widget.proposal!.id),
      );
      return;
    }
    if (bloc.requesting) {
      bloc.add(Submit(Operation.request, {...slot, 'studentId': selected!.id}));
      return;
    }
    slot.addAll({'online': online, 'location': location});
    if (lesson != null) {
      final move = widget.view == _View.reschedule;
      bloc.add(
        Submit(Operation.transition, {
          ...slot,
          'action': move ? 'reschedule' : 'makeup',
          'version': lesson!.version,
          if (move) 'scope': scope,
        }, id: lesson!.id),
      );
      return;
    }
    final currentGroup = this.currentGroup;
    bloc.add(
      Submit(Operation.plan, {
        ...slot,
        if (currentGroup == null)
          'studentId': selected!.id
        else ...{
          'groupId': currentGroup.id,
          'groupVersion': currentGroup.version,
        },
        'count': int.tryParse(count) ?? 0,
        'intervalWeeks': int.tryParse(interval) ?? 0,
        'pricing': pricing,
        'rate': pricing == 'hourly' || pricing == 'fixed'
            ? parseMoney(rate) ?? 0
            : 0,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final planning = widget.view == _View.plan;
    final lookup = context.watch<StudentsCubit>().state;
    final page = lookup.page;
    return _FormColumn([
      if (planning) ...[
        if (currentGroup case final g?) ...[
          ListTile(
            title: Text(g.name),
            subtitle: Text(g.subject),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => setState(() => group = null),
          ),
          Text(s.classDefault),
        ] else if (selected case final student?)
          ListTile(
            title: Text(student.fullName),
            subtitle: Text(student.subject),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => setState(() {
              selected = null;
              // The suggested price belongs to that student only.
              pricing = 'free';
              rate = '';
            }),
          )
        else ...[
          if (bloc.teaching) ...[
            if (bloc.state.week!.groups.isNotEmpty)
              ExpansionTile(
                title: Text(s.classGroups),
                children: [
                  for (final g in bloc.state.week!.groups)
                    ListTile(
                      title: Text(g.name),
                      subtitle: Text(g.subject),
                      onTap: () => setState(() => group = g),
                    ),
                ],
              ),
            _field(s.ddSearch, students.query, students.search),
            if (lookup.error != null)
              TextButton(onPressed: students.retry, child: Text(s.retry))
            else if (page == null)
              const LinearProgressIndicator()
            else if (page.items.isEmpty)
              Text(s.ddNoStudent),
          ],
          for (final student
              in (bloc.teaching
                  ? page?.items ?? <Student>[]
                  : bloc.state.week!.students))
            ListTile(
              title: Text(student.fullName),
              subtitle: Text(student.subject),
              leading: StudentAvatar(
                student.fullName,
                AppColors.of(context).mint,
              ),
              onTap: () => setState(() {
                selected = student;
                pricing = student.pricing;
                rate = student.rate > 0 ? moneyText(student.rate) : '';
              }),
            ),
          if (page case final p?)
            Wrap(
              children: [
                if (p.page > 1)
                  TextButton(
                    onPressed: () => students.load(page: p.page - 1),
                    child: Text(s.ddPrev),
                  ),
                if (p.hasNext)
                  TextButton(
                    onPressed: () => students.load(page: p.page + 1),
                    child: Text(s.ddNext),
                  ),
              ],
            ),
        ],
      ] else
        Text(proposing ? widget.proposal!.name : lesson!.name),
      Wrap(
        spacing: 8,
        children: [
          OutlinedButton(
            onPressed: () async {
              final d = await _pickDay(context, day);
              if (mounted && d != null) setState(() => day = d);
            },
            child: Text(DateFormat.yMMMd('tr').format(day)),
          ),
          OutlinedButton(
            onPressed: () async {
              final t = await showTimePicker(
                context: context,
                initialTime: time,
              );
              if (mounted && t != null) setState(() => time = t);
            },
            child: Text(time.format(context)),
          ),
        ],
      ),
      _field(s.ddMinutes, minutes, (v) => minutes = v, number: true),
      if (bloc.teaching && !proposing) ...[
        _choices(
          {'online': s.ddOnline, 'place': s.ddPlace},
          online ? 'online' : 'place',
          (v) => setState(() => online = v == 'online'),
        ),
        _field(s.ddLocation, location, (v) => location = v),
        if (planning) ...[
          ExpansionTile(
            title: Text(s.ddRepeat),
            children: [
              _field(s.ddCount, count, (v) => count = v, number: true),
              _field(s.ddInterval, interval, (v) => interval = v, number: true),
            ],
          ),
          _choices(
            {
              'free': s.ddFree,
              'package': s.ddPackage,
              'fixed': s.ddFixed,
              'hourly': s.ddHourly,
            },
            pricing,
            (v) => setState(() => pricing = v),
          ),
          if (pricing == 'hourly' || pricing == 'fixed')
            KeyedSubtree(
              // A new selection brings its own suggested rate.
              key: ValueKey(('rate', selected?.id)),
              child: _field(s.ddRate, rate, (v) => rate = v),
            ),
        ],
        if (lesson?.series == true && widget.view == _View.reschedule)
          _choices(_scope(s), scope, (v) => setState(() => scope = v)),
      ],
      FilledButton(
        onPressed: planning && selected == null && group == null
            ? null
            : submit,
        child: Text(proposing ? s.ddPropose : s.ddSave),
      ),
    ]);
  }
}

class _Hours extends StatefulWidget {
  const _Hours(this.initial);
  final Availability? initial;
  @override
  State<_Hours> createState() => _HoursState();
}

class _HoursState extends State<_Hours> {
  late final days = [
    ...(widget.initial?.weekdays ?? [1, 2, 3, 4, 5]),
  ];
  late final holidays = [...?widget.initial?.holidays];
  late int start = widget.initial?.start ?? 540,
      end = widget.initial?.end ?? 1080;
  late String gap = '${widget.initial?.gap ?? 0}';
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    Widget picker(int n, bool first) {
      final t = TimeOfDay(hour: (n ~/ 60) % 24, minute: n % 60);
      return OutlinedButton(
        onPressed: () async {
          final v = await showTimePicker(context: context, initialTime: t);
          if (v == null || !mounted) return;
          final minutes = v.hour * 60 + v.minute;
          setState(() {
            if (first) {
              start = minutes;
            } else {
              end = minutes == 0 ? 1440 : minutes;
            }
          });
        },
        child: Text(
          '${first ? s.ddStartAt : s.ddEndAt} · ${n == 1440 ? '24:00' : t.format(context)}',
        ),
      );
    }

    return _FormColumn([
      Wrap(
        spacing: 6,
        children: [
          for (int i = 1; i <= 7; i++)
            FilterChip(
              label: Text(DateFormat.E('tr').format(DateTime(2024, 1, i))),
              selected: days.contains(i),
              onSelected: (v) => setState(() {
                if (v) {
                  days.add(i);
                } else {
                  days.remove(i);
                }
              }),
            ),
        ],
      ),
      picker(start, true),
      picker(end, false),
      _field(s.ddGap, gap, (v) => gap = v, number: true),
      Wrap(
        spacing: 6,
        children: [
          for (final d in holidays)
            InputChip(
              label: Text(d),
              onDeleted: () => setState(() => holidays.remove(d)),
            ),
        ],
      ),
      OutlinedButton(
        onPressed: () async {
          final d = await _pickDay(context, DateTime.now());
          if (d == null || !mounted) return;
          final key = DateFormat('yyyy-MM-dd').format(d);
          if (!holidays.contains(key)) setState(() => holidays.add(key));
        },
        child: Text(s.ddHoliday),
      ),
      FilledButton(
        onPressed: () => context.read<LessonBloc>().add(
          Submit(Operation.hours, {
            'weekdays': days.toList(),
            'start': start,
            'end': end,
            'gap': int.tryParse(gap) ?? -1,
            'holidays': holidays.toList(),
          }),
        ),
        child: Text(s.ddSave),
      ),
    ]);
  }
}
