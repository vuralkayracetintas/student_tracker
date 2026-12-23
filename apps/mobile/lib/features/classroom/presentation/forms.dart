part of 'classroom_page.dart';

Widget _input(
  String label,
  String initial,
  ValueChanged<String> onChange, {
  int lines = 1,
  int limit = 1000,
  bool numeric = false,
  Object? identity,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 8),
  child: TextFormField(
    key: ValueKey((label, identity)),
    initialValue: initial,
    maxLength: limit,
    maxLines: lines,
    keyboardType: numeric ? TextInputType.number : TextInputType.text,
    onChanged: onChange,
    decoration: InputDecoration(
      labelText: label,
      counterText: '',
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
);

class _GroupForm extends StatefulWidget {
  const _GroupForm(this.data, this.group);
  final Classroom data;
  final StudyGroup? group;
  @override
  State<_GroupForm> createState() => _GroupFormState();
}

class _GroupFormState extends State<_GroupForm> {
  late String name = widget.group?.info.name ?? '',
      subject = widget.group?.info.subject ?? '';
  late final members = <String>{...?widget.group?.members};
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final info = widget.group?.info;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _input(s.className, name, (v) => setState(() => name = v), limit: 120),
        _input(
          s.subject,
          subject,
          (v) => setState(() => subject = v),
          limit: 80,
        ),
        AccountSection('${s.classMembers} · ${members.length}'),
        if (info != null) Text(s.classSnapshot),
        if (widget.data.students.isEmpty) Text(s.ddNoStudent),
        for (final student in widget.data.students.values)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(student.fullName),
            subtitle: Text(student.subject),
            value: members.contains(student.id),
            onChanged: members.length >= 100 && !members.contains(student.id)
                ? null
                : (checked) => setState(() {
                    if (checked!) {
                      members.add(student.id);
                    } else {
                      members.remove(student.id);
                    }
                  }),
          ),
        FilledButton(
          onPressed:
              name.trim().isEmpty || subject.trim().isEmpty || members.isEmpty
              ? null
              : () => context.read<ClassroomBloc>().add(
                  SaveRecord(ClassroomAction.groups, {
                    'name': name,
                    'subject': subject,
                    'students': members.toList(),
                    if (info != null) 'version': info.version,
                  }, id: info?.id),
                ),
          child: Text(s.ddSave),
        ),
      ],
    );
  }
}

class _ContentForm extends StatefulWidget {
  const _ContentForm(
    this.data, {
    this.kind,
    this.studentId,
    this.source,
    this.group,
  });
  final Classroom data;
  final String? kind, studentId;
  final Source? source;
  final StudyGroup? group;
  @override
  State<_ContentForm> createState() => _ContentFormState();
}

