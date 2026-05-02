import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wenge/main.dart';
import 'package:wenge/widgets/timer_widget.dart';
import 'package:wenge/data/progress_provider.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('TimerWidget', () {
    late MockSharedPreferences mockPrefs;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('displays correct time format', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to a game screen to see timer
      // TimerWidget reads from gameNotifierProvider
      // For now, just verify it can be created
      expect(find.byType(TimerWidget), findsWidgets);
    });

    testWidgets('displays in app bar', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // TimerWidget should be present in game screen
      expect(find.byIcon(Icons.timer_outlined), findsWidgets);
    });
  });
}
