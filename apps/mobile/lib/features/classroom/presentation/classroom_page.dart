import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/classroom.dart';
import 'classroom_bloc.dart';
import 'work_types.dart';

part 'forms.dart';

enum _Tab { groups, work, library, templates, file }

enum _Form { group, source, assign, review }

String _status(AppLocalizations s, WorkStatus status) => switch (status) {
  WorkStatus.assigned => s.classAssigned,
  WorkStatus.submitted => s.classSubmitted,
  WorkStatus.revise => s.classRevise,
  WorkStatus.completed => s.classDone,
};
String _date(DateTime date) =>
    DateFormat('d MMM yyyy · HH:mm', 'tr').format(date);

class ClassroomPage extends StatefulWidget {
  const ClassroomPage({super.key, this.studentId});
  final String? studentId;
  @override
  State<ClassroomPage> createState() => _ClassroomPageState();
}

class _ClassroomPageState extends State<ClassroomPage> {
  late final bloc = context.read<ClassroomBloc>();
  late _Tab tab = widget.studentId == null ? _Tab.groups : _Tab.file;
  _Form? form;
  StudyGroup? group;
  Source? source;
  Assignment? assignment;
  Recipient? recipient;
  WorkStatus? filter;
  String? imageId;
  AppLocalizations get s => AppLocalizations.of(context);
  AppColors get c => AppColors.of(context);

  void open(_Tab next, [_Form? edit]) => setState(() {
    if (bloc.state.board != null &&
        (bloc.state.failure != null || bloc.state.image != null)) {
      bloc.add(DismissResult());
    }
    tab = next;
    form = edit;
    imageId = null;
    if (edit == null) {
      group = null;
      source = null;
      recipient = null;
      assignment = null;
    }
  });

  void back() {
    if (bloc.state.busy) return;
    if (form != null) {
      open(tab);
    } else {
      context.read<SessionCubit>().back();
    }
  }