class _ContentFormState extends State<_ContentForm> {
  late Source? source = widget.source;
  late String title = source?.title ?? '',
      text = source?.text ?? '',
      type = source?.type ?? 'questions';
  late String? student = widget.studentId;
  late GroupSummary? group = widget.group?.info;
  String url = '';
  String? image;
  bool picking = false, imageError = false;
  bool get assigning => widget.kind == null;
  DateTime due = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 1, hours: 18));

  Future<void> pick() async {
    setState(() => picking = true);
    try {
      final choice = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 60,
        requestFullMetadata: false,
      );
      if (choice == null) return;
      final data = await choice.readAsBytes();
      if (!mounted) return;
      imageError =
          data.length > 60000 ||
          data.length < 8 ||
          !(data[0] == 255 && data[1] == 216 ||
              data[0] == 137 && data[1] == 80);
      image = imageError ? null : base64Encode(data);
    } catch (_) {
      imageError = true;
      image = null;
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  void save() {
    final fields = <String, Object>{'title': title, 'text': text, 'type': type};
    if (assigning) {
      fields.addAll({
        if (group != null) ...{
          'groupId': group!.id,
          'groupVersion': group!.version,
        } else
          'studentId': student!,
        if (source != null) 'materialId': source!.id,
        'dueAt': due.toUtc().toIso8601String(),
      });
    } else {
      fields.addAll({
        'kind': widget.kind!,
        'url': url.trim(),
        'image': ?image,
        'studentId': ?student,
      });
    }
    context.read<ClassroomBloc>().add(
      SaveRecord(
        assigning ? ClassroomAction.assignments : ClassroomAction.materials,
        fields,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final data = widget.data;
    final target = group?.name ?? data.students[student]?.fullName;
    final valid =
        title.trim().isNotEmpty && !picking && (!assigning || target != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (assigning) ...[
          if (target != null)
            AccountTile(
              target,
              s.classTarget,
              Icons.check,
              AppColors.of(context).mint,
              () => setState(() {
                student = null;
                group = null;
              }),
            )
          else ...[
            AccountSection(s.classTarget),
            if (data.students.isEmpty) Text(s.ddNoStudent),
            for (final g in data.groups)
              ListTile(
                leading: const Icon(Icons.groups_outlined),
                title: Text(g.info.name),
                subtitle: Text(g.info.subject),
                onTap: () => setState(() => group = g.info),
              ),
            for (final item in data.students.values)
              ListTile(
                title: Text(item.fullName),
                subtitle: Text(item.subject),
                onTap: () => setState(() => student = item.id),
              ),
          ],
          if (data.sources.any((m) => m.studentId == null))
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(source?.title ?? s.classChoose),
              children: [
                if (source != null)
                  TextButton(
                    onPressed: () => setState(() => source = null),
                    child: Text(s.ddRemove),
                  ),
                for (final m in data.sources.where((m) => m.studentId == null))
                  ListTile(
                    title: Text(m.title),
                    subtitle: Text(
                      m.kind == 'template' ? s.classTemplates : s.classLibrary,
                    ),
                    onTap: () => setState(() {
                      source = m;
                      if (m.kind == 'template' || title.isEmpty) {
                        title = m.title;
                        text = m.text;
                        type = m.type;
                      }
                    }),
                  ),
              ],
            ),
        ],
        _input(
          s.classTitle,
          title,
          (v) => setState(() => title = v),
          limit: 120,
          identity: source?.id,
        ),
        _input(
          s.classText,
          text,
          (v) => text = v,
          lines: 3,
          identity: source?.id,
        ),
        if (assigning || widget.kind == 'template') ...[
          AccountSection(s.classType),
          Wrap(
            spacing: 6,
            children: [
              for (final item in workTypes(s).entries)
                ChoiceChip(
                  label: Text(item.value),
                  selected: item.key == type,
                  onSelected: (_) => setState(() => type = item.key),
                ),
            ],
          ),
        ],
        if (assigning) ...[
          AccountSection(s.classDue),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: due,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2099, 12, 31),
                  );
                  if (mounted && d != null) {
                    setState(
                      () => due = DateTime(
                        d.year,
                        d.month,
                        d.day,
                        due.hour,
                        due.minute,
                      ),
                    );
                  }
                },
                child: Text(DateFormat.yMMMd('tr').format(due)),
              ),
              OutlinedButton(
                onPressed: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(due),
                  );
                  if (mounted && time != null) {
                    setState(
                      () => due = DateTime(
                        due.year,
                        due.month,
                        due.day,
                        time.hour,
                        time.minute,
                      ),
                    );
                  }
                },
                child: Text(TimeOfDay.fromDateTime(due).format(context)),
              ),
            ],
          ),
        ] else ...[
          _input(s.classUrl, url, (v) => url = v),
          OutlinedButton(
            onPressed: picking ? null : pick,
            child: Text(s.ddImage),
          ),
          if (imageError) Text(s.classImageError),
          if (image != null) ...[
            Image.memory(
              base64Decode(image!),
              height: 110,
              errorBuilder: (_, _, _) => Text(s.classImageError),
            ),
            TextButton(
              onPressed: () => setState(() => image = null),
              child: Text(s.ddRemove),
            ),
          ],
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: valid ? save : null,
          child: Text(assigning ? s.classAssign : s.ddSave),
        ),
      ],
    );
  }
}

