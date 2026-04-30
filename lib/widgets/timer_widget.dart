import 'package:flutter/material.dart';

/// Displays the remaining time for the current stage.
class TimerWidget extends StatelessWidget {
  final int remainingSeconds;

  const TimerWidget({super.key, required this.remainingSeconds});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    final timeStr = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final isLow = remainingSeconds <= 30;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.timer_outlined,
          size: 18,
          color: isLow ? theme.colorScheme.error : theme.colorScheme.onSurface.withOpacity(0.6),
        ),
        const SizedBox(width: 6),
        Text(
          timeStr,
          style: theme.textTheme.titleMedium?.copyWith(
            color: isLow ? theme.colorScheme.error : null,
            fontWeight: isLow ? FontWeight.w700 : null,
          ),
        ),
      ],
    );
  }
}
