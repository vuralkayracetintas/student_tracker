import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../app/theme_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/account.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context), s = AppLocalizations.of(context);
    final flow = context.watch<SessionCubit>();
    final account = flow.state.account!;
    final choices = account.choices.toList();
    final current = account.current;
    final mode = context.watch<ThemeCubit>().state;
    final labels = {
      Role.teacher: (
        s.teacher,
        s.teacherInfo,
        Icons.group_outlined,
        c.lavender,
      ),
      Role.student: (s.student, s.studentInfo, Icons.school_outlined, c.sun),
      Role.guardian: (
        s.guardian,
        s.guardianInfo,
        Icons.favorite_border,
        c.mint,
      ),
    };
    final compact = flow.state.step == StepId.choose && choices.isNotEmpty;
    final logout = AccountTile(
      s.signOut,
      s.logoutInfo,
      Icons.logout,
      c.mint,
      flow.logout,
      compact: compact,
    );
    if (flow.state.step == StepId.account) {
      final themes = {
        ThemeMode.system: (s.system, c.lavender),
        ThemeMode.light: (s.light, c.sun),
        ThemeMode.dark: (s.dark, c.mint),
      };
      return AccountLayout(
        title: s.account,
        onBack: flow.hasHome ? flow.back : null,
        children: [
          Text(account.email, style: AppType.body(15, 22, c.muted)),
          AccountSection(s.appearance),
          Wrap(
            spacing: 8,
            children: [
              for (final item in themes.entries)
                AccountChip(
                  item.value.$1,
                  item.value.$2,
                  mode == item.key,
                  () => context.read<ThemeCubit>().select(item.key),
                ),
            ],
          ),
          AccountSection(s.settings),
          AccountTile(
            s.changeRole,
            current == null
                ? s.unassigned
                : '${labels[current.role]!.$1} · ${account.name(current)}',
            Icons.person_outline,
            c.mint,
            () => flow.open(StepId.choose),
          ),
          if (flow.hasNotifications && current != null)
            AccountTile(
              s.notifications,
              s.alertInfo,
              Icons.notifications_none_rounded,
              c.sun,
              flow.notifications,
            ),
          if (flow.hasConnections && current != null)
            AccountTile(
              s.linkTitle,
              s.linkInfo,
              Icons.widgets_outlined,
              c.mint,
              flow.connections,
            ),
          if (flow.hasMessages && current != null)
            AccountTile(
              s.msgTitle,
              current.role == Role.teacher ? s.msgTeacherInfo : s.msgInfo,
              Icons.chat_outlined,
              c.lavender,
              flow.messages,
            ),
          if (flow.hasSubscription && current?.role == Role.teacher)
            AccountTile(
              s.plusTitle,
              s.plusExplore,
              Icons.star_outline_rounded,
              c.lavender,
              flow.subscription,
            ),
          if (account.links.isNotEmpty) ...[
            AccountTile(
              s.calendar,
              s.linkedStudents,
              Icons.calendar_today_outlined,
              c.lavender,
              () => flow.calendar(),
            ),
            AccountSection(s.linkedStudents),
            for (final link in account.links)
              AccountTile(
                link.fullName,
                link.subject,
                Icons.school_outlined,
                c.mint,
                null,
              ),
            TextButton(onPressed: flow.start, child: Text(s.refreshLinks)),
          ],
          logout,
        ],
      );
    }
    final singleRole =
        choices.isNotEmpty && choices.map((e) => e.role).toSet().length == 1;
    return AccountLayout(
      title: choices.isEmpty
          ? s.begin
          : singleRole
          ? s.chooseArea
          : s.roles,
      rays: c.sun,
      onBack: current == null ? null : flow.back,
      action: AccountAction(s.useInvite, () => flow.open(StepId.invite)),
      children: [
        AccountBanner(s.oneAccount, s.profiles, compact: true),
        AccountSection(s.next),
        if (choices.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(s.unassigned),
          ),
        for (final choice in choices)
          AccountTile(
            singleRole ? account.name(choice) : labels[choice.role]!.$1,
            singleRole
                ? labels[choice.role]!.$1
                : '${account.name(choice)} · ${labels[choice.role]!.$2}',
            labels[choice.role]!.$3,
            labels[choice.role]!.$4,
            () => flow.select(choice),
            compact: compact,
          ),
        if (!account.ownsWorkspace)
          AccountTile(
            s.createArea,
            s.privateArea,
            Icons.add,
            c.lavender,
            () => flow.open(StepId.create),
            compact: compact,
          ),
        logout,
      ],
    );
  }
}
