import "dart:async";
import "dart:math";

import "package:flutter/material.dart";

/// Linear countdown using wall clock against [endAtMs].
class QuestionTimerBar extends StatefulWidget {
  const QuestionTimerBar({
    super.key,
    required this.endAtMs,
    required this.totalSeconds,
  });

  final int endAtMs;
  final int totalSeconds;

  @override
  State<QuestionTimerBar> createState() => _QuestionTimerBarState();
}

class _QuestionTimerBarState extends State<QuestionTimerBar> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final totalMs = max(1, widget.totalSeconds * 1000);
    final leftMs = max(0, widget.endAtMs - now);
    final ratio = (leftMs / totalMs).clamp(0.0, 1.0);
    final leftSec = (leftMs / 1000).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio.toDouble(),
            minHeight: 12,
            backgroundColor: Colors.white24,
            color: leftSec <= 5 ? Colors.orangeAccent : Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "$leftSec s",
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
