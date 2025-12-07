import 'package:flutter/material.dart';

class TimerControls extends StatelessWidget {
  const TimerControls({
    Key? key,
    required this.isRunning,
    required this.onStart,
    required this.onPause,
    required this.onReset,
  }) : super(key: key);

  final bool isRunning;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        FilledButton.icon(
          onPressed: isRunning ? null : onStart,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start'),
        ),
        FilledButton.icon(
          onPressed: isRunning ? onPause : null,
          icon: const Icon(Icons.pause),
          label: const Text('Pause'),
        ),
        FilledButton.icon(
          onPressed: onReset,
          icon: const Icon(Icons.refresh),
          label: const Text('Reset'),
        ),
      ],
    );
  }
}
