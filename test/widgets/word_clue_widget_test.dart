import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wenge/widgets/word_clue_widget.dart';
import 'package:wenge/models/game_mode.dart';

void main() {
  group('WordClueWidget', () {
    testWidgets('displays clue text', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordClueWidget(
              mode: GameMode.basic,
              clue: 'APPLE',
            ),
          ),
        ),
      );

      expect(find.text('APPLE'), findsOneWidget);
    });

    testWidgets('displays mode icon for basic', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordClueWidget(
              mode: GameMode.basic,
              clue: 'APPLE',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.spellcheck), findsOneWidget);
    });

    testWidgets('displays mode icon for synonym', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordClueWidget(
              mode: GameMode.synonym,
              clue: 'fruit',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.sync_alt), findsOneWidget);
    });

    testWidgets('displays mode icon for antonym', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordClueWidget(
              mode: GameMode.antonym,
              clue: 'sad',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.swap_horiz), findsOneWidget);
    });

    testWidgets('displays mode icon for definition', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordClueWidget(
              mode: GameMode.definition,
              clue: 'a red fruit',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
    });

    testWidgets('displays mode icon for concept', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordClueWidget(
              mode: GameMode.concept,
              clue: 'fruit',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
    });

    testWidgets('shows found state', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordClueWidget(
              mode: GameMode.basic,
              clue: 'APPLE',
              isFound: true,
            ),
          ),
        ),
      );

      expect(find.text('FOUND'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });
  });
}
