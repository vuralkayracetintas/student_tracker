import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/teacher_navigation.dart';
import '../../../design_system/theme.dart';
import '../../../design_system/student_avatar.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../../dashboard/presentation/dashboard_art.dart';
import '../domain/student_repository.dart';
import '../../invitations/presentation/invitations_page.dart';
import 'students_cubit.dart';
import 'student_form.dart';

class StudentsPage extends StatelessWidget {
  const StudentsPage({super.key, required this.repository});
  final StudentRepository repository;

  void _accessLost(BuildContext context, Failure? error) {
    if (error != Failure.expired && error != Failure.forbidden) return;
    final session = context.read<SessionCubit>();
    // During resume the checking screen already shows the access warning.
    if (error == Failure.forbidden && !session.state.busy) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).denied)),
      );
    }
    session.accessLost(error!);
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => StudentsCubit(repository)..load(),
    child: BlocConsumer<StudentsCubit, StudentsState>(
      listener: (context, state) {
        _accessLost(context, state.error);
      },
      builder: (context, state) {
        final flow = context.read<StudentsCubit>();
        final session = context.read<SessionCubit>();
        void back() {
          if (state.view == StudentView.list) {
            session.back();
          } else if (state.view == StudentView.invitations) {
            flow.show(state.student!.id);
          } else {
            flow.backToList();
          }
        }

        final page = switch (state.view) {
          StudentView.list => _Directory(state, back),
          StudentView.form => StudentForm(state, back),
          StudentView.invitations => InvitationsPage(
            state.student!,
            back,
            (error) => _accessLost(context, error),
          ),
          StudentView.profile => _Profile(state, back),
        };
        // D13 handles its own form and confirmation steps.
        if (state.view == StudentView.invitations) return page;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) back();
          },
          child: page,
        );
      },
    ),
  );
}

class _Directory extends StatefulWidget {
  const _Directory(this.state, this.back);
  final StudentsState state;
  final VoidCallback back;
  @override
  State<_Directory> createState() => _DirectoryState();
}

class _DirectoryState extends State<_Directory> {
  late final _query = TextEditingController(
    text: context.read<StudentsCubit>().query,
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final flow = context.read<StudentsCubit>();
    final page = widget.state.page;
    void changePage(int page) {
      FocusManager.instance.primaryFocus?.unfocus();
      flow.load(page: page);
    }

    return AccountLayout(
      caption: s.teacher,
      title: s.myStudents,
      onBack: widget.back,
      bottom: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: const TeacherNavigation(students: true),
                ),
              ),
            ),
      children: [
        Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (page != null) _Tag(s.studentCount(page.total), c.lavender),
            TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: c.mint,
                foregroundColor: c.cardInk,
              ),
              onPressed: flow.add,
              icon: const Icon(Icons.add_rounded),
              label: Text(s.newStudent, style: AppType.body(14, 19, c.cardInk)),
            ),
          ],
        ),
        if (context.read<SessionCubit>().hasClassroom)
          AccountTile(
            s.classOpen,
            s.classLibrary,
            Icons.groups_outlined,
            c.lavender,
            () => context.read<SessionCubit>().classroom(),
            compact: true,
          ),
        AccountSection(s.findStudent),
        TextField(
          controller: _query,
          onChanged: flow.search,
          textInputAction: TextInputAction.search,
          maxLength: 120,
          onSubmitted: (_) => flow.load(page: 1),
          decoration: InputDecoration(
            counterText: '',
            hintText: s.fullName,
            filled: true,
            fillColor: c.surface,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: s.clearSearch,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _query.clear();
                      flow.search('');
                    },
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: c.edge),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
        const SizedBox(height: 14),
        if (page == null)
          _Feedback(widget.state)
        else ...[
          if (page.items.isEmpty)
            Semantics(
              liveRegion: true,
              child: Text(
                flow.query.trim().isEmpty ? s.noStudents : s.noMatches,
                style: AppType.body(17, 24, c.muted, bold: false),
              ),
            ),
          for (final (index, student) in page.items.indexed)
            _StudentTile(
              student,
              [c.lavender, c.mint, c.sun, c.pink][index % 4],
            ),
          if (page.page > 1 || page.hasNext)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                if (page.page > 1)
                  TextButton(
                    onPressed: () => changePage(page.page - 1),
                    child: Text(s.previousPage),
                  ),
                if (page.hasNext)
                  TextButton(
                    onPressed: () => changePage(page.page + 1),
                    child: Text(s.nextPage),
                  ),
              ],
            ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile(this.student, this.color);
  final Student student;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final details = [student.subject, ?student.grade].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.edge),
        ),
        child: InkWell(
          onTap: () => context.read<StudentsCubit>().show(student.id),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                StudentAvatar(student.fullName, color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.fullName,
                        style: AppType.body(16, 21, c.ink),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        details,
                        style: AppType.body(14, 19, c.muted, bold: false),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.muted, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Text(
      label,
      style: AppType.body(14, 19, AppColors.of(context).cardInk),
    ),
  );
}

class _Profile extends StatelessWidget {
  const _Profile(this.state, this.back);
  final StudentsState state;
  final VoidCallback back;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final student = state.student;
    return AccountLayout(
      caption: s.teacher,
      title: s.studentProfile,
      onBack: back,
      action: AccountAction(s.backToStudents, back),
      children: [
        if (student == null)
          _Feedback(state)
        else ...[
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StudentAvatar(student.fullName, c.lavender, large: true),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.fullName, style: AppType.display(34, 39, c.ink)),
                  InkMark(Mark.underline, c.accent, 100, 12),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(student.subject, c.lavender),
              if (student.grade case final grade?)
                _Tag('${s.grade} · $grade', c.sun),
            ],
          ),
          const SizedBox(height: 18),
          AccountTile(
            s.invitations,
            s.links,
            Icons.link,
            c.mint,
            context.read<StudentsCubit>().invitations,
          ),
          if (context.read<SessionCubit>().hasMessages)
            AccountTile(
              s.msgTitle,
              s.msgTeacherInfo,
              Icons.chat_outlined,
              c.lavender,
              context.read<SessionCubit>().messages,
            ),
          if (context.read<SessionCubit>().hasClassroom)
            AccountTile(
              s.classFile,
              s.classWork,
              Icons.folder_outlined,
              c.sun,
              () => context.read<SessionCubit>().classroom(student.id),
            ),
          if (context.read<SessionCubit>().hasReports)
            AccountTile(
              s.learnGrowth,
              s.repProfileInfo,
              Icons.insights_outlined,
              c.pink,
              () => context.read<SessionCubit>().report(student.id),
            ),
          if (context.read<SessionCubit>().hasFinance)
            AccountTile(
              s.finStudent,
              s.finStudentInfo,
              Icons.account_balance_wallet_outlined,
              c.lavender,
              () => context.read<SessionCubit>().finance(student.id),
            ),
          if (student.goal case final goal?) ...[
            AccountSection(s.goal),
            CustomPaint(
              painter: ProgramBackground(c.mint),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Text(goal, style: AppType.body(17, 24, c.cardInk)),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback(this.state);
  final StudentsState state;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final error = state.error;
    return Semantics(
      liveRegion: true,
      child: error == null
          ? LinearProgressIndicator(semanticsLabel: s.waiting)
          : Column(
              children: [
                Text(
                  error == Failure.notFound
                      ? s.studentMissing
                      : failureText(s, error),
                ),
                TextButton(
                  onPressed: context.read<StudentsCubit>().retry,
                  child: Text(s.retry),
                ),
              ],
            ),
    );
  }
}
