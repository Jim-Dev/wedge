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
  });
}
