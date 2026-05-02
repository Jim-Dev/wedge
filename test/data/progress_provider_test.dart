import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wenge/data/progress_provider.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('ProgressNotifier', () {
    late ProviderContainer container;
    late MockSharedPreferences mockPrefs;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      SharedPreferences.setMockInitialValues({});

      when(() => mockPrefs.getInt(any())).thenReturn(null);
      when(() => mockPrefs.getString(any())).thenReturn(null);
      when(() => mockPrefs.setInt(any(), any())).thenAnswer((_) async => true);
      when(() => mockPrefs.setString(any(), any())).thenAnswer((_) async => true);
    });

    tearDown(() {
      container.dispose();
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(mockPrefs),
        ],
      );
    }

    test('initial state has default values', () {
      container = createContainer();
      final progress = container.read(progressProvider);

      expect(progress.unlockedStages, 1);
      expect(progress.coins, 0);
      expect(progress.survivalHighScore, 0);
      expect(progress.lastDailyChallengeDate, isNull);
      expect(progress.languageCode, 'en');
    });

    test('loads saved progress from SharedPreferences', () {
      SharedPreferences.setMockInitialValues({
        'unlocked_stages': 5,
        'coins': 10,
        'survival_highscore': 15,
        'language_code': 'es',
      });

      container = createContainer();
      final progress = container.read(progressProvider);

      expect(progress.unlockedStages, 5);
      expect(progress.coins, 10);
      expect(progress.languageCode, 'es');
    });

    test('unlockNextStage unlocks next stage', () {
      SharedPreferences.setMockInitialValues({
        'unlocked_stages': 3,
      });

      container = createContainer();
      final notifier = container.read(progressProvider.notifier);

      notifier.unlockNextStage(3);

      final progress = container.read(progressProvider);
      expect(progress.unlockedStages, 4);
      verify(() => mockPrefs.setInt('unlocked_stages', 4)).called(1);
    });

    test('unlockNextStage does not unlock if already unlocked', () {
      SharedPreferences.setMockInitialValues({
        'unlocked_stages': 5,
      });

      container = createContainer();
      final notifier = container.read(progressProvider.notifier);

      notifier.unlockNextStage(3);

      final progress = container.read(progressProvider);
      expect(progress.unlockedStages, 5);
    });

    test('addCoin increases coins by 1', () {
      container = createContainer();
      final notifier = container.read(progressProvider.notifier);

      notifier.addCoin();

      final progress = container.read(progressProvider);
      expect(progress.coins, 1);
      verify(() => mockPrefs.setInt('coins', 1)).called(1);
    });

    test('updateSurvivalHighScore updates when higher', () {
      container = createContainer();
      final notifier = container.read(progressProvider.notifier);

      notifier.updateSurvivalHighScore(20);

      final progress = container.read(progressProvider);
      expect(progress.survivalHighScore, 20);
      verify(() => mockPrefs.setInt('survival_highscore', 20)).called(1);
    });

    test('updateSurvivalHighScore does not update when lower', () {
      SharedPreferences.setMockInitialValues({
        'survival_highscore': 30,
      });

      container = createContainer();
      final notifier = container.read(progressProvider.notifier);

      notifier.updateSurvivalHighScore(20);

      final progress = container.read(progressProvider);
      expect(progress.survivalHighScore, 30);
    });

    test('completeDailyChallenge sets date and adds coin', () {
      container = createContainer();
      final notifier = container.read(progressProvider.notifier);

      final today = DateTime.now().toIso8601String().split('T').first;

      notifier.completeDailyChallenge();

      final progress = container.read(progressProvider);
      expect(progress.lastDailyChallengeDate, today);
      expect(progress.coins, 1);
      verify(() => mockPrefs.setString('last_daily_date', today)).called(1);
      verify(() => mockPrefs.setInt('coins', 1)).called(1);
    });

    test('setLanguage updates language code', () {
      container = createContainer();
      final notifier = container.read(progressProvider.notifier);

      notifier.setLanguage('fr');

      final progress = container.read(progressProvider);
      expect(progress.languageCode, 'fr');
      verify(() => mockPrefs.setString('language_code', 'fr')).called(1);
    });

    test('copyWith creates new instance with updated values', () {
      container = createContainer();
      final notifier = container.read(progressProvider.notifier);

      notifier.unlockNextStage(1);
      notifier.addCoin();

      final progress = container.read(progressProvider);
      final copy = progress.copyWith(coins: 100);

      expect(copy.coins, 100);
      expect(copy.unlockedStages, progress.unlockedStages);
      expect(copy.languageCode, progress.languageCode);
    });

    test('progress persists across restarts', () {
      SharedPreferences.setMockInitialValues({
        'unlocked_stages': 7,
        'coins': 5,
      });

      container = createContainer();
      final progress = container.read(progressProvider);

      expect(progress.unlockedStages, 7);
      expect(progress.coins, 5);
    });
  });
}
