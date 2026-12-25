import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/connections.dart';
import 'connections_cubit.dart';

/// D63 and, behind its last row, D81.
class ConnectionsPage extends StatefulWidget {
  const ConnectionsPage({super.key, required this.now});
  final DateTime Function() now;
  @override
  State<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends State<ConnectionsPage> {
  bool tools = false, choosing = false;

  /// Unsaved choices. Null follows what is stored.
  Sharing? draft;
  SessionCubit get session => context.read<SessionCubit>();
  ConnectionsCubit get cubit => context.read<ConnectionsCubit>();
  AppLocalizations get s => AppLocalizations.of(context);
  AppColors get c => AppColors.of(context);

  void back() => tools ? setState(() => tools = false) : session.back();

  void change(
    Sharing value, {
    CalendarMode? calendar,
    PhoneCalendar? target,
    bool? calendarNames,
    bool? small,
    bool? medium,
    bool? widgetNames,
  }) => setState(
    () => draft = (
      calendar: calendar ?? value.calendar,
      target: calendar == null ? value.target : target,
      calendarNames: calendarNames ?? value.calendarNames,
      small: small ?? value.small,
      medium: medium ?? value.medium,
      widgetNames: widgetNames ?? value.widgetNames,
    ),
  );

  Future<void> save(Sharing value) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = s.linkSaved;
    final done = await cubit.save(value);
    if (!mounted) return;
    // A refused choice stays on screen, so it can be tried again.
    if (cubit.state.sharing == value) setState(() => draft = null);
    if (done) messenger.showSnackBar(SnackBar(content: Text(saved)));
  }