class _ReviewForm extends StatefulWidget {
  const _ReviewForm(this.data, this.assignment, this.recipient);
  final Classroom data;
  final Assignment assignment;
  final Recipient recipient;
  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  late final row = widget.recipient;
  late final latest = row.history.firstOrNull;
  late String correct = latest?.correct?.toString() ?? '',
      wrong = latest?.wrong?.toString() ?? '',
      blank = latest?.blank?.toString() ?? '',
      feedback = latest?.feedback ?? '';
  bool invalid = false;
  void submit(WorkStatus status) {
    final grading = status != WorkStatus.submitted;
    if (grading &&
        [correct, wrong, blank].any(
          (v) =>
              v.isNotEmpty &&
              (!RegExp(r'^\d+$').hasMatch(v) || int.parse(v) > 100000),
        )) {
      setState(() => invalid = true);
      return;
    }
    context.read<ClassroomBloc>().add(
      SaveRecord(ClassroomAction.recipients, {
        'status': status.name,
        'version': row.version,
        if (grading) ...{
          'feedback': feedback,
          'correct': ?int.tryParse(correct),
          'wrong': ?int.tryParse(wrong),
          'blank': ?int.tryParse(blank),
        },
      }, id: row.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context), a = widget.assignment;
    final c = AppColors.of(context);
    final material = widget.data.sources
        .where((m) => m.id == a.sourceId)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountTile(
          widget.data.students[row.studentId]!.fullName,
          [
            a.title,
            workTypes(s)[a.type]!,
            workDate(a.due),
            workStatus(s, row.status),
            if (row.late) s.classLate,
          ].join(' · '),
          Icons.assignment_outlined,
          c.lavender,
          null,
        ),
        if (a.text.isNotEmpty) Text(a.text),
        if (material != null) ...[
          Text(material.title),
          if (material.url.isNotEmpty) SelectableText(material.url),
          if (material.hasImage) ...[
            TextButton(
              onPressed: () =>
                  context.read<ClassroomBloc>().add(LoadImage(material.id)),
              child: Text(s.ddOpenImage),
            ),
            if (context.watch<ClassroomBloc>().state
                case ClassroomState(image: final image?, imageId: final id)
                when id == material.id)
              Image.memory(
                base64Decode(image),
                cacheWidth: 720,
                errorBuilder: (_, _, _) => Text(s.classImageError),
              ),
          ],
        ],
        const SizedBox(height: 14),
        if (row.status == WorkStatus.assigned ||
            row.status == WorkStatus.revise)
          FilledButton(
            onPressed: () => submit(WorkStatus.submitted),
            child: Text(s.classHandIn),
          )
        else ...[
          _input(
            s.classCorrect,
            correct,
            (v) => correct = v,
            numeric: true,
            limit: 6,
          ),
          _input(
            s.classWrong,
            wrong,
            (v) => wrong = v,
            numeric: true,
            limit: 6,
          ),
          _input(
            s.classBlank,
            blank,
            (v) => blank = v,
            numeric: true,
            limit: 6,
          ),
          _input(s.classFeedback, feedback, (v) => feedback = v, lines: 3),
          if (invalid) Text(s.classInvalid),
          OutlinedButton(
            onPressed: () => submit(WorkStatus.revise),
            child: Text(s.classReturn),
          ),
          FilledButton(
            onPressed: () => submit(WorkStatus.completed),
            child: Text(s.classConfirm),
          ),
        ],
        if (row.history.isNotEmpty) AccountSection(s.classHistory),
        for (final e in row.history) ...[
          AccountTile(
            workStatus(s, e.status),
            workEntrySummary(s, e),
            Icons.history,
            c.mint,
            null,
            compact: true,
          ),
          if (e.hasImage) ...[
            TextButton.icon(
              onPressed: () => context.read<ClassroomBloc>().add(
                LoadImage(row.id, version: e.version),
              ),
              icon: const Icon(Icons.image_outlined),
              label: Text(s.ddOpenImage),
            ),
            if (context.watch<ClassroomBloc>().state
                case ClassroomState(
                  image: final image?,
                  imageId: final id,
                  imageVersion: final version,
                )
                when id == row.id && version == e.version)
              Image.memory(
                base64Decode(image),
                cacheWidth: 720,
                errorBuilder: (_, _, _) => Text(s.classImageError),
              ),
          ],
        ],
      ],
    );
  }
}
