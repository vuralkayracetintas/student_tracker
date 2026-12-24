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

  List<Widget> progress(LearnerBoard board) {
    final r = LearnerReport(board);
    return [
      ...summaryTiles(context, r),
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
        ...topicTiles(context, r),
      ],
      ...feedbackTiles(context, s.learnFeedback, r.feedback),
    ];
  }

  List<Widget> topics(LearnerBoard board) {
    final r = LearnerReport(board);
    return [
      if (r.topics.isEmpty) Text(s.learnNoTopics),
      ...topicTiles(context, r),
    ];
  }

  List<Widget> weekly(LearnerBoard board) {
    final r = LearnerReport.week(board, week);
    void move(int days) =>
        jump(DateTime(week.year, week.month, week.day + days));
    return [
      PeriodBar(weekText(week), (by) => move(7 * by)),
      const SizedBox(height: 10),
      ...periodReport(context, r),
      if (widget.files != null && !r.isEmpty)
        AccountTile(
          s.repPrepare,
          s.repPdfInfo,
          Icons.picture_as_pdf_outlined,
          c.mint,
          () => show(_View.export),
        ),
    ];
  }

  String weekText(DateTime monday) {
    final last = DateTime(monday.year, monday.month, monday.day + 6);
    final first = DateFormat(
      monday.month == last.month ? 'd' : 'd MMM',
      'tr',
    ).format(monday);
    return '$first – ${DateFormat('d MMM yyyy', 'tr').format(last)}';
  }

  /// D80. The file holds the week that was on screen, for this child only.
  List<Widget> export(LearnerBoard board) => [
    AccountBanner(
      board.student.fullName,
      weekText(week),
      compact: true,
      color: c.mint,
    ),
    AccountSection(s.repPreview),
    ExportPanel(
      files: widget.files!,
      source: board,
      choices: [
        (
          title: s.repPdf,
          subtitle: s.repPdfInfo,
          icon: Icons.picture_as_pdf_outlined,
          build: () => reportPdf(
            s,
            student: board.student,
            report: LearnerReport.week(board, week),
            period: weekText(week),
            stem:
                '${fileStem(board.student.fullName)}-'
                '${DateFormat('yyyy-MM-dd').format(week)}',
            created: widget.now(),
          ),
        ),
      ],
      contents: s.repContentsInfo,
    ),
  ];
}
