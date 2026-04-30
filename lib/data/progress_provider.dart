import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

class ProgressNotifier extends Notifier<int> {
  static const _key = 'unlocked_stages';

  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getInt(_key) ?? 1;
  }

  void unlockNextStage(int currentStageNumber) {
    if (currentStageNumber >= state) {
      final newUnlocked = currentStageNumber + 1;
      state = newUnlocked;
      ref.read(sharedPreferencesProvider).setInt(_key, newUnlocked);
    }
  }
}

final progressProvider = NotifierProvider<ProgressNotifier, int>(ProgressNotifier.new);
