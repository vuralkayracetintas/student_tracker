import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/student_avatar.dart';
import '../../../design_system/teacher_navigation.dart' show CapsuleNavigation;
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../../classroom/domain/classroom.dart';
import '../../classroom/presentation/work_types.dart';
import '../../lessons/domain/lessons.dart' show LessonStatus;
import '../domain/learning.dart';
import 'learning_bloc.dart';

part 'homework.dart';
part 'plan.dart';
part 'reports.dart';

enum _View {
  home,
  homework,
  work,
  progress,
  topics,
  plan,
  children,
  history,
  week,
}

class LearningPage extends StatefulWidget {
  const LearningPage({
    super.key,
    required this.student,
    required this.active,
    required this.resumeRevision,
    required this.now,
  });

  /// False for a guardian, whose screens never write.
  final bool student;

  /// False while a lesson screen covers this page.
  final bool active;
  final int resumeRevision;
  final DateTime Function() now;
  @override
  State<LearningPage> createState() => _LearningPageState();
}

class _LearningPageState extends State<LearningPage> {
  late final bloc = context.read<LearningBloc>();
  _View view = _View.home;
  _View workParent = _View.homework;
  String? workId;
  // A reload was skipped to protect a draft or an unanswered save.
  bool stale = false;
  late DateTime week = LearnerReport.weekStart(widget.now());
  AppLocalizations get s => AppLocalizations.of(context);
  AppColors get c => AppColors.of(context);
  SessionCubit get session => context.read<SessionCubit>();

  @override
  void didUpdateWidget(LearningPage old) {
    super.didUpdateWidget(old);
    final returned = widget.active && !old.active;
    if (returned ||
        widget.active && widget.resumeRevision != old.resumeRevision) {
      stale = drafting || bloc.state.retry is SaveLearning;
      if (!stale) bloc.add(const OpenLearner());
    }
  }

  /// True while a form that may hold unsaved input is on screen.
  bool get drafting {
    final board = bloc.state.board;
    if (!widget.student || board == null) return false;
    return view == _View.plan ||
        view == _View.work && board.openHomework.any((h) => h.id == workId);
  }

  void show(_View next) {
    setState(() => view = next);
    if (!stale || drafting) return;
    stale = false;
    bloc.add(const OpenLearner());
  }

  void jump(DateTime monday) => setState(() => week = monday);
  void openWork(Homework item) => setState(() {
    if (view != _View.work) workParent = view;
    workId = item.id;
    view = _View.work;
  });

  void back() {
    if (bloc.state.busy && bloc.state.board != null) return;
    switch (view) {
      case _View.work:
        show(workParent);
      case _View.topics:
        show(_View.progress);
      default:
        show(_View.home);
    }
  }

  void listen(BuildContext context, LearningState state) {
    if (state.busy || !widget.active) return;
    if (state.failure == Failure.expired ||
        state.failure == Failure.forbidden) {
      session.accessLost(state.failure!);
      return;
    }
    if (view == _View.work &&
        state.board != null &&
        !state.board!.homework.any((h) => h.id == workId)) {
      show(_View.homework);
    }
  }

  String get title => switch (view) {
    _View.home => s.learnToday,
    _View.homework => widget.student ? s.learnMyWork : s.learnWorkStatus,
    _View.work => s.learnWorkDetail,
    _View.progress => widget.student ? s.learnProgress : s.learnGrowth,
    _View.topics => s.learnTopics,
    _View.plan => s.learnPlan,
    _View.children => s.learnChildren,
    _View.history => s.learnHistory,
    _View.week => s.learnWeek,
  };

