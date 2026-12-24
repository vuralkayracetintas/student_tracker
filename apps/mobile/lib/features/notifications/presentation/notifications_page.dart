import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/notifications.dart';
import 'notification_text.dart';
import 'notifications_cubit.dart';

part 'reminder_settings.dart';

/// D60 and, behind its button, D64.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.now});
  final DateTime Function() now;
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool settings = false, week = false;
  AlertSettings? draft;
  SessionCubit get session => context.read<SessionCubit>();
  NotificationsCubit get cubit => context.read<NotificationsCubit>();
  AppLocalizations get s => AppLocalizations.of(context);
  AppColors get c => AppColors.of(context);
  Role get role => session.state.account!.current!.role;

  @override
  void initState() {
    super.initState();
    cubit.markRead();
  }

  void back() {
    if (settings) {
      setState(() {
        settings = false;
        draft = null;
      });
    } else {
      session.back();
    }
  }

  void listen(BuildContext context, AlertState state) {
    if (state.failure case final failure?
        when failure == Failure.expired || failure == Failure.forbidden) {
      session.accessLost(failure);
    } else if (!settings) {
      cubit.markRead();
    }
  }

  Future<void> save() async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = s.alertSaved;
    if (!await cubit.save(draft!) || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(saved)));
    if (settings) back();
  }

  void open(Alert item) {
    switch (item.kind) {
      case AlertKind.lesson:
        session.calendar(item.target);
      case AlertKind.request || AlertKind.offer:
        session.calendar('requests');
      case AlertKind.accepted || AlertKind.rejected:
        session.calendar();
      case AlertKind.overdue:
        session.finance(item.target);
      case AlertKind.message:
        session.messages(item.target);
      case AlertKind.due ||
          AlertKind.assigned ||
          AlertKind.handedIn ||
          AlertKind.reviewed:
        role == Role.teacher ? session.classroom() : session.home();
    }
  }

  (IconData, Color) look(AlertKind kind) => switch (kind) {
    AlertKind.lesson => (Icons.calendar_today_outlined, c.sun),
    AlertKind.request ||
    AlertKind.offer ||
    AlertKind.accepted ||
    AlertKind.rejected => (Icons.schedule_rounded, c.mint),
    AlertKind.overdue => (Icons.account_balance_wallet_outlined, c.pink),
    AlertKind.message => (Icons.chat_outlined, c.lavender),
    _ => (Icons.assignment_outlined, c.sun),
  };

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<NotificationsCubit, AlertState>(
        listener: listen,
        builder: (context, state) {
          final feed = state.feed;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back();
            },
            child: AccountLayout(
              key: ValueKey(settings),
              title: settings ? s.alertReminders : s.notifications,
              rays: settings ? c.mint : c.sun,
              onBack: back,
              busy: settings && state.busy,
              action: feed == null
                  ? null
                  : settings
                  ? AccountAction(s.ddSave, state.busy ? null : save)
                  : AccountAction(
                      s.alertPreferences,
                      () => setState(() {
                        settings = true;
                        draft = feed.settings;
                      }),
                    ),
              children: [
                if (state.failure case final failure?) ...[
                  Text(
                    failureText(s, failure),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  if (!settings)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: cubit.refresh,
                        child: Text(s.retry),
                      ),
                    ),
                ],
                if (feed == null) ...[
                  if (state.busy)
                    LinearProgressIndicator(semanticsLabel: s.waiting),
                ] else if (settings)
                  _ReminderForm(
                    draft!,
                    role,
                    allowed: state.allowed,
                    onAllow: cubit.allow,
                    onChanged: (value) => setState(() => draft = value),
                  )
                else
                  ...news(feed),
              ],
            ),
          );
        },
      );

  List<Widget> news(AlertFeed feed) {
    final now = widget.now();
    final items = [
      for (final item in feed.items)
        if (week || isToday(item, now)) item,
    ];
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          AccountChip(
            s.alertToday,
            c.sun,
            !week,
            () => setState(() => week = false),
          ),
          AccountChip(
            s.alertWeek,
            c.mint,
            week,
            () => setState(() => week = true),
          ),
        ],
      ),
      AccountSection(s.alertNews),
      if (items.isEmpty)
        Text(s.alertEmpty, style: AppType.body(16, 22, c.muted)),
      for (final item in items)
        AccountTile(
          alertTitle(s, item, now),
          alertDetail(s, item, now, named: role != Role.student),
          look(item.kind).$1,
          look(item.kind).$2,
          () => open(item),
          compact: true,
        ),
    ];
  }
}