  String get title => switch (form) {
    _Form.group => group == null ? s.classNew : s.classEdit,
    _Form.source => addLabel,
    _Form.assign => s.classAssign,
    _Form.review => s.classReview,
    null => tabs[tab]!,
  };
  String get addLabel => switch (tab) {
    _Tab.templates => s.classTemplate,
    _Tab.file => s.classAddFile,
    _ => s.classResource,
  };
  Map<_Tab, String> get tabs => {
    _Tab.groups: s.classGroups,
    _Tab.work: s.classWork,
    _Tab.library: s.classLibrary,
    _Tab.templates: s.classTemplates,
    if (widget.studentId != null) _Tab.file: s.classFile,
  };
  String get kind => switch (tab) {
    _Tab.templates => 'template',
    _Tab.file => 'file',
    _ => 'resource',
  };
  void listen(BuildContext context, ClassroomState state) {
    if (state.busy) return;
    if (state.failure == Failure.expired ||
        state.failure == Failure.forbidden) {
      context.read<SessionCubit>().accessLost(state.failure!);
    } else if (state.failure != null) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            state.recheck
                ? s.classRecheck
                : state.failure == Failure.conflict
                ? s.classRefresh
                : state.failure == Failure.invalid
                ? s.classInvalid
                : failureText(s, state.failure!),
          ),
        ),
      );
    } else if (state.saved) {
      if (form == _Form.assign) {
        filter = null;
        open(_Tab.work);
      } else {
        open(tab);
      }
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<ClassroomBloc, ClassroomState>(
    listener: listen,
    builder: (context, state) {
      final data = state.board;
      final error = state.failure;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) back();
        },
        child: AccountLayout(
          key: ValueKey((tab, form)),
          title: title,
          caption: s.teacher,
          onBack: back,
          busy: state.busy,
          children: [
            if (state.busy) const LinearProgressIndicator(),
            if (error != null) ...[
              Text(
                state.recheck
                    ? s.classRecheck
                    : error == Failure.conflict
                    ? s.classRefresh
                    : error == Failure.invalid
                    ? s.classInvalid
                    : failureText(s, error),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton(
                onPressed: () {
                  if (state.retry is LoadClassroom && data != null) open(tab);
                  bloc.add(state.retry!);
                },
                child: Text(
                  state.retry is LoadClassroom ? s.classReload : s.retry,
                ),
              ),
            ],
            if (data != null) ...[
              if (form == null) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final entry in tabs.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: tab == entry.key,
                        onSelected: (_) => open(entry.key),
                      ),
                    IconButton(
                      tooltip: s.classReload,
                      onPressed: () => bloc.add(LoadClassroom()),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              ...switch (form) {
                _Form.group => [_GroupForm(data, group)],
                _Form.source => [
                  _ContentForm(
                    data,
                    kind: kind,
                    studentId: tab == _Tab.file ? widget.studentId : null,
                  ),
                ],
                _Form.assign => [
                  _ContentForm(
                    data,
                    source: source,
                    studentId: tab == _Tab.file ? widget.studentId : null,
                    group: group,
                  ),
                ],
                _Form.review => [_ReviewForm(data, assignment!, recipient!)],
                null => switch (tab) {
                  _Tab.groups => groups(data),
                  _Tab.work => work(data),
                  _Tab.library ||
                  _Tab.templates ||
                  _Tab.file => sources(data, state.image),
                },
              },
            ],
          ],
        ),
      );
    },
  );

  List<Widget> groups(Classroom data) => [
    FilledButton.icon(
      onPressed: () => open(tab, _Form.group),
      icon: const Icon(Icons.add),
      label: Text(s.classNew),
    ),
    if (context.read<SessionCubit>().hasCalendar)
      OutlinedButton.icon(
        onPressed: () => context.read<SessionCubit>().calendar('new'),
        icon: const Icon(Icons.calendar_today_outlined),
        label: Text(s.ddPlan),
      ),
    const SizedBox(height: 16),
    if (data.groups.isEmpty) Text(s.classEmpty),
    for (final (index, g) in data.groups.indexed) ...[
      AccountTile(
        g.info.name,
        [
          g.info.subject,
          s.studentCount(g.members.length),
          g.members.map((id) => data.students[id]!.fullName).join(', '),
        ].join(' · '),
        Icons.groups_outlined,
        index.isEven ? c.mint : c.lavender,
        () {
          group = g;
          open(tab, _Form.group);
        },
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: () {
            group = g;
            open(tab, _Form.assign);
          },
          icon: const Icon(Icons.assignment_outlined),
          label: Text(s.classAssign),
        ),
      ),
    ],
  ];

  List<Widget> work(Classroom data, {String? studentId}) {
    final rows = [
      for (final a in data.assignments)
        for (final r in a.recipients)
          if (studentId == null
              ? (filter == null || filter == r.status)
              : r.studentId == studentId)
            (a, r),
    ];
    return [
      if (studentId == null) ...[
        FilledButton.icon(
          onPressed: () => open(tab, _Form.assign),
          icon: const Icon(Icons.add),
          label: Text(s.classAssign),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final value in <WorkStatus?>[null, ...WorkStatus.values])
              ChoiceChip(
                label: Text(value == null ? s.classAll : _status(s, value)),
                selected: filter == value,
                onSelected: (_) => setState(() => filter = value),
              ),
          ],
        ),
      ],
      const SizedBox(height: 12),
      if (rows.isEmpty) Text(s.classEmpty),
      for (final (a, r) in rows)
        AccountTile(
          a.title,
          [
            data.students[r.studentId]!.fullName,
            ?a.group,
            _date(a.due),
            _status(s, r.status),
            if (r.late) s.classLate,
          ].join(' · '),
          r.status == WorkStatus.completed
              ? Icons.check_rounded
              : Icons.assignment_outlined,
          r.late
              ? c.pink
              : r.status == WorkStatus.completed
              ? c.mint
              : c.sun,
          () {
            recipient = r;
            assignment = a;
            open(tab, _Form.review);
          },
        ),
    ];
  }

  List<Widget> sources(Classroom data, String? image) {
    final file = tab == _Tab.file;
    final list = data.sources.where(
      (m) => m.kind == kind && (!file || m.studentId == widget.studentId),
    );
    return [
      if (file) ...[
        AccountSection(
          data.students[widget.studentId]?.fullName ?? s.classFile,
        ),
        Text(s.classPrivate),
      ],
      FilledButton.icon(
        onPressed: () => open(tab, _Form.source),
        icon: const Icon(Icons.add),
        label: Text(addLabel),
      ),
      const SizedBox(height: 14),
      if (list.isEmpty) Text(s.classEmpty),
      for (final item in list)
        Card(
          color: c.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(item.title, style: AppType.display(22, 27, c.ink)),
                if (item.kind == 'template') Text(workTypes(s)[item.type]!),
                if (item.text.isNotEmpty) SelectableText(item.text),
                if (item.url.isNotEmpty) SelectableText(item.url),
                if (item.hasImage)
                  TextButton.icon(
                    onPressed: () {
                      imageId = item.id;
                      bloc.add(LoadImage(item.id));
                    },
                    icon: const Icon(Icons.image_outlined),
                    label: Text(s.ddOpenImage),
                  ),
                if (imageId == item.id && image != null)
                  Image.memory(
                    base64Decode(image),
                    cacheWidth: 720,
                    errorBuilder: (_, _, _) => Text(s.classImageError),
                  ),
                if (!file)
                  OutlinedButton(
                    onPressed: () {
                      source = item;
                      open(tab, _Form.assign);
                    },
                    child: Text(s.classUse),
                  ),
              ],
            ),
          ),
        ),
      if (file) ...[
        AccountSection(s.classWork),
        OutlinedButton(
          onPressed: () => open(tab, _Form.assign),
          child: Text(s.classAssign),
        ),
        ...work(data, studentId: widget.studentId),
      ],
    ];
  }
}