  String message(Failure failure) => switch (failure) {
    Failure.notFound => s.learnUnlinked,
    Failure.conflict => s.classRefresh,
    _ => failureText(s, failure),
  };

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<LearningBloc, LearningState>(
    listener: listen,
    builder: (context, state) {
      final board = state.board;
      final failure = state.failure;
      return PopScope(
        canPop: view == _View.home,
        onPopInvokedWithResult: (didPop, _) {
          // The covering lesson screen handles its own back action.
          if (!didPop && widget.active) back();
        },
        child: AccountLayout(
          key: ValueKey((view, workId, board?.student.id)),
          title: title,
          caption:
              board?.student.fullName ??
              (widget.student ? s.student : s.guardian),
          onBack: view == _View.home ? null : back,
          busy: state.busy && board != null,
          bottom: MediaQuery.viewInsetsOf(context).bottom > 0
              ? null
              : navigation(),
          children: [
            if (state.busy) LinearProgressIndicator(semanticsLabel: s.waiting),
            if (failure != null) ...[
              Text(
                state.recheck ? s.classRecheck : message(failure),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => bloc.add(state.retry!),
                  child: Text(
                    state.retry is OpenLearner ? s.classReload : s.retry,
                  ),
                ),
              ),
            ],
            if (state.learners.length > 1 && view != _View.children)
              switcher(state),
            if (view == _View.children)
              ...children(state)
            else if (board != null)
              ...switch (view) {
                _View.home =>
                  widget.student ? studentHome(board) : guardianHome(board),
                _View.homework => homework(board),
                _View.work => work(state, board),
                _View.progress => progress(board),
                _View.topics => topics(board),
                _View.plan => [_PlanForm(board, widget.now()), ...plan(board)],
                _View.history => history(board),
                _View.week => weekly(board),
                _View.children => const [],
              },
            const SizedBox(height: 16),
          ],
        ),
      );
    },
  );

  Widget navigation() {
    final items = [
      (Icons.home_outlined, s.home, _View.home),
      if (widget.student)
        (Icons.calendar_today_outlined, s.learnMyLessons, null)
      else
        (Icons.calendar_today_outlined, s.learnHistory, _View.history),
      (Icons.assignment_outlined, s.learnWork, _View.homework),
      if (widget.student)
        (Icons.insights_outlined, s.learnProgress, _View.progress)
      else
        (Icons.insights_outlined, s.learnWeek, _View.week),
    ];
    final current = switch (view) {
      _View.work => _View.homework,
      _View.topics => _View.progress,
      _ => view,
    };
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: CapsuleNavigation([
            for (final item in items)
              (
                icon: item.$1,
                label: item.$2,
                open: () {
                  if (bloc.state.busy && bloc.state.board != null) return;
                  item.$3 == null ? session.calendar() : show(item.$3!);
                },
              ),
            (
              icon: Icons.person_outline,
              label: s.account,
              open: () => session.open(StepId.account),
            ),
          ], items.indexWhere((item) => item.$3 == current)),
        ),
      ),
    );
  }

  Widget switcher(LearningState state) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final item in state.learners)
          ChoiceChip(
            label: Text(
              // Records of the same pupil differ only by subject.
              widget.student
                  ? '${item.fullName} · ${item.subject}'
                  : item.fullName,
            ),
            selected: item.id == state.board?.student.id,
            onSelected: (_) => bloc.add(OpenLearner(item.id)),
          ),
      ],
    ),
  );

  List<Widget> children(LearningState state) => [
    Text(s.learnChildrenInfo, style: AppType.body(15, 22, c.muted)),
    const SizedBox(height: 14),
    for (final (index, item) in state.learners.indexed)
      AccountTile(
        item.fullName,
        item.subject,
        item.id == state.board?.student.id
            ? Icons.check_rounded
            : Icons.school_outlined,
        index.isEven ? c.mint : c.lavender,
        () {
          bloc.add(OpenLearner(item.id));
          show(_View.home);
        },
      ),
  ];

  Widget lessonBanner(LearnerBoard board) {
    final next = board.upcoming(widget.now()).firstOrNull;
    final banner = AccountBanner(
      next == null ? s.learnNext : workDate(next.start),
      next?.subject ?? s.learnNoNext,
      compact: true,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: next == null
          ? banner
          : Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => session.calendar(next.id),
                child: banner,
              ),
            ),
    );
  }

  List<Widget> studentHome(LearnerBoard board) {
    final today = DateUtils.dateOnly(widget.now());
    final plan = board.plan.where((p) => DateUtils.isSameDay(p.day, today));
    final open = board.openHomework;
    return [
      lessonBanner(board),
      for (final r in board.requests.where((r) => r.proposed))
        AccountTile(
          s.learnOffer,
          '${workDate(r.start)} · ${r.minutes} ${s.ddMin}',
          Icons.schedule,
          c.pink,
          () => session.calendar('requests'),
        ),
      AccountSection(s.learnMyWork),
      if (open.isEmpty) Text(s.learnNoOpenWork),
      for (final h in open.take(3)) workTile(h),
      if (open.length > 3)
        TextButton(
          onPressed: () => show(_View.homework),
          child: Text(s.learnOpenCount(open.length)),
        ),
      AccountSection(s.learnPlan),
      if (plan.isEmpty) Text(s.learnPlanEmpty),
      for (final item in plan) planRow(board, item),
      TextButton.icon(
        onPressed: () => show(_View.plan),
        icon: const Icon(Icons.edit_calendar_outlined),
        label: Text(s.learnPlan),
      ),
      const SizedBox(height: 8),
      AccountTile(
        s.learnMyLessons,
        s.learnUpcoming,
        Icons.calendar_today_outlined,
        c.lavender,
        session.calendar,
      ),
      AccountTile(
        s.ddRequest,
        s.learnSentInfo,
        Icons.add_rounded,
        c.mint,
        () => session.calendar('new'),
      ),
    ];
  }

  List<Widget> guardianHome(LearnerBoard board) {
    final report = LearnerReport.week(board, widget.now());
    return [
      Row(
        children: [
          StudentAvatar(board.student.fullName, c.mint),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${board.student.fullName} · ${board.student.subject}',
              style: AppType.body(16, 22, c.ink),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      lessonBanner(board),
      AccountSection(s.learnThisWeek),
      AccountTile(
        s.learnWeek,
        s.learnAttended(report.attended, report.missed),
        Icons.insights_outlined,
        c.lavender,
        () {
          week = LearnerReport.weekStart(widget.now());
          show(_View.week);
        },
      ),
      AccountTile(
        s.learnWorkStatus,
        board.openHomework.isEmpty
            ? s.learnNoOpenWork
            : s.learnOpenCount(board.openHomework.length),
        Icons.assignment_outlined,
        c.sun,
        () => show(_View.homework),
      ),
      AccountTile(
        s.learnHistory,
        s.learnAttendance,
        Icons.history,
        c.mint,
        () => show(_View.history),
      ),
      AccountTile(
        s.learnGrowth,
        s.ddTopics,
        Icons.trending_up_rounded,
        c.pink,
        () => show(_View.progress),
      ),
      AccountTile(
        s.learnChildren,
        s.learnChildrenInfo,
        Icons.people_outline_rounded,
        c.lavender,
        () => show(_View.children),
      ),
    ];
  }
}
