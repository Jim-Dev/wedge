import 'package:flutter/material.dart';
import 'package:swipe_path_typer/swipe_path_typer.dart';

/// Widget displaying the wordwall grid with swipe-to-connect interaction.
class WordGrid extends StatelessWidget {
  final List<List<String>> grid;
  final Function(String) onWordSwiped;
  final List<String> foundWords;

  const WordGrid({
    super.key,
    required this.grid,
    required this.onWordSwiped,
    this.foundWords = const [],
  });

  @override
  Widget build(BuildContext context) {
    if (grid.isEmpty) return const SizedBox.shrink();

    final rowCount = grid.length;
    final colCount = grid.first.length;
    final tiles = grid.expand((row) => row).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      child: SwipePathTyper(
        tiles: tiles,
        columnCount: colCount,
        simpleTapMode: false,
        swipeTrailColor: Theme.of(context).colorScheme.primary,
        swipeTrailStrokeWidth: 3,
        onSwipeCompleted: (word) => onWordSwiped(word),
        onLetterSelected: (letter) {},
        tileBuilder: (context, letter, isSelected) {
          return _GridTile(
            letter: letter,
            isSelected: isSelected,
            foundWords: foundWords,
          );
        },
      ),
    );
  }
}

class _GridTile extends StatelessWidget {
  final String letter;
  final bool isSelected;
  final List<String> foundWords;

  const _GridTile({
    required this.letter,
    required this.isSelected,
    required this.foundWords,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFound = foundWords.contains(letter);

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isSelected
            ? theme.colorScheme.primary.withValues(alpha: 0.15)
            : isFound
                ? theme.colorScheme.primary.withValues(alpha: 0.1)
                : theme.cardColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.dividerColor,
          width: isSelected ? 2 : 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: isSelected
              ? theme.colorScheme.primary
              : theme.textTheme.bodyLarge?.color,
        ),
      ),
    );
  }
}
