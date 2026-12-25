import '../features/classroom/domain/classroom.dart';
import '../features/classroom/presentation/classroom_bloc.dart';
import '../features/classroom/presentation/classroom_page.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/theme.dart';
import '../features/account/domain/account.dart';
import '../l10n/app_localizations.dart';
import '../features/auth/domain/session_repository.dart';
import '../features/auth/presentation/auth_page.dart';
import '../features/account/presentation/account_page.dart';
import '../features/dashboard/domain/dashboard.dart';
import '../features/dashboard/presentation/dashboard_bloc.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/students/domain/student_repository.dart';
import '../features/students/presentation/students_page.dart';
import '../features/invitations/domain/invitation_repository.dart';
import '../features/invitations/presentation/join_page.dart';
import '../features/connections/domain/connections.dart';
import '../features/connections/presentation/connections_cubit.dart';
import '../features/connections/presentation/connections_page.dart';
import 'session_cubit.dart';
import 'theme_cubit.dart';
import '../features/finance/domain/finance.dart';
import '../features/finance/presentation/finance_bloc.dart';
import '../features/finance/presentation/finance_page.dart';
import '../features/finance/presentation/statement_view.dart';
import '../features/learning/domain/learning.dart';
import '../features/learning/presentation/learning_bloc.dart';
import '../features/learning/presentation/learning_page.dart';
import '../features/lessons/domain/lessons.dart';
import '../features/lessons/presentation/lesson_bloc.dart';
import '../features/lessons/presentation/lesson_page.dart';
import '../features/messages/domain/messages.dart';
import '../features/messages/presentation/messages_page.dart';
import '../features/notifications/domain/notifications.dart';
import '../features/notifications/presentation/notification_text.dart';
import '../features/notifications/presentation/notifications_cubit.dart';
import '../features/notifications/presentation/notifications_page.dart';
import '../features/reports/domain/report.dart';
import '../features/reports/presentation/report_cubit.dart';
import '../features/reports/presentation/report_page.dart';
import '../features/subscription/domain/subscription.dart';
import '../features/subscription/presentation/subscription_cubit.dart';
import '../features/subscription/presentation/subscription_page.dart';
import '../features/summaries/domain/summary.dart';
import '../features/summaries/presentation/summary_cubit.dart';
import '../features/summaries/presentation/summary_page.dart';

