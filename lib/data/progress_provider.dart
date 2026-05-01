import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

class PlayerProgress {
  final int unlockedStages;
  final int coins;
  final int survivalHighScore;
  final String? lastDailyChallengeDate;
  final String languageCode;

  PlayerProgress({
    required this.unlockedStages,
    required this.coins,
    required this.survivalHighScore,
    this.lastDailyChallengeDate,
    this.languageCode = 'en',
  });

  PlayerProgress copyWith({
    int? unlockedStages,
    int? coins,
    int? survivalHighScore,
    String? lastDailyChallengeDate,
    String? languageCode,
  }) {
    return PlayerProgress(
      unlockedStages: unlockedStages ?? this.unlockedStages,
      coins: coins ?? this.coins,
      survivalHighScore: survivalHighScore ?? this.survivalHighScore,
      lastDailyChallengeDate: lastDailyChallengeDate ?? this.lastDailyChallengeDate,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}

class ProgressNotifier extends Notifier<PlayerProgress> {
  static const _unlockedKey = 'unlocked_stages';
  static const _coinsKey = 'coins';
  static const _survivalKey = 'survival_highscore';
  static const _dailyKey = 'last_daily_date';
  static const _languageKey = 'language_code';

  @override
  PlayerProgress build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return PlayerProgress(
      unlockedStages: prefs.getInt(_unlockedKey) ?? 1,
      coins: prefs.getInt(_coinsKey) ?? 0,
      survivalHighScore: prefs.getInt(_survivalKey) ?? 0,
      lastDailyChallengeDate: prefs.getString(_dailyKey),
      languageCode: prefs.getString(_languageKey) ?? 'en',
    );
  }

  void unlockNextStage(int currentStageNumber) {
    if (currentStageNumber >= state.unlockedStages) {
      final newUnlocked = currentStageNumber + 1;
      state = state.copyWith(unlockedStages: newUnlocked);
      ref.read(sharedPreferencesProvider).setInt(_unlockedKey, newUnlocked);
    }
  }

  void addCoin() {
    final newCoins = state.coins + 1;
    state = state.copyWith(coins: newCoins);
    ref.read(sharedPreferencesProvider).setInt(_coinsKey, newCoins);
  }

  void updateSurvivalHighScore(int score) {
    if (score > state.survivalHighScore) {
      state = state.copyWith(survivalHighScore: score);
      ref.read(sharedPreferencesProvider).setInt(_survivalKey, score);
    }
  }

  void completeDailyChallenge() {
    final today = DateTime.now().toIso8601String().split('T').first;
    state = state.copyWith(lastDailyChallengeDate: today);
    ref.read(sharedPreferencesProvider).setString(_dailyKey, today);
    addCoin();
  }

  void setLanguage(String code) {
    state = state.copyWith(languageCode: code);
    ref.read(sharedPreferencesProvider).setString(_languageKey, code);
  }
}

final progressProvider = NotifierProvider<ProgressNotifier, PlayerProgress>(ProgressNotifier.new);
