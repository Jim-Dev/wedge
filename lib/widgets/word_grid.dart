import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class WordGrid extends StatefulWidget {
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
  State<WordGrid> createState() => _WordGridState();
}

class _WordGridState extends State<WordGrid> {
  final List<int> _selectedIndices = [];
  final Set<int> _foundIndices = {};
  List<int> _lastSwipedIndices = [];

  @override
  void didUpdateWidget(WordGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.grid != oldWidget.grid) {
      _foundIndices.clear();
      _lastSwipedIndices.clear();
    } else if (widget.foundWords.length > oldWidget.foundWords.length) {
      _foundIndices.addAll(_lastSwipedIndices);
    }
  }

  void _handlePan(Offset localPosition, double width, double height, int rowCount, int colCount) {
    if (localPosition.dx < 0 || localPosition.dx >= width || localPosition.dy < 0 || localPosition.dy >= height) {
      return;
    }

    final cellWidth = width / colCount;
    final cellHeight = height / rowCount;

    final col = (localPosition.dx / cellWidth).floor();
    final row = (localPosition.dy / cellHeight).floor();

    // Calculate local position within the cell
    final cellLocalX = localPosition.dx % cellWidth;
    final cellLocalY = localPosition.dy % cellHeight;

    // Define a 25% dead zone around the edges to make diagonal swiping much easier
    final horizontalMargin = cellWidth * 0.25;
    final verticalMargin = cellHeight * 0.25;

    if (cellLocalX < horizontalMargin || cellLocalX > cellWidth - horizontalMargin ||
        cellLocalY < verticalMargin || cellLocalY > cellHeight - verticalMargin) {
      return; // Ignore touches in the dead zone
    }

    if (row >= 0 && row < rowCount && col >= 0 && col < colCount) {
      final index = row * colCount + col;
      if (!_selectedIndices.contains(index)) {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedIndices.add(index);
        });
      }
    }
  }

  void _handlePanEnd() {
    if (_selectedIndices.isNotEmpty) {
      final wordBuilder = StringBuffer();
      final colCount = widget.grid.first.length;
      for (final index in _selectedIndices) {
        final r = index ~/ colCount;
        final c = index % colCount;
        wordBuilder.write(widget.grid[r][c]);
      }
      _lastSwipedIndices = List.from(_selectedIndices);
      widget.onWordSwiped(wordBuilder.toString());
      setState(() {
        _selectedIndices.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.grid.isEmpty) return const SizedBox.shrink();

    final rowCount = widget.grid.length;
    final colCount = widget.grid.first.length;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: AspectRatio(
          aspectRatio: colCount / rowCount,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  _selectedIndices.clear();
                  _handlePan(details.localPosition, constraints.maxWidth, constraints.maxHeight, rowCount, colCount);
                },
                onPanUpdate: (details) {
                  _handlePan(details.localPosition, constraints.maxWidth, constraints.maxHeight, rowCount, colCount);
                },
                onPanEnd: (_) => _handlePanEnd(),
                child: Column(
                  children: List.generate(rowCount, (r) {
                    return Expanded(
                      child: Row(
                        children: List.generate(colCount, (c) {
                          final index = r * colCount + c;
                          final letter = widget.grid[r][c];
                          final isSelected = _selectedIndices.contains(index);
                          final isFound = _foundIndices.contains(index);
                          return Expanded(
                            child: _GridTile(
                              letter: letter,
                              isSelected: isSelected,
                              isFound: isFound,
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GridTile extends StatelessWidget {
  final String letter;
  final bool isSelected;
  final bool isFound;

  const _GridTile({
    required this.letter,
    required this.isSelected,
    required this.isFound,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isSelected
            ? theme.colorScheme.primary.withValues(alpha: 0.15)
            : isFound
                ? theme.colorScheme.primary.withValues(alpha: 0.1)
                : theme.cardColor,
        borderRadius: BorderRadius.circular(8),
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
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isSelected
              ? theme.colorScheme.primary
              : theme.textTheme.bodyLarge?.color,
        ),
      ),
    );
  }
}