class DersDefteriApp extends StatelessWidget {
  const DersDefteriApp({
    super.key,
    required this.repository,
    required this.day,
    required this.sessions,
    required this.invitations,
    required this.students,
    this.lessons,
    this.classroom,
    this.learning,
    this.finance,
    this.expenses,
    this.notifications,
    this.reminders,
    this.reports,
    this.files,
    this.subscription,
    this.summaries,
    this.messages,
    this.connections,
    this.now = DateTime.now,
  });
  final DateTime Function() now;
  final DashboardRepository repository;
  final LessonRepository? lessons;
  final ClassroomRepository? classroom;
  final LearningRepository? learning;
  final FinanceRepository? finance;
  final ExpenseStore? expenses;
  final NotificationRepository? notifications;
  final ReminderDevice? reminders;
  final ReportRepository? reports;
  final FileSaver? files;
  final SubscriptionRepository? subscription;
  final SummaryRepository? summaries;
  final MessageRepository? messages;
  final Connections? connections;
  final SessionRepository sessions;
  final InvitationRepository invitations;
  final StudentRepository students;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<InvitationRepository>.value(
      value: invitations,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(
            create: (_) => SessionCubit(
              sessions,
              hasCalendar: lessons != null,
              hasClassroom: classroom != null,
              hasLearning: learning != null,
              hasFinance: finance != null && expenses != null,
              hasReports: reports != null && files != null,
              hasNotifications: notifications != null && reminders != null,
              hasConnections: connections != null,
              hasSubscription: subscription != null,
              hasSummaries: summaries != null,
              hasMessages: messages != null,
            )..start(),
          ),
          if ((notifications, reminders) case (final repo?, final device?))
            BlocProvider(
              // Reminders are kept in step from the first screen on.
              lazy: false,
              create: (context) => NotificationsCubit(
                repo,
                device,
                context.read<SessionCubit>(),
                now: now,
                describe: (item) => deviceNote(
                  lookupAppLocalizations(const Locale('tr')),
                  item,
                ),
              ),
            ),
          if (connections case final parts?)
            BlocProvider(
              // The calendar and the widget are kept in step like reminders.
              lazy: false,
              create: (context) => ConnectionsCubit(
                parts.agenda,
                parts.store,
                parts.calendar,
                parts.home,
                context.read<SessionCubit>(),
                now: now,
              ),
            ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, mode) => MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            locale: const Locale('tr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            debugShowCheckedModeBanner: false,
            theme: AppColors.light.theme,
            darkTheme: AppColors.dark.theme,
            themeMode: mode,
            themeAnimationDuration: Duration.zero,
            home: _SessionRoot(
              repository,
              day,
              students,
              lessons,
              now,
              classroom,
              learning,
              finance,
              expenses,
              reports,
              files,
              subscription,
              summaries,
              messages,
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionRoot extends StatefulWidget {
  const _SessionRoot(
    this.repository,
    this.day,
    this.students,
    this.lessons,
    this.now,
    this.classroom,
    this.learning,
    this.finance,
    this.expenses,
    this.reports,
    this.files,
    this.subscription,
    this.summaries,
    this.messages,
  );
  final MessageRepository? messages;
  final SummaryRepository? summaries;
  final SubscriptionRepository? subscription;
  final ReportRepository? reports;
  final FileSaver? files;
  final DateTime Function() now;
  final LessonRepository? lessons;
  final ClassroomRepository? classroom;
  final LearningRepository? learning;
  final FinanceRepository? finance;
  final ExpenseStore? expenses;
  final StudentRepository students;
  final DashboardRepository repository;
  final DateTime day;
  @override
  State<_SessionRoot> createState() => _SessionRootState();
}

class _SessionRootState extends State<_SessionRoot> {
  late final AppLifecycleListener listener;
  @override
  void initState() {
    super.initState();
    listener = AppLifecycleListener(
      onRestart: () => context.read<SessionCubit>().resume(),
    );
  }

  @override
  void dispose() {
    listener.dispose();
    super.dispose();
  }

  Widget _lessonPage(SessionState state, SessionCubit session) {
    final current = state.account!.current!;
    final id = session.initialLesson;
    final direct = id != null && id != 'new' && id != 'requests';
    return BlocProvider(
      key: ValueKey((state.account!.email, current, id)),
      create: (_) => LessonBloc(
        widget.lessons!,
        current.role,
        widget.now(),
        initialId: direct ? id : null,
      ),
      child: LessonPage(
        widget.students,
        create: id == 'new',
        offers: id == 'requests',
        direct: direct && session.hasLearning && current.role != Role.teacher,
        resumeRevision: session.resumeRevision,
        today: widget.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>();
    final state = session.state;
    final root = switch (state.step) {
      StepId.dashboard || StepId.welcome || StepId.checking => true,
      StepId.choose => state.account?.current == null,
      StepId.account => !session.hasHome,
      _ => false,
    };
    final onLessons = state.step == StepId.lessons && widget.lessons != null;
    final learner =
        widget.learning != null &&
        state.account?.current != null &&
        state.account!.current!.role != Role.teacher;
    if (onLessons || state.step == StepId.learning && learner) {
      final checking = state.busy || state.error != null;
      return Stack(
        fit: StackFit.expand,
        children: [
          // Kept underneath a lesson, so going back returns to the same place.
          if (learner)
            Visibility(
              key: const ValueKey('learning'),
              visible: !checking && !onLessons,
              maintainState: true,
              child: BlocProvider(
                key: ValueKey((state.account!.email, state.account!.current)),
                create: (_) => LearningBloc(widget.learning!),
                child: LearningPage(
                  student: state.account!.current!.role == Role.student,
                  active: !onLessons,
                  resumeRevision: session.resumeRevision,
                  now: widget.now,
                  files: widget.files,
                  payments: switch (widget.finance) {
                    final repository? => (id) => ChildPayments(
                      repository,
                      id,
                      key: ValueKey((id, session.resumeRevision)),
                    ),
                    null => null,
                  },
                ),
              ),
            ),
          if (onLessons)
            Visibility(
              key: const ValueKey('lessons'),
              visible: !checking,
              maintainState: true,
              child: _lessonPage(state, session),
            ),
          if (checking) const _SessionRetry(),
        ],
      );
    }
    if (state.step == StepId.classroom && widget.classroom != null) {
      final checking = state.busy || state.error != null;
      return Stack(
        fit: StackFit.expand,
        children: [
          Visibility(
            visible: !checking,
            maintainState: true,
            child: BlocProvider(
              key: ValueKey((
                state.account!.email,
                state.account!.current,
                session.fileStudent,
              )),
              create: (_) => ClassroomBloc(widget.classroom!),
              child: ClassroomPage(studentId: session.fileStudent),
            ),
          ),
          if (checking) const _SessionRetry(),
        ],
      );
    }
    if (state.step == StepId.finance && session.hasFinance) {
      final checking = state.busy || state.error != null;
      final current = state.account!.current!;
      return Stack(
        fit: StackFit.expand,
        children: [
          Visibility(
            visible: !checking,
            maintainState: true,
            child: BlocProvider(
              key: ValueKey((
                state.account!.email,
                current,
                session.financeStudent,
              )),
              create: (_) => FinanceBloc(
                widget.finance!,
                widget.expenses!,
                current.membershipId,
                studentId: session.financeStudent,
              ),
              child: FinancePage(studentId: session.financeStudent),
            ),
          ),
          if (checking) const _SessionRetry(),
        ],
      );
    }
    if (state.step == StepId.reports && session.hasReports) {
      final checking = state.busy || state.error != null;
      return Stack(
        fit: StackFit.expand,
        children: [
          // Kept while the save dialog of the device covers the app.
          Visibility(
            visible: !checking,
            maintainState: true,
            child: BlocProvider(
              key: ValueKey((
                state.account!.email,
                state.account!.current,
                session.reportStudent,
              )),
              create: (_) =>
                  ReportCubit(widget.reports!, session.reportStudent!),
              child: ReportPage(
                files: widget.files!,
                finance: widget.finance,
                now: widget.now,
              ),
            ),
          ),
          if (checking) const _SessionRetry(),
        ],
      );
    }
    if (state.step == StepId.summary && session.hasSummaries) {
      final checking = state.busy || state.error != null;
      return Stack(
        fit: StackFit.expand,
        children: [
          // Kept, so an unsent text survives a visit to another app.
          Visibility(
            visible: !checking,
            maintainState: true,
            child: BlocProvider(
              key: ValueKey((
                state.account!.email,
                state.account!.current,
                session.summaryLesson,
              )),
              create: (_) =>
                  SummaryCubit(widget.summaries!, session.summaryLesson!),
              child: const SummaryPage(),
            ),
          ),
          if (checking) const _SessionRetry(),
        ],
      );
    }
    if (state.step == StepId.messages && session.hasMessages) {
      final checking = state.busy || state.error != null;
      return Stack(
        fit: StackFit.expand,
        children: [
          // Kept, so an unsent message survives a visit to another app.
          Visibility(
            visible: !checking,
            maintainState: true,
            child: MessagesPage(
              widget.messages!,
              key: ValueKey((
                state.account!.email,
                state.account!.current,
                session.openThread,
              )),
              thread: session.openThread,
              teacher: state.account!.current!.role == Role.teacher,
              now: widget.now,
            ),
          ),
          if (checking) const _SessionRetry(),
        ],
      );
    }
    if (state.step == StepId.notifications && session.hasNotifications) {
      final checking = state.busy || state.error != null;
      return Stack(
        fit: StackFit.expand,
        children: [
          Visibility(
            visible: !checking,
            maintainState: true,
            child: NotificationsPage(
              key: ValueKey((state.account!.email, state.account!.current)),
              now: widget.now,
            ),
          ),
          if (checking) const _SessionRetry(),
        ],
      );
    }
    if (state.step == StepId.connections && session.hasConnections) {
      final checking = state.busy || state.error != null;
      return Stack(
        fit: StackFit.expand,
        children: [
          // Kept, as the system settings and permissions cover the app.
          Visibility(
            visible: !checking,
            maintainState: true,
            child: ConnectionsPage(
              key: ValueKey((state.account!.email, state.account!.current)),
              now: widget.now,
            ),
          ),
          if (checking) const _SessionRetry(),
        ],
      );
    }
    if (state.step == StepId.students) {
      return StudentsPage(
        key: ValueKey(state.account!.current),
        repository: widget.students,
      );
    }
    if (state.step == StepId.invite && state.account != null) {
      // Signed-in D08 handles back according to the acceptance outcome.
      return const JoinPage();
    }
    return PopScope(
      canPop: root && !state.busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !root) session.back();
      },
      child: switch (state.step) {
        StepId.dashboard when state.error != null || state.busy =>
          const _SessionRetry(),
        StepId.dashboard => BlocProvider(
          key: ValueKey((state.account!.current, session.resumeRevision)),
          create: (_) => DashboardBloc(
            widget.repository,
            widget.lessons == null ? widget.day : widget.now(),
          ),
          child: BlocListener<DashboardBloc, DashboardState>(
            listener: (context, result) {
              if (result case DashboardFailure(:final reason?)) {
                if (reason == Failure.expired || reason == Failure.forbidden) {
                  session.accessLost(reason);
                }
              }
            },
            child: const DashboardPage(),
          ),
        ),
        StepId.subscription when state.error != null || state.busy =>
          const _SessionRetry(),
        // Read again after returning to the app.
        StepId.subscription => BlocProvider(
          key: ValueKey((state.account!.current, session.resumeRevision)),
          create: (_) => SubscriptionCubit(widget.subscription!),
          child: const SubscriptionPage(),
        ),
        StepId.account || StepId.choose => const AccountPage(),
        _ => AuthPage(key: ValueKey(state.step)),
      },
    );
  }
}

class _SessionRetry extends StatelessWidget {
  const _SessionRetry();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>();
    final error = session.state.error;
    final strings = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: error == null
              ? const CircularProgressIndicator()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        failureText(strings, error),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: session.resume,
                        child: Text(strings.retry),
                      ),
                      TextButton(
                        onPressed: session.logout,
                        child: Text(strings.signOut),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
