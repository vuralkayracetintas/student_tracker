import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/student_avatar.dart';
import '../../../design_system/teacher_navigation.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../../dashboard/presentation/dashboard_art.dart';
import '../../classroom/domain/classroom.dart';
import '../../classroom/presentation/work_types.dart';
import '../../finance/domain/finance.dart';
import '../../finance/presentation/statement_view.dart' show money;
import '../../students/domain/student_repository.dart';
import '../../students/presentation/students_cubit.dart';
import '../domain/lessons.dart';
import 'lesson_bloc.dart';

part 'schedule.dart';
part 'record.dart';

enum _View {
  calendar,
  plan,
  hours,
  requests,
  detail,
  note,
  finish,
  proposal,
  sent,
  makeup,
  reschedule,
}

class LessonPage extends StatefulWidget {
  const LessonPage(
    this.students, {
    super.key,
    this.create = false,
    this.offers = false,
    this.direct = false,
    required this.resumeRevision,
    required this.today,
  });
  final int resumeRevision;
  final DateTime today;
  final StudentRepository students;
  // offers opens the requests. direct returns to the screen that opened a lesson.
  final bool create, offers, direct;
  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  late _View view = widget.create
      ? _View.plan
      : widget.offers
      ? _View.requests
      : _View.calendar;
  late final bloc = context.read<LessonBloc>();
  AppLocalizations get s => AppLocalizations.of(context);
  AppColors get c => AppColors.of(context);
  LessonState get state => bloc.state;
  LessonRequest? proposal;
  bool first = true;
  final scroll = ScrollController();
  late DateTime lastToday;
  DateTime? deferredDay;
  DateTime get calendarDay => deferredDay ?? state.day;

  @override
  void initState() {
    super.initState();
    lastToday = widget.today;
  }

