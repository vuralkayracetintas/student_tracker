import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import 'notifications_cubit.dart';

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final session = context.read<SessionCubit>();
    final unread =
        session.hasNotifications &&
        context.select<NotificationsCubit, bool>(
          (cubit) => cubit.state.feed?.unread ?? false,
        );
    return IconButton(
      onPressed: session.hasNotifications ? session.notifications : null,
      icon: Badge(
        isLabelVisible: unread,
        smallSize: 10,
        backgroundColor: c.pink,
        child: Icon(
          Icons.notifications_none_rounded,
          color: c.ink,
          size: 24,
          semanticLabel: unread ? s.alertUnread : s.notifications,
        ),
      ),
    );
  }
}
