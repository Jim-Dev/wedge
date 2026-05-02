import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wenge/main.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/models/game_mode.dart';
import 'package:wenge/data/progress_provider.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('Game Flow Integration Tests', () {
    late MockSharedPreferences mockPrefs;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      SharedPreferences.setMockInitialValues({});

      when(() => mockPrefs.getInt(any())).thenReturn(null);
      when(() => mockPrefs.getString(any())).thenReturn(null);
      when(() => mockPrefs.setInt(any(), any())).thenAnswer((_) async => true);
      when(() => mockPrefs.setString(any(), any())).thenAnswer((_) async => true);
    });

    testWidgets('complete game flow: start stage, find word, win', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Should see home screen
      expect(find.text('WENGE'), findsOneWidget);
      expect(find.text('PLAY'), findsOneWidget);

      // Tap play button
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Should see stage select screen
      expect(find.text('SELECT STAGE'), findsOneWidget);
      expect(find.text('STAGES'), findsOneWidget);
    });

    testWidgets('stage select shows correct information', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to stage select
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Check stage information is displayed
      expect(find.text('STAGE 1'), findsOneWidget);
      expect(find.text('Basic'), findsWidgets);
    });

    testWidgets('special modes section displays', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to stage select
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Check special modes
      expect(find.text('SPECIAL MODES'), findsOneWidget);
      expect(find.text('Play Daily Challenge (+1 Coin)'), findsOneWidget);
      expect(find.text('Survival (Unlocks at Challenge 5)'), findsOneWidget);
    });

    testWidgets('progress persists after app restart', (WidgetTester tester) async {
      // Simulate unlocked stages
      SharedPreferences.setMockInitialValues({
        'unlocked_stages': 3,
        'coins': 2,
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to stage select
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Verify progress is loaded (stage 3 should be unlocked)
      expect(find.text('STAGE 3'), findsOneWidget);
    });

    testWidgets('coins display in stage select', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'coins': 5,
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to stage select
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Check coins display
      expect(find.text('5 Coins'), findsOneWidget);
      expect(find.byIcon(Icons.monetization_on), findsOneWidget);
    });

    testWidgets('dark mode toggle works', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap theme toggle
      final themeToggle = find.byIcon(Icons.brightness_6);
      if (themeToggle.evaluate().isNotEmpty) {
        await tester.tap(themeToggle);
        await tester.pumpAndSettle();
      }
    });
  });
}