  Future<void> choose(Sharing value) async {
    if (choosing) return;
    choosing = true;
    try {
      final calendars = await cubit.calendars();
      if (calendars == null || !mounted) return;
      final target = await showModalBottomSheet<PhoneCalendar>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _CalendarSheet(calendars, value.target),
      );
      if (target != null && mounted) {
        change(value, calendar: CalendarMode.account, target: target);
      }
    } finally {
      choosing = false;
    }
  }

  List<Widget> _problem(ConnectionsState state) => [
    if (state.failure case final failure?) ...[
      Text(
        failureText(s, failure),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(onPressed: cubit.refresh, child: Text(s.retry)),
      ),
    ],
    switch (state.problem) {
      CalendarProblem.blocked => AccountTile(
        s.linkBlocked,
        s.linkBlockedInfo,
        Icons.event_busy_outlined,
        c.pink,
        cubit.openSettings,
      ),
      CalendarProblem.gone => AccountTile(
        s.linkGone,
        s.linkGoneInfo,
        Icons.event_busy_outlined,
        c.pink,
        null,
      ),
      CalendarProblem.failed => AccountTile(
        s.linkFailed,
        s.linkFailedInfo,
        Icons.event_busy_outlined,
        c.pink,
        cubit.refresh,
      ),
      null => const SizedBox.shrink(),
    },
    if (state.homeFailed)
      AccountTile(
        s.toolsFailed,
        s.linkFailedInfo,
        Icons.widgets_outlined,
        c.pink,
        cubit.refresh,
      ),
  ];

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(text, style: AppType.body(14, 20, c.muted, bold: false)),
  );

  List<Widget> _connections(Sharing value, bool named) => [
    AccountSection(s.linkSync),
    AccountTile(
      s.linkOwn,
      s.linkOwnInfo,
      Icons.calendar_today_outlined,
      c.mint,
      () => change(value, calendar: CalendarMode.own),
      selected: value.calendar == CalendarMode.own,
    ),
    AccountTile(
      s.linkAccount,
      switch (value.target) {
        final target? when value.calendar == CalendarMode.account => [
          target.name,
          if (target.account.isNotEmpty && target.account != target.name)
            target.account,
        ].join(' · '),
        _ => s.linkAccountInfo,
      },
      Icons.calendar_today_outlined,
      c.mint,
      () => choose(value),
      selected: value.calendar == CalendarMode.account,
    ),
    AccountTile(
      s.linkOff,
      s.linkOffInfo,
      Icons.event_busy_outlined,
      c.sun,
      () => change(value, calendar: CalendarMode.off),
      selected: value.calendar == CalendarMode.off,
    ),
    if (named && value.calendar != CalendarMode.off)
      AccountTile(
        s.linkNames,
        s.linkNamesInfo,
        Icons.badge_outlined,
        c.pink,
        () => change(value, calendarNames: !value.calendarNames),
        switched: value.calendarNames,
      ),
    AccountTile(
      s.toolsTitle,
      s.toolsInfo,
      Icons.widgets_outlined,
      c.lavender,
      () => setState(() => tools = true),
    ),
    _note(s.linkNote),
  ];

  String _next(Agenda agenda) {
    final now = widget.now();
    final lesson = agenda.next(now);
    if (lesson == null) return s.toolsNone;
    final start = lesson.start;
    final today =
        start.year == now.year &&
        start.month == now.month &&
        start.day == now.day;
    final time = DateFormat(today ? 'HH.mm' : 'd MMM HH.mm', 'tr');
    return '${time.format(start)} · ${lesson.title}';
  }

  List<Widget> _tools(Sharing value, Agenda? agenda, bool named) => [
    if (agenda != null)
      AccountBanner(s.toolsNext, _next(agenda), compact: true),
    AccountSection(s.toolsOptions),
    AccountTile(
      s.toolsSmall,
      s.toolsSmallInfo,
      Icons.calendar_today_outlined,
      c.sun,
      () => change(value, small: !value.small),
      switched: value.small,
    ),
    AccountTile(
      s.toolsMedium,
      s.toolsMediumInfo,
      Icons.assignment_outlined,
      c.mint,
      () => change(value, medium: !value.medium),
      switched: value.medium,
    ),
    if (named)
      AccountTile(
        s.toolsPrivacy,
        s.toolsPrivacyInfo,
        Icons.lock_outline_rounded,
        c.sun,
        () => change(value, widgetNames: !value.widgetNames),
        switched: !value.widgetNames,
      ),
    _note(s.toolsNote),
  ];

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ConnectionsCubit, ConnectionsState>(
        listener: (context, state) {
          if (state.failure case final failure?
              when failure == Failure.expired || failure == Failure.forbidden) {
            session.accessLost(failure);
          }
        },
        builder: (context, state) {
          final value = draft ?? state.sharing;
          // Students only see their own lessons, so there is no name to hide.
          final named = session.state.account?.current?.role != Role.student;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back();
            },
            child: AccountLayout(
              key: ValueKey(tools),
              title: tools ? s.toolsScreen : s.linkTitle,
              rays: tools ? c.sun : c.mint,
              onBack: back,
              busy: state.busy,
              action: value == null
                  ? null
                  : AccountAction(
                      tools ? s.toolsSave : s.linkSave,
                      state.busy ? null : () => save(value),
                    ),
              children: [
                ..._problem(state),
                if (value != null)
                  ...tools
                      ? _tools(value, state.agenda, named)
                      : _connections(value, named),
              ],
            ),
          );
        },
      );
}

class _CalendarSheet extends StatelessWidget {
  const _CalendarSheet(this.calendars, this.current);
  final List<PhoneCalendar> calendars;
  final PhoneCalendar? current;
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context), s = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.linkChoose, style: AppType.display(23, 28, c.ink)),
            const SizedBox(height: 8),
            Text(
              calendars.isEmpty ? s.linkEmpty : s.linkChooseInfo,
              style: AppType.body(14, 20, c.muted, bold: false),
            ),
            const SizedBox(height: 8),
            for (final item in calendars)
              ListTile(
                title: Text(item.name),
                subtitle: item.account.isEmpty ? null : Text(item.account),
                selected: item.id == current?.id,
                trailing: item.id == current?.id
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(context, item),
              ),
          ],
        ),
      ),
    );
  }
}
