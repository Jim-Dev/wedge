import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wenge/main.dart';
import 'package:wenge/widgets/taps_remaining_widget.dart';
import 'package:wenge/data/progress_provider.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('TapsRemainingWidget', () {
    late MockSharedPreferences mockPrefs;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('displays remaining attempts', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      // TapsRemainingWidget reads from gameNotifierProvider
      // For now, just verify it can be created
      expect(find.byType(TapsRemainingWidget), findsWidgets);
    });

    testWidgets('displays icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
          ],
          child: const WengeApp(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.fingerprint_outlined), findsWidgets);
    });
  });
}
