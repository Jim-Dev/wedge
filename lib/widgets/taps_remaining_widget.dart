import 'package:flutter/material.dart';

/// Displays the remaining incorrect attempts for the current stage.
class TapsRemainingWidget extends StatelessWidget {
  final int remaining;

  const TapsRemainingWidget({super.key, required this.remaining});

  @override
  Widget build(BuildContext context) {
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
