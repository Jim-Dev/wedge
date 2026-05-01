import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class WordGrid extends StatefulWidget {
  final List<List<String>> grid;
  final Function(String) onWordSwiped;
  final List<String> foundWords;
  final List<int> failedIndices;

  const WordGrid({
    super.key,
    required this.grid,
    required this.onWordSwiped,
    this.foundWords = const [],
    this.failedIndices = const [],
  });

  @override
  State<WordGrid> createState() => _WordGridState();
}

class _WordGridState extends State<WordGrid> {
  final List<int> _selectedIndices = [];
  final Set<int> _foundIndices = {};
  List<int> _lastSwipedIndices = [];
  Offset? _currentDragPos;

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
    setState(() {
      _currentDragPos = localPosition;
    });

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
      widget.onWordSwiped(wordBuilder.toString());
      setState(() {
        _selectedIndices.clear();
        _currentDragPos = null;
      });
    } else {
      setState(() {
        _currentDragPos = null;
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
                child: Stack(
                  children: [
                    Column(
                      children: List.generate(rowCount, (r) {
                        return Expanded(
                          child: Row(
                            children: List.generate(colCount, (c) {
                              final index = r * colCount + c;
                              final letter = widget.grid[r][c];
                              final isSelected = _selectedIndices.contains(index);
                              final isFound = _foundIndices.contains(index);
                              final isFailed = widget.failedIndices.contains(index);
                              return Expanded(
                                child: _GridTile(
                                  letter: letter,
                                  isSelected: isSelected,
                                  isFound: isFound,
                                  isFailed: isFailed,
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                    IgnorePointer(
                      child: CustomPaint(
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                        painter: _SwipePathPainter(
                          selectedIndices: List.from(_selectedIndices),
                          currentDragPos: _currentDragPos,
                          rowCount: rowCount,
                          colCount: colCount,
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ],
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
  final bool isFailed;

  const _GridTile({
    required this.letter,
    required this.isSelected,
    required this.isFound,
    this.isFailed = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double scale = isFailed ? 1.05 : isSelected ? 1.15 : (isFound ? 1.05 : 1.0);

    return AnimatedScale(
      scale: scale,
      duration: const Duration(milliseconds: 400),
      curve: Curves.elasticOut,
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isFailed
              ? Colors.redAccent.withValues(alpha: 0.15)
              : isSelected
                  ? theme.colorScheme.primary.withValues(alpha: 0.15)
                  : isFound
                      ? theme.colorScheme.primary.withValues(alpha: 0.1)
                      : theme.cardColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isFailed
                ? Colors.deepOrange
                : isSelected
                    ? theme.colorScheme.primary
                    : theme.dividerColor,
            width: (isSelected || isFailed) ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: Text(
              letter,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isFailed
                    ? Colors.deepOrange
                    : isSelected
                        ? theme.colorScheme.primary
                        : theme.textTheme.bodyLarge?.color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwipePathPainter extends CustomPainter {
  final List<int> selectedIndices;
  final Offset? currentDragPos;
  final int rowCount;
  final int colCount;
  final Color color;

  _SwipePathPainter({
    required this.selectedIndices,
    required this.currentDragPos,
    required this.rowCount,
    required this.colCount,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedIndices.isEmpty) return;

    final cellWidth = size.width / colCount;
    final cellHeight = size.height / rowCount;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();

    for (int i = 0; i < selectedIndices.length; i++) {
      final index = selectedIndices[i];
      final r = index ~/ colCount;
      final c = index % colCount;

      final cx = c * cellWidth + cellWidth / 2;
      final cy = r * cellHeight + cellHeight / 2;

      if (i == 0) {
        path.moveTo(cx, cy);
      } else {
        path.lineTo(cx, cy);
      }
    }

    if (currentDragPos != null) {
      path.lineTo(currentDragPos!.dx, currentDragPos!.dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SwipePathPainter oldDelegate) {
    return true;
  }
}
