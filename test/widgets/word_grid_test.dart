import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wenge/widgets/word_grid.dart';

void main() {
  group('WordGrid', () {
    testWidgets('creates without errors', (WidgetTester tester) async {
      final grid = [
        ['A', 'B', 'C'],
        ['D', 'E', 'F'],
        ['G', 'H', 'I'],
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordGrid(
              grid: grid,
              onWordSwiped: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(WordGrid), findsOneWidget);
    });

    testWidgets('displays correct number of tiles', (WidgetTester tester) async {
      final grid = [
        ['A', 'B'],
        ['C', 'D'],
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordGrid(
              grid: grid,
              onWordSwiped: (_) {},
            ),
          ),
        ),
      );

      // 4 letters + other widgets
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
    });

    testWidgets('handles empty grid', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordGrid(
              grid: const [],
              onWordSwiped: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('selects letters on pan and triggers onWordSwiped', (WidgetTester tester) async {
      String swipedWord = '';
      final grid = [
        ['A', 'B', 'C'],
        ['D', 'E', 'F'],
        ['G', 'H', 'I'],
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                height: 300,
                child: WordGrid(
                  grid: grid,
                  onWordSwiped: (word) {
                    swipedWord = word;
                  },
                ),
              ),
            ),
          ),
        ),
      );

      // Give WordGrid time to layout
      await tester.pumpAndSettle();

      // In a 300x300 container with a 3x3 grid, and padding 16 around the grid container.
      // The LayoutBuilder area will be (300 - 32) x (300 - 32) = 268 x 268.
      // Each cell is 268/3 = 89.3 x 89.3.
      // Top-left is at offset (16, 16) within the container.
      // Center of (0,0) is roughly (16 + 44, 16 + 44) = (60, 60) relative to WordGrid top-left.
      // Center of (0,1) is roughly (16 + 89 + 44, 16 + 44) = (149, 60).
      // Center of (1,1) is roughly (149, 149).

      final wordGridFinder = find.byType(WordGrid);
      final topLeft = tester.getTopLeft(wordGridFinder);

      // Start gesture on 'A' (row 0, col 0)
      final gesture = await tester.startGesture(topLeft + const Offset(60, 60));
      await tester.pump();
      
      // Initially, 'A' should be selected (we can't easily query internal state, but we can verify it doesn't crash)
      
      // Move to 'B' (row 0, col 1)
      await gesture.moveTo(topLeft + const Offset(150, 60));
      await tester.pump();

      // Move to 'E' (row 1, col 1)
      await gesture.moveTo(topLeft + const Offset(150, 150));
      await tester.pump();

      // Lift finger
      await gesture.up();
      await tester.pump();

      expect(swipedWord, 'ABE');
    });
  });
}
