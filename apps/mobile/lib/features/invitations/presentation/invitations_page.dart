import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/student_avatar.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../../students/domain/student_repository.dart';
import '../domain/invitation_repository.dart';
import 'invitations_cubit.dart';
import 'display_code.dart';

class InvitationsPage extends StatefulWidget {
  const InvitationsPage(
    this.student,
    this.back,
    this.onAccessLost, {
    super.key,
  });
  final Student student;
  final VoidCallback back;
  final ValueChanged<Failure> onAccessLost;
  @override
  State<InvitationsPage> createState() => _InvitationsPageState();
}

class _InvitationsPageState extends State<InvitationsPage> {
  final email = TextEditingController();
  InviteRole? role;
  Invitation? removing;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  void reset() => setState(() {
    role = null;
    removing = null;
    email.clear();
  });

  Future<void> copy(String code) async {
    final s = AppLocalizations.of(context);
    var text = s.codeCopied;
    try {
      await Clipboard.setData(ClipboardData(text: code));
    } catch (_) {
      text = s.serviceError;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context), s = AppLocalizations.of(context);
    final student = widget.student;
    final session = context.watch<SessionCubit>();
    String label(InviteRole role) =>
        role == InviteRole.student ? s.inviteStudent : s.inviteGuardian;
    return BlocProvider(
      create: (context) =>
          InvitationsCubit(context.read<InvitationRepository>(), student.id)
            ..load(),
      child: BlocConsumer<InvitationsCubit, InvitationsState>(
        listener: (context, state) {
          if (state.error == Failure.expired ||
              state.error == Failure.forbidden) {
            widget.onAccessLost(state.error!);
          } else if (!state.busy &&
              (state.error == null || state.error == Failure.notFound)) {
            reset();
          }
        },
        builder: (context, state) {
          final flow = context.read<InvitationsCubit>();
          final busy = state.busy || session.state.busy;
          final target = removing;
          final choice = role;
          final issued = state.issued;
          void back() {
            if (busy) return;
            if (choice != null || target != null) {
              reset();
            } else {
              widget.back();
            }
          }

          final stale = state.error == Failure.notFound;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back();
            },
            child: AccountLayout(
              key: ValueKey((choice, target?.id, state.error)),
              caption: s.teacher,
              title: s.invitations,
              rays: c.mint,
              busy: busy,
              onBack: back,
              action: stale
                  ? AccountAction(s.refreshLinks, flow.load)
                  : choice != null
                  ? AccountAction(s.issueCode, () {
                      FocusScope.of(context).unfocus();
                      flow.issue(choice, email.text);
                    })
                  : target != null
                  ? AccountAction(
                      target.linked ? s.disconnect : s.cancelInvite,
                      () => flow.revoke(target),
                    )
                  : AccountAction(s.backProfile, widget.back),
              children: [
                AccountBanner(
                  [
                    student.grade,
                    student.subject,
                  ].whereType<String>().join(' · '),
                  student.fullName,
                  compact: true,
                  trailing: StudentAvatar(
                    student.fullName,
                    c.lavender,
                    large: true,
                  ),
                ),
                AccountSection(choice == null ? s.links : s.newInvitation),
                if (state.error case final error?) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      switch (error) {
                        Failure.invalid => s.invalidEmail,
                        Failure.conflict => s.inviteConflict,
                        Failure.notFound => s.linksChanged,
                        _ => failureText(s, error),
                      },
                      style: AppType.body(
                        15,
                        21,
                        Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  if (!stale)
                    TextButton(
                      onPressed: flow.load,
                      child: Text(s.refreshLinks),
                    ),
                ],
                if (!stale) ...[
                  if (choice != null) ...[
                    Text(label(choice), style: AppType.body(17, 23, c.ink)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: email,
                      enabled: !busy,
                      autocorrect: false,
                      enableSuggestions: false,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: s.email,
                        filled: true,
                        fillColor: c.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(s.inviteHint, style: AppType.body(15, 21, c.muted)),
                    TextButton(onPressed: reset, child: Text(s.cancelAction)),
                  ] else if (target != null) ...[
                    AccountTile(
                      label(target.role),
                      target.email,
                      Icons.link_off,
                      c.pink,
                      null,
                    ),
                    Text(target.linked ? s.disconnectHint : s.cancelHint),
                    TextButton(onPressed: reset, child: Text(s.cancelAction)),
                  ] else ...[
                    if (!busy && state.items.isEmpty && state.error == null)
                      Text(s.noLinks, style: AppType.body(15, 21, c.muted)),
                    for (final row
                        in issued == null ? state.items : [issued.invitation])
                      AccountTile(
                        label(row.role),
                        '${row.email} · ${row.linked ? s.connected : s.pendingInvite}',
                        row.linked ? Icons.check : Icons.schedule,
                        c.mint,
                        () => setState(() => removing = row),
                        compact: true,
                      ),
                    if (issued != null) ...[
                      AccountTile(
                        s.singleCode,
                        displayCode(issued.code),
                        Icons.key_outlined,
                        c.sun,
                        null,
                        compact: true,
                      ),
                      AccountTile(
                        s.copyCode,
                        s.shareHint,
                        Icons.copy_outlined,
                        c.pink,
                        () => copy(issued.code),
                        compact: true,
                      ),
                    ],
                    if (state.error == null)
                      TextButton(
                        onPressed: flow.load,
                        child: Text(s.refreshLinks),
                      ),
                    if (issued == null) ...[
                      AccountSection(s.newInvitation),
                      for (final item in InviteRole.values)
                        AccountTile(
                          label(item),
                          s.issueCode,
                          Icons.add,
                          item == InviteRole.student ? c.sun : c.pink,
                          () => setState(() => role = item),
                          compact: true,
                        ),
                    ],
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
