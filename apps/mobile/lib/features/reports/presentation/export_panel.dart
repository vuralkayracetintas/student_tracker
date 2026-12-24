import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/report.dart';
import 'report_cubit.dart';

typedef ExportChoice = ({
  String title,
  String subtitle,
  IconData icon,
  Future<ReportFile> Function() build,
});

String fileDetails(AppLocalizations s, ReportFile file) => [
  if (file.pages case final pages?) s.repPages(pages),
  s.repSize((file.bytes.length / 1024).ceil()),
].join(' · ');

/// D78 with several [choices], D80 with a single one.
class ExportPanel extends StatefulWidget {
  const ExportPanel({
    super.key,
    required this.files,
    required this.source,
    required this.choices,
    this.contents,
  });
  final FileSaver files;

  /// The file is prepared again when this changes.
  final Object source;
  final List<ExportChoice> choices;

  /// What the file holds, listed when there is nothing to choose.
  final String? contents;
  @override
  State<ExportPanel> createState() => _ExportPanelState();
}

class _ExportPanelState extends State<ExportPanel> {
  late final cubit = ExportCubit(widget.files);
  int selected = 0;

  @override
  void initState() {
    super.initState();
    prepare();
  }

  @override
  void didUpdateWidget(ExportPanel old) {
    super.didUpdateWidget(old);
    if (widget.source != old.source) prepare(refresh: true);
  }

  @override
  void dispose() {
    cubit.close();
    super.dispose();
  }

  void prepare({bool refresh = false}) =>
      cubit.prepare(widget.choices[selected].build, refresh: refresh);

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    return BlocConsumer<ExportCubit, ExportState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.failure == Failure.expired ||
            state.failure == Failure.forbidden) {
          context.read<SessionCubit>().accessLost(state.failure!);
        }
      },
      builder: (context, state) {
        final file = state.file;
        final single = widget.choices.length == 1;
        final waiting = file == null ? s.repPreparing : fileDetails(s, file);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, choice) in widget.choices.indexed)
              AccountTile(
                single ? file?.name ?? choice.title : choice.title,
                single && !state.failed ? waiting : choice.subtitle,
                choice.icon,
                c.mint,
                single || state.saving
                    ? null
                    : () {
                        // Choosing the same file again keeps its outcome.
                        if (i == selected && !state.failed) return;
                        setState(() => selected = i);
                        prepare();
                      },
                selected: single ? null : i == selected,
              ),
            if (widget.contents case final contents?)
              AccountTile(
                s.repContents,
                contents,
                Icons.assignment_outlined,
                c.mint,
                null,
              ),
            AccountTile(
              s.repSave,
              single || file == null
                  ? s.repSaveInfo
                  : '${file.name} · $waiting',
              Icons.file_download_outlined,
              c.sun,
              file == null || state.saving ? null : cubit.save,
            ),
            if (state.preparing || state.saving)
              LinearProgressIndicator(semanticsLabel: s.waiting),
            Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.saved case final saved?)
                    Text(
                      saved ? s.repSaved : s.repNotSaved,
                      style: AppType.body(15, 21, c.ink),
                    ),
                  if (state.failed)
                    Text(switch (state.failure) {
                      null => s.repNotPrepared,
                      Failure.notFound => s.studentMissing,
                      final failure => failureText(s, failure),
                    }),
                ],
              ),
            ),
            if (state.failed)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: prepare, child: Text(s.retry)),
              ),
          ],
        );
      },
    );
  }
}
