part of 'learning_page.dart';

extension _ReportViews on _LearningPageState {
  String lessonStatus(LearnerLesson l) => switch (l.status) {
    LessonStatus.completed => l.attended == false ? s.ddAbsent : s.ddAttended,
    LessonStatus.cancelled => s.ddCancelled,
    LessonStatus.postponed => s.ddPostponed,
    LessonStatus.active when !l.pending => s.ddActive,
    _ => l.pending ? s.learnPending : s.ddPlanned,
  };

  Widget lessonTile(LearnerLesson l) => AccountTile(
    l.subject,
    [
      workDate(l.start),
      lessonStatus(l),
      if (l.attended == true && l.topic.isNotEmpty) l.topic,
    ].join(' · '),
    Icons.menu_book_outlined,
    l.attended == false
        ? c.pink
        : l.status == LessonStatus.completed
        ? c.mint
        : c.lavender,
    () => session.calendar(l.id),
  );

  List<Widget> history(LearnerBoard board) {
    final now = widget.now();
    final upcoming = board.upcoming(now), past = board.past(now);
    return [
      if (board.lessons.isEmpty) Text(s.learnNoHistory),
      if (upcoming.isNotEmpty) ...[
        AccountSection(s.learnUpcoming),
        for (final l in upcoming.take(5)) lessonTile(l),
        if (upcoming.length > 5)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(s.lessonCount(upcoming.length - 5)),
            children: [for (final l in upcoming.skip(5)) lessonTile(l)],
          ),
      ],
      if (past.isNotEmpty) ...[
        AccountSection(s.learnPast),
        for (final l in past) lessonTile(l),
      ],
    ];
  }

  String score(Score v) => s.learnScore(v.correct, v.wrong, v.blank);

  List<Widget> summary(LearnerReport r) => [
    AccountTile(
      s.learnAttendance,
      s.learnAttended(r.attended, r.missed),
      Icons.event_available_outlined,
      c.mint,
      null,
    ),
    AccountTile(
      s.learnWork,
      s.learnWorkCounts(r.assigned, r.completed, r.waiting, r.late),
      Icons.assignment_outlined,
      c.sun,
      null,
    ),
    if (r.exercises case final v?)
      AccountTile(
        s.learnExercises,
        score(v),
        Icons.edit_note_rounded,
        c.lavender,
        null,
      ),
    if (r.exams case final v?)
      AccountTile(
        s.learnExams,
        score(v),
        Icons.fact_check_outlined,
        c.pink,
        null,
      ),
  ];

  List<Widget> entries(String title, List<FeedbackEntry> items) => [
    if (items.isNotEmpty) AccountSection(title),
    for (final e in items)
      AccountTile(
        e.title,
        '${workDate(e.date)} · ${e.text}',
        Icons.chat_bubble_outline_rounded,
        c.lavender,
        null,
      ),
  ];

  List<Widget> topicTiles(LearnerReport r) => [
    for (final t in r.topics)
      AccountTile(
        t.topic,
        '${t.subject} · ${workDate(t.date)}',
        Icons.check_rounded,
        c.mint,
        null,
      ),
  ];

  List<Widget> progress(LearnerBoard board) {
    final r = LearnerReport(board);
    return [
      ...summary(r),
      if (widget.student)
        AccountTile(
          s.learnTopics,
          s.ddTopics,
          Icons.menu_book_outlined,
          c.mint,
          () => show(_View.topics),
        ),
      if (widget.student)
        ...practiceTiles(board)
      else if (r.topics.isNotEmpty) ...[
        AccountSection(s.ddTopics),
        ...topicTiles(r),
      ],
      ...entries(s.learnFeedback, r.feedback),
    ];
  }

  List<Widget> topics(LearnerBoard board) {
    final r = LearnerReport(board);
    return [if (r.topics.isEmpty) Text(s.learnNoTopics), ...topicTiles(r)];
  }

  List<Widget> weekly(LearnerBoard board) {
    final r = LearnerReport.week(board, week);
    final last = DateTime(week.year, week.month, week.day + 6);
    String day(DateTime d) => DateFormat('d MMM', 'tr').format(d);
    void move(int days) =>
        jump(DateTime(week.year, week.month, week.day + days));
    return [
      Row(
        children: [
          IconButton(
            tooltip: s.ddPrev,
            onPressed: () => move(-7),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              '${day(week)} – ${day(last)} ${last.year}',
              textAlign: TextAlign.center,
              style: AppType.body(16, 22, c.ink),
            ),
          ),
          IconButton(
            tooltip: s.ddNext,
            onPressed: () => move(7),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      const SizedBox(height: 10),
      if (r.attended + r.missed + r.assigned == 0 &&
          r.notes.isEmpty &&
          r.feedback.isEmpty &&
          r.exercises == null &&
          r.exams == null)
        Text(s.learnNoRecords)
      else ...[
        ...summary(r),
        if (r.topics.isNotEmpty) ...[
          AccountSection(s.ddTopics),
          ...topicTiles(r),
        ],
        ...entries(s.learnShared, r.notes),
        ...entries(s.learnFeedback, r.feedback),
      ],
    ];
  }
}
