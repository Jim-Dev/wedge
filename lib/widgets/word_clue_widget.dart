import 'package:flutter/material.dart';
import 'package:wenge/models/game_mode.dart';

/// Displays the clue for the current word based on game mode.
class WordClueWidget extends StatelessWidget {
  final GameMode mode;
  final String clue;
  final bool isFound;

  const WordClueWidget({
    super.key,
    required this.mode,
    required this.clue,
    this.isFound = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isFound
            ? theme.colorScheme.primary.withOpacity(0.1)
            : theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isFound ? theme.colorScheme.primary : theme.dividerColor,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isFound)
            Icon(Icons.check_circle_outline, size: 16, color: theme.colorScheme.primary)
          else
            _modeIcon(mode, theme),
          const SizedBox(width: 8),
          Text(
            isFound ? 'FOUND' : clue,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: isFound ? theme.colorScheme.primary : null,
              decoration: isFound ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeIcon(GameMode mode, ThemeData theme) {
    final color = theme.colorScheme.onSurface.withOpacity(0.5);
    switch (mode) {
      case GameMode.basic:
        return Icon(Icons.spellcheck, size: 16, color: color);
      case GameMode.synonym:
        return Icon(Icons.sync_alt, size: 16, color: color);
      case GameMode.antonym:
        return Icon(Icons.swap_horiz, size: 16, color: color);
      case GameMode.definition:
        return Icon(Icons.menu_book_outlined, size: 16, color: color);
      case GameMode.concept:
        return Icon(Icons.lightbulb_outline, size: 16, color: color);
    }
  }
}
