import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/picture_field.dart';
import '../../../design_system/student_avatar.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../../dashboard/presentation/dashboard_art.dart';
import '../domain/messages.dart';
import 'chat_cubit.dart';
import 'inbox_cubit.dart';
import 'polling.dart';

part 'chat_view.dart';

/// D61 and, behind each conversation, D62.
class MessagesPage extends StatefulWidget {
  const MessagesPage(
    this.repository, {
    super.key,
    required this.teacher,
    required this.now,
    this.thread,
  });
  final MessageRepository repository;
  final bool teacher;
  final DateTime Function() now;

  /// Opened directly, for example from a notification.
  final String? thread;
  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  late String? thread = widget.thread;
  bool unreadOnly = false;

  void back() {
    if (thread != null && widget.thread == null) {
      setState(() => thread = null);
    } else {
      context.read<SessionCubit>().back();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) back();
    },
    child: switch (thread) {
      null => BlocProvider(
        create: (_) => InboxCubit(widget.repository),
        child: Builder(builder: inbox),
      ),
      final id => BlocProvider(
        key: ValueKey(id),
        create: (_) => ChatCubit(widget.repository, id),
        child: _ChatView(teacher: widget.teacher, now: widget.now, back: back),
      ),
    },
  );

  Widget inbox(BuildContext context) => Polling(
    every: const Duration(seconds: 20),
    look: context.read<InboxCubit>().load,
    child: BlocConsumer<InboxCubit, InboxState>(
      listener: (context, state) => _leave(context, state.failure),
      builder: (context, state) {
        final s = AppLocalizations.of(context), c = AppColors.of(context);
        final all = state.items;
        final items = [
          for (final item in all ?? const <Conversation>[])
            if (!unreadOnly || item.unread > 0) item,
        ];
        final colors = [c.lavender, c.mint, c.sun, c.pink];
        return AccountLayout(
          title: s.msgTitle,
          rays: c.mint,
          onBack: back,
          children: [
            if (state.failure case final failure?) ...[
              Text(failureText(s, failure)),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: context.read<InboxCubit>().load,
                  child: Text(s.retry),
                ),
              ),
            ],
            if (all == null) ...[
              if (state.busy)
                LinearProgressIndicator(semanticsLabel: s.waiting),
            ] else if (all.isEmpty)
              Text(s.msgNoLink, style: AppType.body(16, 22, c.muted))
            else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (label, only) in [
                    (s.msgInbox, false),
                    (s.msgUnread, true),
                  ])
                    AccountChip(
                      label,
                      c.mint,
                      unreadOnly == only,
                      () => setState(() => unreadOnly = only),
                    ),
                ],
              ),
              AccountSection(s.msgThreads),
              if (items.isEmpty)
                Text(s.msgNoUnread, style: AppType.body(16, 22, c.muted)),
              for (final (index, item) in items.indexed)
                AccountTile(
                  _name(s, item.thread, widget.teacher),
                  [
                    if (item.unread > 0) s.msgCount(item.unread),
                    _preview(s, item.last),
                  ].join(' · '),
                  Icons.chat_outlined,
                  colors[index % colors.length],
                  () => setState(() => thread = item.thread.id),
                  leading: StudentAvatar(
                    widget.teacher
                        ? item.thread.student
                        : item.thread.workspace,
                    colors[index % colors.length],
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}

void _leave(BuildContext context, Failure? failure) {
  if (failure == Failure.expired || failure == Failure.forbidden) {
    context.read<SessionCubit>().accessLost(failure!);
  }
}

String _name(AppLocalizations s, MessageThread t, bool teacher) => teacher
    ? t.guardian
          ? s.msgGuardianOf(t.student)
          : t.student
    // A guardian can have several children with the same teacher.
    : t.guardian
    ? '${t.workspace} · ${t.student}'
    : t.workspace;

String _preview(AppLocalizations s, Message? last) {
  if (last == null) return s.msgNone;
  if (last.withdrawn) return s.msgWithdrawn;
  final text = last.text.replaceAll(RegExp(r'\s+'), ' ').characters;
  final short = text.isEmpty
      ? s.msgPhoto
      : text.length > 80
      ? '${text.take(80)}…'
      : '$text';
  return last.mine ? '${s.msgYou}: $short' : short;
}
