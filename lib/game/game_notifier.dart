import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/game/wordwall_generator.dart';
import 'package:wenge/models/game_mode.dart';
import 'package:wenge/models/game_state.dart';
import 'package:wenge/data/word_bank.dart';
import 'package:wenge/data/progress_provider.dart';

/// Provider for the game notifier.
final gameNotifierProvider =
    NotifierProvider<GameNotifier, GameState>(GameNotifier.new);

/// Manages the game state including timer, word validation, and game flow.
class GameNotifier extends Notifier<GameState> {
  Timer? _timer;
  WordwallGenerator? _generator;

  @override
  GameState build() {
    return GameState.initial(
      config: StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 120,
        maxIncorrectSubmissions: 5,
      ),
      wordsToFind: [],
      cluePrompts: [],
      wordIndices: const {},
    );
  }

  /// Initialize the generator with word bank.
  Future<void> init() async {
    final languageCode = ref.read(progressProvider).languageCode;
    final wordBank = await WordBank.load(localeCode: languageCode);
    _generator = WordwallGenerator(wordBank);
  }

  /// Starts a new stage with the given config.
  Future<void> startStage(StageConfig config) async {
    _cancelTimer();

    if (_generator == null) {
      await init();
    }

    if (_generator == null) return;

    final puzzle = _generator!.generate(config);

    state = GameState.initial(
      config: config,
      grid: puzzle.grid,
      wordsToFind: puzzle.words,
      cluePrompts: puzzle.clues,
      wordIndices: puzzle.wordIndices,
    );

    _startTimer();
  }

  /// Handles a word submitted via swipe gesture.
  void onWordSwiped(String word) {
    if (state.isGameOver || state.isPaused) return;

    final upper = word.toUpperCase();

    if (state.foundWords.contains(upper)) return;

    if (state.wordsToFind.contains(upper)) {
      _handleCorrectWord(upper);
    } else {
      _handleIncorrectWord();
    }
  }

  /// Pauses the game timer.
  void pause() {
    if (state.isGameOver) return;
    _cancelTimer();
    state = state.copyWith(isPaused: true);
  }

  /// Resumes the game timer.
  void resume() {
    if (state.isGameOver || !state.isPaused) return;
    state = state.copyWith(isPaused: false);
    _startTimer();
  }

  void _handleCorrectWord(String word) {
    HapticFeedback.heavyImpact();
    final updated = [...state.foundWords, word];
    
    int addedSeconds = 0;
    if (state.config.type == GameType.survival) {
      addedSeconds = 5;
    }

    final newState = state.copyWith(
      foundWords: updated,
      remainingSeconds: state.remainingSeconds + addedSeconds,
    );

    if (newState.allWordsFound) {
      if (state.config.type == GameType.survival) {
        final newClearedCount = state.config.stageNumber + 1;
        final nextConfig = StageConfig(
          stageNumber: newClearedCount,
          mode: state.config.mode,
          type: state.config.type,
          timeLimitSeconds: state.config.timeLimitSeconds,
          maxIncorrectSubmissions: state.config.maxIncorrectSubmissions,
        );
        
        final puzzle = _generator!.generate(nextConfig);
        
        state = GameState.initial(
          config: nextConfig,
          grid: puzzle.grid,
          wordsToFind: puzzle.words,
          cluePrompts: puzzle.clues,
          wordIndices: puzzle.wordIndices,
        ).copyWith(remainingSeconds: newState.remainingSeconds + 15);
        
        Future.delayed(const Duration(milliseconds: 150), () => HapticFeedback.heavyImpact());
        Future.delayed(const Duration(milliseconds: 300), () => HapticFeedback.heavyImpact());
      } else {
        _cancelTimer();
        state = newState.copyWith(isGameOver: true, isWon: true);
        
        if (state.config.type == GameType.daily) {
          ref.read(progressProvider.notifier).completeDailyChallenge();
        } else {
          ref.read(progressProvider.notifier).unlockNextStage(state.config.stageNumber);
        }
        
        Future.delayed(const Duration(milliseconds: 150), () {
          HapticFeedback.heavyImpact();
        });
        Future.delayed(const Duration(milliseconds: 300), () {
          HapticFeedback.heavyImpact();
        });
      }
    } else {
      state = newState;
    }
  }

  void _handleIncorrectWord() {
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 150), () {
      HapticFeedback.mediumImpact();
    });
    final newAttempts = state.incorrectAttempts + 1;
    final newState = state.copyWith(incorrectAttempts: newAttempts);

    if (newState.isOutOfAttempts) {
      _cancelTimer();
      state = newState.copyWith(isGameOver: true, isWon: false);
      Future.delayed(const Duration(milliseconds: 400), () {
        HapticFeedback.vibrate();
      });
    } else {
      state = newState;
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _onTick(Timer timer) {
    if (state.isPaused || state.isGameOver) return;

    final remaining = state.remainingSeconds - 1;

    if (remaining <= 0) {
      _cancelTimer();
      state = state.copyWith(remainingSeconds: 0, isGameOver: true, isWon: false);
      HapticFeedback.vibrate();
      
      if (state.config.type == GameType.survival) {
        ref.read(progressProvider.notifier).updateSurvivalHighScore(state.config.stageNumber);
      }
    } else {
      state = state.copyWith(remainingSeconds: remaining);
    }
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }
}
