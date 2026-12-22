import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/invitation_repository.dart';
import 'join_cubit.dart';
import 'display_code.dart';

class JoinPage extends StatefulWidget {
  const JoinPage({super.key});
  @override
  State<JoinPage> createState() => _JoinPageState();
}

class _JoinPageState extends State<JoinPage> {
  final code = TextEditingController();

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context), s = AppLocalizations.of(context);
    final session = context.watch<SessionCubit>();
    final email = session.state.account!.email;
    return BlocProvider(
      create: (context) => JoinCubit(context.read<InvitationRepository>()),
      child: BlocConsumer<JoinCubit, JoinState>(
        listener: (context, state) {
          if (state.refreshRequired) {
            code.clear();
          } else if (state.joined) {
            session.afterJoin();
          } else if (state.error == Failure.expired) {
            session.accessLost(Failure.expired);
          }
        },
        builder: (context, state) {
          final join = context.read<JoinCubit>();
          final preview = state.preview;
          final role = preview?.role == InviteRole.guardian
              ? s.guardian
              : s.student;
          final busy = session.state.busy || state.busy;
          void back() {
            if (session.state.busy || join.state.busy) return;
            if (join.state.refreshRequired) {
              session.afterJoin();
            } else {
              session.back();
            }
          }

          Widget layout({
            required Key key,
            required AccountAction action,
            required List<Widget> children,
          }) => PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back();
            },
            child: AccountLayout(
              key: key,
              title: s.invite,
              rays: c.mint,
              busy: busy,
              onBack: back,
              action: action,
              children: children,
            ),
          );

          if (state.refreshRequired) {
            return layout(
              key: const ValueKey('refresh-invitation'),
              action: AccountAction(s.refreshLinks, session.afterJoin),
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    s.inviteUnconfirmed,
                    style: AppType.body(16, 24, c.ink),
                  ),
                ),
              ],
            );
          }
          return layout(
            key: ValueKey((preview, state.error)),
            action: AccountAction(
              preview == null ? s.checkInvite : s.connectAccount,
              () {
                FocusScope.of(context).unfocus();
                if (!busy) join.submit(code.text);
              },
            ),
            children: [
              AccountBanner(
                s.connectingAccount,
                preview == null ? s.inviteCode : role,
                compact: true,
                trailing: CircleAvatar(
                  radius: 38,
                  backgroundColor: c.sun,
                  child: Icon(Icons.link, color: c.cardInk, size: 38),
                ),
              ),
              AccountSection(s.connectionDetails),
              if (preview == null) ...[
                TextField(
                  controller: code,
                  enabled: !busy,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: s.inviteCode,
                    hintText: 'XXXX-XXXX-XXXX-XXXX',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    filled: true,
                    fillColor: c.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ] else ...[
                AccountTile(
                  s.inviteCode,
                  displayCode(code.text),
                  Icons.link,
                  c.mint,
                  join.edit,
                ),
                AccountTile(
                  s.teacherArea,
                  preview.workspace,
                  Icons.person_outline,
                  c.mint,
                  null,
                ),
              ],
              AccountTile(
                s.connectingAccount,
                preview == null ? email : '$email · $role',
                Icons.favorite_border,
                c.sun,
                null,
              ),
              if (state.error case final error?)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error == Failure.invalid || error == Failure.notFound
                        ? s.unusableInvite
                        : failureText(s, error),
                    style: AppType.body(
                      15,
                      21,
                      Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
