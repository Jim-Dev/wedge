import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wenge/main.dart';
import 'package:wenge/data/progress_provider.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('StageSelectScreen', () {
    late MockSharedPreferences mockPrefs;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      SharedPreferences.setMockInitialValues({});

      when(() => mockPrefs.getInt(any())).thenReturn(null);
      when(() => mockPrefs.getString(any())).thenReturn(null);
      when(() => mockPrefs.setInt(any(), any())).thenAnswer((_) async => true);
      when(() => mockPrefs.setString(any(), any())).thenAnswer((_) async => true);
    });

    testWidgets('displays stage select title', (WidgetTester tester) async {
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

      expect(find.text('SELECT STAGE'), findsOneWidget);
    });

    testWidgets('displays stages section', (WidgetTester tester) async {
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

      expect(find.text('STAGES'), findsOneWidget);
    });

    testWidgets('displays special modes section', (WidgetTester tester) async {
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

      expect(find.text('SPECIAL MODES'), findsOneWidget);
    });

    testWidgets('displays daily challenge button', (WidgetTester tester) async {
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

      expect(find.text('Play Daily Challenge (+1 Coin)'), findsOneWidget);
    });

    testWidgets('displays coins counter', (WidgetTester tester) async {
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

      expect(find.byIcon(Icons.monetization_on), findsOneWidget);
      expect(find.text('0 Coins'), findsOneWidget);
    });

    testWidgets('locked stages show lock icon', (WidgetTester tester) async {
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

      // Stage 2+ should be locked initially
      expect(find.byIcon(Icons.lock_outline), findsWidgets);
    });

    testWidgets('unlocked stages show chevron icon', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'unlocked_stages': 5,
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

      // First 5 stages should be unlocked
      expect(find.byIcon(Icons.chevron_right), findsWidgets);
    });
  });
}
