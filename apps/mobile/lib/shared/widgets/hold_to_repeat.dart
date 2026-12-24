import 'dart:async';

import 'package:flutter/widgets.dart';

/// Repeats [onStep] while [child], a button that does it once when tapped, is
/// held. [label] is for screen readers, not a tooltip: a tooltip's own long
/// press would win.
class HoldToRepeat extends StatefulWidget {
  const HoldToRepeat({
    super.key,
    required this.label,
    required this.onStep,
    required this.child,
  });

  final String label;
  final VoidCallback onStep;
  final Widget child;

  @override
  State<HoldToRepeat> createState() => _HoldToRepeatState();
}

class _HoldToRepeatState extends State<HoldToRepeat> {
  Timer? _timer;

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPressStart: (_) => _timer = Timer.periodic(
      const Duration(milliseconds: 150),
      (_) => widget.onStep(),
    ),
    onLongPressEnd: (_) => _stop(),
    onLongPressCancel: _stop,
    child: Semantics(label: widget.label, child: widget.child),
  );
}
