import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Looks for news while the app is on screen. There is no push service.
class Polling extends StatefulWidget {
  const Polling({
    super.key,
    required this.every,
    required this.look,
    required this.child,
  });
  final Duration every;
  final VoidCallback look;
  final Widget child;
  @override
  State<Polling> createState() => _PollingState();
}

class _PollingState extends State<Polling> {
  late final AppLifecycleListener listener;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    listener = AppLifecycleListener(
      onHide: () => timer?.cancel(),
      onShow: () {
        widget.look();
        start();
      },
    );
    start();
  }

  void start() {
    timer?.cancel();
    timer = Timer.periodic(widget.every, (_) => widget.look());
  }

  @override
  void dispose() {
    timer?.cancel();
    listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
