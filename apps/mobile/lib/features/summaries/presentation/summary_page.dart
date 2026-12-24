import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/summary.dart';
import 'checklist_art.dart';
import 'summary_cubit.dart';

/// D77 without the voice recording. The whole text and its readers are on the
/// screen when the teacher approves.
class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context), s = AppLocalizations.of(context);
    final session = context.read<SessionCubit>();
    final cubit = context.read<SummaryCubit>();
    return BlocConsumer<SummaryCubit, SummaryState>(
      listener: (context, state) {
        if (state.failure == Failure.expired ||
            state.failure == Failure.forbidden) {
          session.accessLost(state.failure!);
        }
      },
      builder: (context, state) {
        final value = state.value;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !state.busy) session.back();
          },
          child: AccountLayout(
            title: s.sumTitle,
            caption: value?.name ?? s.teacher,
            busy: state.busy,
            onBack: session.back,
            action: value == null
                ? null
                : value.shared
                ? AccountAction(s.ddRevokeNote, cubit.revoke)
                : value.plus
                ? AccountAction(
                    s.sumShare,
                    value.isEmpty || state.audience == null
                        ? null
                        : cubit.share,
                  )
                : null,
            children: [
              if (state.failure case final failure?) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    switch (failure) {
                      Failure.conflict => s.sumConflict,
                      Failure.notFound => s.sumMissing,
                      _ => failureText(s, failure),
                    },
                    style: AppType.body(
                      15,
                      21,
                      Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: state.retry,
                  child: Text(
                    failure == Failure.conflict ? s.classReload : s.retry,
                  ),
                ),
              ],
              if (value != null) ...[
                AccountBanner(
                  s.sumApproval,
                  value.shared ? s.sumShared : s.sumDraft,
                  compact: true,
                  color: value.shared ? c.mint : c.lavender,
                  trailing: const ChecklistArt(),
                ),
                if (value.shared || value.plus)
                  ..._content(context, state, value)
                else ...[
                  const SizedBox(height: 18),
                  AccountTile(
                    s.sumPlus,
                    s.sumPlusInfo,
                    Icons.workspace_premium_outlined,
                    c.sun,
                    session.hasSubscription ? session.subscription : null,
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    SummaryState state,
    LessonSummary value,
  ) {
    final c = AppColors.of(context), s = AppLocalizations.of(context);
    final cubit = context.read<SummaryCubit>();
    final open = !value.shared;
    final names = {
      Audience.student: s.student,
      Audience.guardian: s.guardian,
      Audience.both: s.ddBoth,
    };
    Widget text(
      String title,
      String text,
      IconData icon,
      Color color,
      Future<void> Function(String) save,
    ) => AccountTile(
      title,
      text.isEmpty ? s.sumEmpty : text,
      icon,
      color,
      open
          ? () async {
              final next = await showDialog<String>(
                context: context,
                builder: (_) => _TextDialog(title, text),
              );
              if (next != null) await save(next);
            }
          : null,
      compact: true,
    );
    return [
      AccountSection(open ? s.sumBefore : s.sumContent),
      if (open || value.evaluation.isNotEmpty)
        text(
          s.sumEvaluation,
          value.evaluation,
          Icons.edit_outlined,
          c.mint,
          (v) => cubit.edit(evaluation: v),
        ),
      if (open || value.practice.isNotEmpty)
        text(
          s.sumPractice,
          value.practice,
          Icons.assignment_outlined,
          c.sun,
          (v) => cubit.edit(practice: v),
        ),
      AccountTile(
        s.sumAudience,
        names[value.audience ?? state.audience] ?? s.sumChoose,
        Icons.people_outline_rounded,
        c.pink,
        open
            ? () async {
                final next = await showDialog<Audience>(
                  context: context,
                  builder: (dialog) => SimpleDialog(
                    title: Text(s.sumAudience),
                    children: [
                      for (final MapEntry(:key, value: name) in names.entries)
                        SimpleDialogOption(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                          onPressed: () => Navigator.pop(dialog, key),
                          child: Text(name),
                        ),
                    ],
                  ),
                );
                if (next != null) cubit.choose(next);
              }
            : null,
        compact: true,
      ),
      const SizedBox(height: 4),
      Text(
        open ? s.sumDraftInfo : s.sumSharedInfo,
        style: AppType.body(14, 20, c.muted, bold: false),
      ),
    ];
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog(this.title, this.text);
  final String title, text;
  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: 4,
        maxLines: 10,
        maxLength: 1000,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancelAction),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: Text(s.ddSave),
        ),
      ],
    );
  }
}
