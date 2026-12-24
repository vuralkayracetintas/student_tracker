import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/period_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../design_system/trend_art.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../../classroom/presentation/work_types.dart';
import '../../finance/domain/finance.dart';
import '../../learning/domain/learning.dart';
import '../../learning/presentation/report_tiles.dart';
import '../domain/report.dart';
import 'export_panel.dart';
import 'ledger_sheet.dart';
import 'report_cubit.dart';
import 'report_pdf.dart';

enum _View { overview, lessons, work, guardian, files }

/// D70 and D78. The monthly report of one student, for the teacher.
class ReportPage extends StatefulWidget {
  const ReportPage({
    super.key,
    required this.files,
    required this.now,
    this.finance,
  });
  final FileSaver files;
  final DateTime Function() now;
  final FinanceRepository? finance;
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  _View view = _View.overview;
  late DateTime month = DateTime(widget.now().year, widget.now().month);
  AppLocalizations get s => AppLocalizations.of(context);
  AppColors get c => AppColors.of(context);
  SessionCubit get session => context.read<SessionCubit>();

  void show(_View next) => setState(() => view = next);
  void back() => view == _View.overview ? session.back() : show(_View.overview);

  String get title => switch (view) {
    _View.overview => s.learnGrowth,
    _View.lessons => s.repLessons,
    _View.work => s.learnWork,
    _View.guardian => s.repGuardian,
    _View.files => s.repReady,
  };

  @override
  Widget build(BuildContext context) => BlocConsumer<ReportCubit, ReportState>(
    listener: (context, state) {
      if (state.failure == Failure.expired ||
          state.failure == Failure.forbidden) {
        session.accessLost(state.failure!);
      }
    },
    builder: (context, state) {
      final failure = state.failure;
      final loaded = state.report;
      final report = loaded == null
          ? null
          : MonthReport(loaded, month, widget.now());
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) back();
        },
        child: AccountLayout(
          key: ValueKey(view),
          title: title,
          caption: loaded?.record.student.fullName ?? s.teacher,
          onBack: back,
          action: report == null
              ? null
              : switch (view) {
                  _View.overview || _View.guardian => AccountAction(
                    s.repPrepare,
                    () => show(_View.files),
                  ),
                  _ => AccountAction(s.repBack, back),
                },
          children: [
            if (failure != null) ...[
              Text(
                failure == Failure.notFound
                    ? s.studentMissing
                    : failureText(s, failure),
              ),
              TextButton(
                onPressed: context.read<ReportCubit>().load,
                child: Text(s.retry),
              ),
            ] else if (report == null)
              LinearProgressIndicator(semanticsLabel: s.waiting)
            else ...[
              if (view != _View.files) ...[
                PeriodBar(
                  monthText(month),
                  (by) => setState(
                    () => month = DateTime(month.year, month.month + by),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              ...switch (view) {
                _View.overview => overview(report),
                _View.lessons => lessons(report),
                _View.work => work(report),
                _View.guardian => [
                  Text(s.repGuardianInfo),
                  const SizedBox(height: 14),
                  ...periodReport(context, report.summary),
                ],
                _View.files => files(report),
              },
            ],
          ],
        ),
      );
    },
  );

  String duration(int seconds) {
    final minutes = seconds ~/ 60;
    if (minutes < 60) return s.repMinutes(minutes);
    return minutes % 60 == 0
        ? s.repHours(minutes ~/ 60)
        : '${s.repHours(minutes ~/ 60)} ${s.repMinutes(minutes % 60)}';
  }

  List<Widget> focus(MonthReport r) {
    final weeks = r.focusWeeks;
    if (weeks == null) return [Text(s.repNoAccount)];
    final now = widget.now();
    return [
      WeekCard(
        title: s.repFocus,
        total: duration(weeks.fold(0, (sum, v) => sum + v)),
        month: month,
        values: weeks,
        color: c.lavender,
        short: (v) => NumberFormat('0.#', 'tr').format(v / 3600),
        full: duration,
        highlight: month == DateTime(now.year, now.month)
            ? (now.day - 1) ~/ 7
            : null,
      ),
      const SizedBox(height: 8),
      Text(s.repFocusInfo, style: AppType.body(14, 19, c.muted, bold: false)),
    ];
  }

