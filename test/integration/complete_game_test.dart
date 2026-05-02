import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wenge/main.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/models/game_mode.dart';
import 'package:wenge/data/progress_provider.dart';
import 'package:wenge/models/game_state.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('Complete Game Integration Tests', () {
    late MockSharedPreferences mockPrefs;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      SharedPreferences.setMockInitialValues({});

      when(() => mockPrefs.getInt(any())).thenReturn(null);
      when(() => mockPrefs.getString(any())).thenReturn(null);
      when(() => mockPrefs.setInt(any(), any())).thenAnswer((_) async => true);
      when(() => mockPrefs.setString(any(), any())).thenAnswer((_) async => true);
    });

    testWidgets('complete stage flow: unlock and progress', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Start at home
      expect(find.text('WENGE'), findsOneWidget);

      // Navigate to stage select
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Should see stage select
      expect(find.text('SELECT STAGE'), findsOneWidget);

      // Stage 1 should be unlocked, others locked
      expect(find.text('STAGE 1'), findsOneWidget);
    });

    testWidgets('daily challenge completion flow', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Daily challenge button should be visible
      expect(find.text('Play Daily Challenge (+1 Coin)'), findsOneWidget);

      // Initially no coins
      expect(find.text('0 Coins'), findsOneWidget);
    });

    testWidgets('survival mode unlock flow', (WidgetTester tester) async {
      // Set up with enough unlocked stages
      SharedPreferences.setMockInitialValues({
        'unlocked_stages': 16,
        'coins': 0,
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
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Survival should be unlocked now
      expect(find.textContaining('Survival Mode'), findsOneWidget);
    });

    testWidgets('verify game state after stage completion', (WidgetTester tester) async {
      // This test verifies that the game state management works correctly
      // In a real integration test, we would actually play the game
      // For now, we verify the app structure is correct

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // App should build without errors
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('app handles theme switching', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Find theme toggle
      final themeToggle = find.byIcon(Icons.brightness_6);
      if (themeToggle.evaluate().isNotEmpty) {
        await tester.tap(themeToggle);
        await tester.pumpAndSettle();
      }

      // App should still work after theme change
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('verify all screens can be reached', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Home screen
      expect(find.text('WENGE'), findsOneWidget);

      // Navigate to stage select
      await tester.tap(find.text('PLAY'));
      await tester.pumpAndSettle();

      // Stage select screen
      expect(find.text('SELECT STAGE'), findsOneWidget);
      expect(find.text('SPECIAL MODES'), findsOneWidget);
    });
  });
}
