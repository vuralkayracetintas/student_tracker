import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/dashboard.dart';
import 'dashboard_art.dart';
import 'dashboard_bloc.dart';
import 'dashboard_cards.dart';
import 'dashboard_header.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.only(top: 44, bottom: 30),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: const Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16, 20, 16, 20),
                    child: _DashboardContent(),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: _Navigation(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final state = context.watch<DashboardBloc>().state;
    final summary = switch (state) {
      DashboardLoaded(:final summary) ||
      DashboardEmpty(:final summary) => summary,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardHeader(
          day: context.read<DashboardBloc>().day,
          teacher: summary?.teacher,
        ),
        switch (state) {
          DashboardLoading() => _StatusCard(
            message: strings.loading,
            icon: Icons.schedule_rounded,
          ),
          DashboardFailure() => _StatusCard(
            message: strings.loadFailed,
            icon: Icons.cloud_off_rounded,
            action: FilledButton(
              onPressed: () =>
                  context.read<DashboardBloc>().add(const DashboardRequested()),
              child: Text(strings.retry, textAlign: TextAlign.center),
            ),
          ),
          DashboardLoaded(:final summary) => TodaySummaryCard(
            summary.todayCount,
          ),
          DashboardEmpty() => _StatusCard(
            message: strings.noLessons,
            icon: Icons.event_available_rounded,
          ),
        },
        if (summary != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SummaryCards(summary),
                if (state is DashboardLoaded) ...[
                  const SizedBox(height: 25),
                  _NextLesson(summary.nextLesson),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _NextLesson extends StatelessWidget {
  const _NextLesson(this.lesson);
  final NextLesson? lesson;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 3),
          child: Row(
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.nextLesson,
                      style: AppType.display(26, 27, colors.ink),
                    ),
                    InkMark(Mark.underline, colors.accent, 101, 10),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              InkMark(Mark.arrow, colors.ink, 38, 28),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (lesson case final next?)
          NextLessonCard(next)
        else
          Text(
            strings.noMoreLessons,
            style: AppType.body(17, 23, colors.muted),
          ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.message, required this.icon, this.action});
  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      liveRegion: true,
      child: CustomPaint(
        painter: ProgramBackground(colors.lavender),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 38, color: colors.cardInk),
              const SizedBox(height: 12),
              Text(
                message,
                style: AppType.display(25, 30, colors.cardInk),
                textAlign: TextAlign.center,
              ),
              if (action case final button?) ...[
                const SizedBox(height: 16),
                button,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Navigation extends StatelessWidget {
  const _Navigation();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final items = [
      (Icons.home_outlined, strings.home),
      (Icons.people_outline_rounded, strings.students),
      (Icons.add_rounded, strings.add),
      (Icons.calendar_today_outlined, strings.calendar),
      (Icons.account_balance_wallet_outlined, strings.wallet),
    ];

    final colors = AppColors.of(context);
    return Container(
      height: 62,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.nav,
        borderRadius: BorderRadius.circular(31),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (index, item) in items.indexed)
            Flexible(
              child: Semantics(
                container: true,
                label: item.$2,
                button: true,
                enabled: false,
                selected: index == 0,
                child: Container(
                  width: 60,
                  height: 46,
                  decoration: index == 0
                      ? BoxDecoration(
                          color: colors.navInk,
                          borderRadius: BorderRadius.circular(24),
                        )
                      : null,
                  child: Icon(
                    item.$1,
                    size: 23,
                    color: index == 0 ? colors.nav : colors.navInk,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