  String before(int? value) =>
      value == null ? s.repNoBefore : s.repBefore(value);
  int? correct(Score? v) => v == null ? null : percent(v.correct, answers(v));

  Widget score(String title, IconData icon, Score v, Score? old) => AccountTile(
    title,
    '${s.repAnswers(answers(v), correct(v) ?? 0)} · ${before(correct(old))}',
    icon,
    c.sun,
    null,
  );

  List<Widget> overview(MonthReport r) {
    final summary = r.summary, old = r.previous;
    final done = r.completion;
    final rate = percent(done.done, done.total);
    final goal = r.remarks.where((m) => m.goal.isNotEmpty).firstOrNull?.goal;
    return [
      ...focus(r),
      AccountSection(s.repAcademic),
      AccountTile(
        s.repLessonCount(summary.attended, summary.topics.length),
        goal == null
            ? s.learnAttended(summary.attended, summary.missed)
            : s.repGoal(goal),
        Icons.menu_book_outlined,
        c.lavender,
        () => show(_View.lessons),
      ),
      AccountTile(
        rate == null ? s.repNoWorkDue : s.repWorkRate(rate),
        rate == null
            ? s.learnWork
            : '${s.repWorkDone(done.done, done.total)} · '
                  '${before(percent(old.completion.done, old.completion.total))}',
        Icons.assignment_outlined,
        c.mint,
        () => show(_View.work),
      ),
      if (summary.exercises case final v?)
        score(
          s.learnExercises,
          Icons.bar_chart_rounded,
          v,
          old.summary.exercises,
        ),
      if (summary.exams case final v?)
        score(s.learnExams, Icons.fact_check_outlined, v, old.summary.exams),
      AccountTile(
        s.repGuardian,
        s.repGuardianCheck,
        Icons.edit_outlined,
        c.pink,
        () => show(_View.guardian),
      ),
    ];
  }

  List<Widget> lessons(MonthReport r) {
    final remarks = r.remarks;
    return [
      if (r.summary.topics.isEmpty) Text(s.learnNoTopics),
      ...topicTiles(context, r.summary),
      if (remarks.isNotEmpty) ...[
        AccountSection(s.repRemarks),
        Text(s.repRemarksInfo),
        const SizedBox(height: 14),
        for (final m in remarks)
          AccountTile(
            workDate(m.start),
            [
              if (m.evaluation.isNotEmpty) m.evaluation,
              if (m.goal.isNotEmpty) s.repGoal(m.goal),
            ].join('\n'),
            Icons.lock_outline_rounded,
            c.pink,
            null,
          ),
      ],
    ];
  }

  List<Widget> work(MonthReport r) => [
    if (r.homework.isEmpty) Text(s.learnNoRecords),
    for (final h in r.homework)
      AccountTile(
        h.title,
        '${workStatus(s, h.status)} · ${workDate(h.due)}',
        Icons.assignment_outlined,
        c.sun,
        null,
      ),
  ];

  List<Widget> files(MonthReport r) {
    final student = r.report.record.student;
    final stem = fileStem(student.fullName);
    return [
      AccountBanner(
        monthText(month),
        s.repLessonSummary,
        compact: true,
        trailing: const TrendArt(),
      ),
      AccountSection(s.repOptions),
      ExportPanel(
        files: widget.files,
        source: month,
        choices: [
          (
            title: s.repPdf,
            subtitle: s.repPdfInfo,
            icon: Icons.picture_as_pdf_outlined,
            build: () => reportPdf(
              s,
              student: student,
              report: r.summary,
              period: monthText(month),
              stem: '$stem-${DateFormat('yyyy-MM').format(month)}',
              created: widget.now(),
            ),
          ),
          if (widget.finance case final finance?)
            (
              title: s.repExcel,
              subtitle: s.repExcelInfo,
              icon: Icons.table_chart_outlined,
              build: () async =>
                  ledgerSheet(s, await finance.statement(student.id)),
            ),
        ],
        contents: widget.finance == null ? s.repContentsInfo : null,
      ),
    ];
  }
}
