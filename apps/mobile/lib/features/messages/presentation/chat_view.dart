part of 'messages_page.dart';

class _ChatView extends StatefulWidget {
  const _ChatView({
    required this.teacher,
    required this.now,
    required this.back,
  });
  final bool teacher;
  final DateTime Function() now;
  final VoidCallback back;
  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final text = TextEditingController();
  final scroll = ScrollController();
  String? image;
  bool picking = false;
  // Replaced after each message, which clears the chosen image.
  Key pictureKey = UniqueKey();
  ChatCubit get cubit => context.read<ChatCubit>();
  AppLocalizations get s => AppLocalizations.of(context);
  AppColors get c => AppColors.of(context);

  @override
  void dispose() {
    text.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final value = text.text.trim();
    final picture = image;
    if (picking || value.isEmpty && picture == null) return;
    if (!await cubit.send(value, picture) || !mounted) return;
    // Show the sent message, also from among the older ones.
    if (scroll.hasClients) scroll.jumpTo(0);
    // Keep what was changed while the message was on its way.
    if (text.text.trim() == value) text.clear();
    if (picking || image != picture) return;
    setState(() {
      image = null;
      pictureKey = UniqueKey();
    });
  }

  Future<void> withdraw(Message message) async {
    final strings = s;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(strings.msgWithdrawTitle),
        content: Text(strings.msgWithdrawHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(strings.msgWithdraw),
          ),
        ],
      ),
    );
    if (sure == true && mounted) await cubit.withdraw(message);
  }

  @override
  Widget build(BuildContext context) => Polling(
    every: const Duration(seconds: 6),
    look: cubit.poll,
    child: BlocConsumer<ChatCubit, ChatState>(
      listener: (context, state) => _leave(context, state.failure),
      builder: (context, state) {
        final thread = state.thread;
        final name = thread == null
            ? s.msgTitle
            : _name(s, thread, widget.teacher);
        return Scaffold(
          body: SafeArea(
            minimum: const EdgeInsets.only(top: 44, bottom: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: LayoutBuilder(
                  builder: (context, box) => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: s.goBack,
                              onPressed: widget.back,
                              style: IconButton.styleFrom(
                                backgroundColor: c.soft,
                                fixedSize: const Size(48, 48),
                              ),
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Expanded(
                              child: Text(
                                name,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.body(15, 20, c.ink),
                              ),
                            ),
                            const SizedBox(width: 48),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 4,
                        child: state.busy
                            ? LinearProgressIndicator(semanticsLabel: s.waiting)
                            : null,
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: history(state, name),
                        ),
                      ),
                      if (thread != null)
                        ConstrainedBox(
                          // The messages stay visible above an open keyboard.
                          constraints: BoxConstraints(
                            maxHeight: box.maxHeight * .55,
                          ),
                          child: SingleChildScrollView(child: compose(state)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  /// Starts at the newest message. The heading scrolls away with the oldest.
  Widget history(ChatState state, String name) {
    final items = state.items;
    final thread = state.thread;
    return ListView(
      controller: scroll,
      reverse: true,
      // A short conversation starts at the top.
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      children: [
        if (state.failure case final failure?) ...[
          TextButton(onPressed: cubit.load, child: Text(s.retry)),
          Semantics(
            liveRegion: true,
            child: Text(
              failure == Failure.notFound
                  ? s.msgClosed
                  : failureText(s, failure),
              style: AppType.body(15, 21, Theme.of(context).colorScheme.error),
            ),
          ),
        ],
        for (var i = items.length - 1; i >= 0; i--) ...[
          KeyedSubtree(
            key: ValueKey(items[i].id),
            child: bubble(state, items[i], name),
          ),
          if (i == 0 || !DateUtils.isSameDay(items[i].at, items[i - 1].at))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                DateUtils.isSameDay(items[i].at, widget.now())
                    ? s.alertToday
                    : DateFormat('d MMMM y', 'tr').format(items[i].at),
                textAlign: TextAlign.center,
                style: AppType.body(14, 19, c.muted),
              ),
            ),
        ],
        if (state.more)
          TextButton(onPressed: cubit.older, child: Text(s.msgOlder))
        else if (thread != null) ...[
          const SizedBox(height: 8),
          if (items.isEmpty)
            Text(s.msgNone, style: AppType.body(16, 22, c.muted)),
          Text(
            [thread.subject, ?thread.email, s.msgPrivate].join(' · '),
            style: AppType.body(14, 20, c.muted, bold: false),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: InkMark(Mark.underline, c.accent, 126, 12),
          ),
          Semantics(
            header: true,
            child: Text(name, style: AppType.display(38, 44, c.ink)),
          ),
        ],
      ],
    );
  }

  Widget bubble(ChatState state, Message m, String name) {
    final ink = m.mine ? c.cardInk : c.ink;
    final soft = m.mine ? c.cardInk : c.muted;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 11, 4, 11),
      decoration: BoxDecoration(
        color: m.mine ? c.lavender : c.surface,
        borderRadius: BorderRadius.circular(20),
        border: m.mine ? null : Border.all(color: c.edge),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${m.mine ? s.msgYou : name} · '
                  '${DateFormat('HH.mm', 'tr').format(m.at)}',
                  style: AppType.body(15, 20, ink),
                ),
                if (m.withdrawn)
                  Text(
                    s.msgWithdrawn,
                    style: AppType.body(
                      15,
                      21,
                      soft,
                      bold: false,
                    ).copyWith(fontStyle: FontStyle.italic),
                  )
                else if (m.text.isNotEmpty)
                  SelectableText(
                    m.text,
                    style: AppType.body(15, 21, soft, bold: false),
                  ),
                if (m.hasImage)
                  if (state.pictures[m.id] case final data?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, right: 10),
                      child: Image.memory(
                        base64Decode(data),
                        cacheWidth: 720,
                        semanticLabel: s.msgPhoto,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => Text(s.classImageError),
                      ),
                    )
                  else
                    TextButton.icon(
                      onPressed: () => cubit.open(m),
                      style: TextButton.styleFrom(
                        foregroundColor: ink,
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(Icons.image_outlined),
                      label: Text(s.ddOpenImage),
                    ),
              ],
            ),
          ),
          if (m.mine && !m.withdrawn)
            IconButton(
              tooltip: s.msgWithdraw,
              onPressed: () => withdraw(m),
              icon: Icon(Icons.undo_rounded, size: 20, color: ink),
            )
          else
            const SizedBox(width: 10),
        ],
      ),
    );
  }

  Widget compose(ChatState state) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: text,
          minLines: 1,
          maxLines: 4,
          maxLength: 1000,
          style: AppType.body(15, 21, c.cardInk, bold: false),
          cursorColor: c.cardInk,
          decoration: InputDecoration(
            labelText: s.msgWrite,
            labelStyle: AppType.body(15, 20, c.cardInk),
            floatingLabelStyle: AppType.body(15, 20, c.cardInk),
            counterText: '',
            filled: true,
            fillColor: c.lavender,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: c.lavender),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: c.ink, width: 2),
            ),
            floatingLabelBehavior: FloatingLabelBehavior.never,
          ),
        ),
        const SizedBox(height: 6),
        PictureField(key: pictureKey, (value, busy) {
          image = value;
          picking = busy;
        }),
        const SizedBox(height: 6),
        AccountAction(s.msgSend, state.busy ? null : send),
      ],
    ),
  );
}
