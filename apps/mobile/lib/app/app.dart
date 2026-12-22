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
import 'session_cubit.dart';
import 'theme_cubit.dart';

class DersDefteriApp extends StatelessWidget {
  const DersDefteriApp({
    super.key,
    required this.repository,
    required this.day,
    required this.sessions,
    required this.invitations,
    required this.students,
  });
  final DashboardRepository repository;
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
          BlocProvider(create: (_) => SessionCubit(sessions)..start()),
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
            home: _SessionRoot(repository, day, students),
          ),
        ),
      ),
    );
  }
}

class _SessionRoot extends StatefulWidget {
  const _SessionRoot(this.repository, this.day, this.students);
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

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>();
    final state = session.state;
    final root = switch (state.step) {
      StepId.dashboard || StepId.welcome || StepId.checking => true,
      StepId.choose => state.account?.current == null,
      StepId.account => state.account?.current?.role != Role.teacher,
      _ => false,
    };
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
        StepId.dashboard => BlocProvider(
          key: ValueKey(state.account!.current),
          create: (_) => DashboardBloc(widget.repository, widget.day),
          child: const DashboardPage(),
        ),
        StepId.account || StepId.choose => const AccountPage(),
        _ => AuthPage(key: ValueKey(state.step)),
      },
    );
  }
}