  @override
  void didUpdateWidget(LessonPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resumeRevision == oldWidget.resumeRevision) return;
    // Do not change a date the user picked, or rewrite an open form's draft.
    if (DateUtils.isSameDay(calendarDay, lastToday) &&
        !DateUtils.isSameDay(lastToday, widget.today)) {
      deferredDay = widget.today;
    }
    lastToday = widget.today;
    if (state.retry is Submit) return;
    if (view == _View.calendar ||
        view == _View.detail ||
        view == _View.requests ||
        state.detail?.status == LessonStatus.active) {
      bloc.add(Refresh.onReturn(calendarDay, state.detail?.id));
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void show(_View target) => setState(() => view = target);
  void back() {
    if (state.busy) return;
    if (state.week == null) {
      context.read<SessionCubit>().back();
      return;
    }
    switch (view) {
      case _View.calendar:
        context.read<SessionCubit>().back();
      case _View.detail when widget.direct:
        context.read<SessionCubit>().back();
      case _View.note || _View.finish || _View.reschedule || _View.makeup:
        show(_View.detail);
      case _View.proposal:
        show(_View.requests);
      default:
        bloc.add(Refresh(calendarDay));
    }
  }

  // Survives a visit to the lesson detail, such as changing a student's price.
  ({(String, LessonStatus) key, _RecordDraft draft})? _recordDraft;
  _RecordDraft? recordDraft(Lesson lesson) {
    if (lesson.status == LessonStatus.completed) return null;
    final id = lesson.participants.firstOrNull?.id ?? lesson.id;
    final key = (id, lesson.status);
    if (_recordDraft?.key != key) {
      _recordDraft = (key: key, draft: _RecordDraft(lesson));
    }
    return _recordDraft!.draft;
  }

  void listen(BuildContext context, LessonState next) {
    if (next.busy) return;
    if (next.week != null && next.detail?.status != _recordDraft?.key.$2) {
      _recordDraft = null;
    }
    if (next.keepForm) {
      final closed =
          view == _View.finish &&
          next.detail?.status != LessonStatus.planned &&
          next.detail?.status != LessonStatus.active;
      if (closed) {
        show(_View.detail);
      } else if (next.failure == null) {
        return;
      }
    }
    if (next.failure case final error?) {
      if (scroll.hasClients) scroll.jumpTo(0);
      if (error == Failure.expired || error == Failure.forbidden) {
        context.read<SessionCubit>().accessLost(error);
      }
      return;
    }
    if (next.image != null) return;
    if (next.returned &&
        (view == _View.note ||
            (view == _View.finish &&
                next.detail?.status == LessonStatus.active))) {
      return;
    }
    if (next.returned && view == _View.requests) return;
    if (first && (widget.create || widget.offers) && next.detail == null) {
      first = false;
      return;
    }
    first = false;
    if (next.requested) {
      show(_View.sent);
      return;
    }
    if (next.detail == null && deferredDay != null) {
      final day = deferredDay!;
      deferredDay = null;
      if (!DateUtils.isSameDay(next.day, day)) {
        bloc.add(Refresh(day));
        return;
      }
    }
    show(next.detail == null ? _View.calendar : _View.detail);
  }

  String get title => switch (view) {
    _View.calendar => s.dayLabel(state.day),
    _View.plan => bloc.teaching ? s.ddPlan : s.ddRequest,
    _View.hours => s.ddHours,
    _View.requests => s.ddRequests,
    _View.proposal => s.ddPropose,
    _View.sent => s.learnSent,
    _View.detail => switch (state.detail?.status) {
      LessonStatus.active => s.ddActive,
      LessonStatus.completed => s.ddSummary,
      _ => s.ddDetail,
    },
    _View.note => s.ddNote,
    _View.finish =>
      state.detail?.status == LessonStatus.completed
          ? s.ddCorrect
          : state.detail?.groupName != null
          ? s.classAttendance
          : s.ddFinish,
    _View.makeup => s.ddMakeup,
    _View.reschedule => s.ddMove,
  };
  String date(DateTime t) => DateFormat('d MMMM · HH:mm', 'tr').format(t);
  Widget heading(String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Flexible(child: Text(label, style: AppType.display(23, 28, c.ink))),
        const SizedBox(width: 10),
        InkMark(Mark.arrow, c.accent, 32, 20),
      ],
    ),
  );
  Widget tile(
    String label,
    String subtitle,
    VoidCallback tap, {
    String? name,
    IconData? icon,
    Color? color,
  }) {
    final accent = color ?? c.lavender;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        clipBehavior: Clip.antiAlias,
        color: c.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: c.edge),
          borderRadius: BorderRadius.circular(21),
        ),
        child: InkWell(
          onTap: tap,
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                if (name != null)
                  StudentAvatar(name, accent)
                else
                  CircleAvatar(
                    backgroundColor: accent,
                    radius: 20,
                    child: Icon(
                      icon ?? Icons.schedule,
                      color: c.cardInk,
                      size: 22,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppType.body(16, 21, c.ink)),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          style: AppType.body(14, 20, c.muted, bold: false),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LessonBloc, LessonState>(
    listener: listen,
    builder: (context, current) {
      final week = current.week;
      final failure = current.failure;
      final inCalendar = view == _View.calendar;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) back();
        },
        child: FilledButtonTheme(
          data: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: c.nav,
              foregroundColor: c.navInk,
              minimumSize: const Size(48, 56),
              textStyle: AppType.body(16, 22, c.navInk),
            ),
          ),
          child: Scaffold(
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                        child: Row(
                          children: [
                            IconButton.filledTonal(
                              onPressed: current.busy ? null : back,
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              icon: const Icon(
                                Icons.arrow_back_ios_new,
                                size: 18,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                bloc.teaching ? s.teacher : s.calendar,
                                textAlign: TextAlign.center,
                                style: AppType.body(15, 22, c.ink),
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: current.busy
                                  ? null
                                  : () => bloc.add(
                                      Refresh(current.day, current.detail?.id),
                                    ),
                              tooltip: s.retry,
                              icon: const Icon(Icons.refresh),
                            ),
                          ],
                        ),
                      ),
                      if (current.busy) const LinearProgressIndicator(),
                      Expanded(
                        child: AbsorbPointer(
                          absorbing: current.busy,
                          child: SingleChildScrollView(
                            controller: scroll,
                            key: ValueKey((view, current.detail?.id)),
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (failure != null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          switch (failure) {
                                            Failure.conflict
                                                when current.keepForm =>
                                              s.ddRefreshed,
                                            Failure.conflict => s.ddConflict,
                                            Failure.packageEmpty
                                                when current.detail?.status ==
                                                    LessonStatus.completed =>
                                              s.ddCorrectionPackageEmpty,
                                            Failure.packageEmpty
                                                when current
                                                    .failedLessonIds
                                                    .isNotEmpty =>
                                              () {
                                                final names = [
                                                  for (final p
                                                      in current
                                                              .detail
                                                              ?.participants ??
                                                          const <Participant>[])
                                                    if (current.failedLessonIds
                                                        .contains(p.id))
                                                      p.name,
                                                ];
                                                final base = failureText(
                                                  s,
                                                  failure,
                                                );
                                                return names.isEmpty
                                                    ? base
                                                    : '$base (${names.join(', ')})';
                                              }(),
                                            _ => failureText(s, failure),
                                          },
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              bloc.add(current.retry!),
                                          child: Text(
                                            current.retry is Refresh &&
                                                    failure == Failure.conflict
                                                ? s.classReload
                                                : s.retry,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        title,
                                        style: AppType.display(38, 43, c.ink),
                                      ),
                                    ),
                                    InkMark(Mark.rays, c.accent, 30, 26),
                                  ],
                                ),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: InkMark(
                                    Mark.underline,
                                    c.accent,
                                    112,
                                    12,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                if (week != null)
                                  ...switch (view) {
                                    _View.calendar => calendar(week),
                                    _View.requests => requests(week),
                                    _View.sent => sent(week),
                                    _View.detail => record(current.detail!),
                                    _View.hours => [_Hours(week.hours)],
                                    _View.finish || _View.note => [
                                      _RecordForm(
                                        current.detail!,
                                        note: view == _View.note,
                                        draft: view == _View.finish
                                            ? recordDraft(current.detail!)
                                            : null,
                                      ),
                                    ],
                                    _ => [
                                      BlocProvider(
                                        create: (_) =>
                                            StudentsCubit(widget.students),
                                        child:
                                            BlocListener<
                                              StudentsCubit,
                                              StudentsState
                                            >(
                                              listenWhen: (_, next) =>
                                                  next.error ==
                                                      Failure.expired ||
                                                  next.error ==
                                                      Failure.forbidden,
                                              listener: (context, next) =>
                                                  context
                                                      .read<SessionCubit>()
                                                      .accessLost(next.error!),
                                              child: _PlanForm(view, proposal),
                                            ),
                                      ),
                                    ],
                                  },
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (inCalendar && bloc.teaching)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                          child: TeacherNavigation(
                            calendar: true,
                            onAdd: () {
                              if (!state.busy && current.week != null) {
                                show(_View.plan);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _FormColumn extends StatelessWidget {
  const _FormColumn(this.items);
  final List<Widget> items;
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.of(context).surface,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: AppColors.of(context).edge),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items)
            Padding(padding: const EdgeInsets.only(bottom: 14), child: item),
        ],
      ),
    ),
  );
}

Widget _field(
  String label,
  String value,
  ValueChanged<String> change, {
  bool number = false,
  int lines = 1,
  int? limit,
}) => TextFormField(
  key: ValueKey(label),
  initialValue: value,
  onChanged: change,
  maxLines: lines,
  maxLength: limit,
  keyboardType: number ? TextInputType.number : TextInputType.text,
  decoration: InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
  ),
);
Widget _choices(
  Map<String, String> values,
  String current,
  ValueChanged<String> select,
) => Wrap(
  spacing: 8,
  runSpacing: 4,
  children: [
    for (final e in values.entries)
      ChoiceChip(
        label: Text(e.value),
        selected: e.key == current,
        onSelected: (_) => select(e.key),
      ),
  ],
);
Map<String, String> _scope(AppLocalizations s) => {
  'one': s.ddOne,
  'following': s.ddFollowing,
  'series': s.ddSeries,
};
