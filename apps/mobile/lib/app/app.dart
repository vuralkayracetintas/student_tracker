import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/theme.dart';
import '../l10n/app_localizations.dart';
import '../features/dashboard/domain/dashboard.dart';
import '../features/dashboard/presentation/dashboard_bloc.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import 'theme_cubit.dart';

class DersDefteriApp extends StatelessWidget {
  const DersDefteriApp({
    super.key,
    required this.repository,
    required this.day,
  });

  final DashboardRepository repository;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => DashboardBloc(repository, day)),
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
          home: const DashboardPage(),
        ),
      ),
    );
  }
}
