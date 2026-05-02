import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wenge/main.dart';
import 'package:wenge/data/progress_provider.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('HomeScreen', () {
    late MockSharedPreferences mockPrefs;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      SharedPreferences.setMockInitialValues({});

      when(() => mockPrefs.getInt(any())).thenReturn(null);
      when(() => mockPrefs.getString(any())).thenReturn(null);
      when(() => mockPrefs.setInt(any(), any())).thenAnswer((_) async => true);
      when(() => mockPrefs.setString(any(), any())).thenAnswer((_) async => true);
    });

    testWidgets('displays app title', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('WENGE'), findsOneWidget);
    });

    testWidgets('displays play button', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('PLAY'), findsOneWidget);
    });

    testWidgets('navigates to stage select on play tap', (WidgetTester tester) async {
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

    testWidgets('displays theme toggle button', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.brightness_6), findsOneWidget);
    });
  });
}
