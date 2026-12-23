part of 'learning_page.dart';

extension _HomeworkViews on _LearningPageState {
  Widget workTile(Homework h) => AccountTile(
    h.title,
    [
      workDate(h.due),
      workStatus(s, h.status),
      if (h.late) s.classLate,
    ].join(' · '),
    h.status == WorkStatus.completed
        ? Icons.check_rounded
        : Icons.assignment_outlined,
    h.late
        ? c.pink
        : h.status == WorkStatus.completed
        ? c.mint
        : c.sun,
    () => openWork(h),
  );

  List<Widget> homework(LearnerBoard board) {
    final groups = {
      s.learnOpen: board.openHomework,
      s.classSubmitted: board.homework
          .where((h) => h.status == WorkStatus.submitted)
          .toList(),
      s.classDone: board.homework.reversed
          .where((h) => h.status == WorkStatus.completed)
          .toList(),
    };
    return [
      if (board.homework.isEmpty) Text(s.learnNoWork),
      for (final group in groups.entries)
        if (group.value.isNotEmpty) ...[
          AccountSection(group.key),
          for (final h in group.value) workTile(h),
        ],
    ];
  }

  Widget picture(LearningState state, PictureRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextButton.icon(
        onPressed: () => bloc.add(LoadPicture(ref)),
        icon: const Icon(Icons.image_outlined),
        label: Text(s.ddOpenImage),
      ),
      if (state.picture case final data? when state.pictureRef == ref)
        Image.memory(
          base64Decode(data),
          cacheWidth: 720,
          errorBuilder: (_, _, _) => Text(s.classImageError),
        ),
    ],
  );

  List<Widget> work(LearningState state, LearnerBoard board) {
    final h = board.homework.where((h) => h.id == workId).firstOrNull;
    if (h == null) return const [];
    final resource = h.resource;
    return [
      AccountTile(
        h.title,
        [
          workTypes(s)[h.type] ?? h.type,
          workDate(h.due),
          workStatus(s, h.status),
          if (h.late) s.classLate,
        ].join(' · '),
        Icons.assignment_outlined,
        h.late ? c.pink : c.lavender,
        null,
      ),
      if (h.text.isNotEmpty) SelectableText(h.text),
      if (resource != null) ...[
        AccountSection(s.learnResource),
        Text(resource.title, style: AppType.body(16, 22, c.ink)),
        // A template already copied its text into the homework.
        if (resource.text.isNotEmpty && resource.text != h.text)
          SelectableText(resource.text),
        if (resource.url.isNotEmpty) SelectableText(resource.url),
        if (resource.hasImage)
          picture(state, (of: PictureOf.homework, id: h.id, version: null)),
      ],
      if (widget.student && h.open)
        AccountTile(
          s.focus,
          s.focusOnWork(board.practice.minutesFor(h.id)),
          Icons.timer_outlined,
          c.sun,
          () => focusOn(h),
        ),
      if (widget.student && h.open)
        _HandInForm(h, key: ValueKey((h.id, h.version))),
      if (h.history.isNotEmpty) AccountSection(s.classHistory),
      for (final e in h.history) ...[
        AccountTile(
          workStatus(s, e.status),
          workEntrySummary(s, e),
          Icons.history,
          c.mint,
          null,
          compact: true,
        ),
        if (e.hasImage)
          picture(state, (
            of: PictureOf.homework,
            id: h.id,
            version: e.version,
          )),
      ],
    ];
  }
}

class _HandInForm extends StatefulWidget {
  const _HandInForm(this.homework, {super.key});
  final Homework homework;
  @override
  State<_HandInForm> createState() => _HandInFormState();
}

class _HandInFormState extends State<_HandInForm> {
  String text = '';
  String? image;
  bool picking = false;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final again = widget.homework.status == WorkStatus.revise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountSection(again ? s.learnHandInAgain : s.learnHandIn),
        Text(s.learnHandInInfo),
        const SizedBox(height: 12),
        TextFormField(
          onChanged: (v) => text = v,
          maxLines: 4,
          maxLength: 1000,
          decoration: InputDecoration(
            labelText: s.learnHandInNote,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        _PictureField((value, busy) {
          image = value;
          picking = busy;
        }),
        const SizedBox(height: 12),
        AccountAction(again ? s.learnHandInAgain : s.learnHandIn, () {
          if (picking) return;
          context.read<LearningBloc>().add(
            SaveLearning(LearningAction.handIn, {
              'version': widget.homework.version,
              'text': text.trim(),
              'image': ?image,
            }, id: widget.homework.id),
          );
        }),
      ],
    );
  }
}

/// Picks one small JPEG or PNG and reports it with its picking state.
class _PictureField extends StatefulWidget {
  const _PictureField(this.onChanged);
  final void Function(String? image, bool picking) onChanged;
  @override
  State<_PictureField> createState() => _PictureFieldState();
}

class _PictureFieldState extends State<_PictureField> {
  String? image;
  bool picking = false, imageError = false;

  Future<void> pick() async {
    setState(() => picking = true);
    widget.onChanged(image, true);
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
      final known =
          data.length > 8 &&
          (data[0] == 255 && data[1] == 216 || data[0] == 137 && data[1] == 80);
      imageError = data.length > 60000 || !known;
      image = imageError ? null : base64Encode(data);
    } catch (_) {
      imageError = true;
      image = null;
    } finally {
      if (mounted) {
        setState(() => picking = false);
        widget.onChanged(image, false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: picking ? null : pick,
          icon: const Icon(Icons.image_outlined),
          label: Text(s.ddImage),
        ),
        if (imageError) Text(s.classImageError),
        if (image != null) ...[
          Image.memory(
            base64Decode(image!),
            height: 110,
            errorBuilder: (_, _, _) => Text(s.classImageError),
          ),
          TextButton(
            onPressed: () {
              setState(() => image = null);
              widget.onChanged(null, false);
            },
            child: Text(s.ddRemove),
          ),
        ],
      ],
    );
  }
}
