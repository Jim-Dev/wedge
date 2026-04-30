import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/game/game_notifier.dart';

/// Displays the remaining incorrect attempts for the current stage.
class TapsRemainingWidget extends ConsumerWidget {
  const TapsRemainingWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remaining = ref.watch(gameNotifierProvider.select((s) => s.remainingAttempts));
    final theme = Theme.of(context);
    final isLow = remaining <= 1;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.fingerprint_outlined,
          size: 18,
          color: isLow ? theme.colorScheme.error : theme.colorScheme.onSurface.withOpacity(0.6),
        ),
        const SizedBox(width: 6),
        Text(
          '$remaining left',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isLow ? theme.colorScheme.error : null,
            fontWeight: isLow ? FontWeight.w600 : null,
          ),
        ),
      ],
    );
  }
}
