import 'package:flutter_test/flutter_test.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/models/game_mode.dart';
import 'package:wenge/models/game_state.dart';

void main() {
  group('GameState', () {
    late StageConfig config;

    setUp(() {
      config = const StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 120,
        maxIncorrectSubmissions: 5,
      );
    });

    test('creates initial state correctly', () {
      final state = GameState.initial(
        config: config,
        wordsToFind: ['BIRCH', 'MAPLE'],
        cluePrompts: ['BIRCH', 'MAPLE'],
        wordIndices: {},
      );

      expect(state.config, equals(config));
      expect(state.wordsToFind, ['BIRCH', 'MAPLE']);
      expect(state.foundWords, isEmpty);
      expect(state.remainingSeconds, 120);
      expect(state.incorrectAttempts, 0);
      expect(state.isPaused, isFalse);
      expect(state.isGameOver, isFalse);
      expect(state.isWon, isFalse);
    });

    test('calculates remaining attempts correctly', () {
      final state = GameState.initial(
        config: config,
        wordsToFind: ['BIRCH'],
        cluePrompts: ['BIRCH'],
        wordIndices: {},
      ).copyWith(incorrectAttempts: 2);

      expect(state.remainingAttempts, 3);
      expect(state.isOutOfAttempts, isFalse);
    });

    test('detects out of attempts', () {
      final state = GameState.initial(
        config: config,
        wordsToFind: ['BIRCH'],
        cluePrompts: ['BIRCH'],
        wordIndices: {},
      ).copyWith(incorrectAttempts: 5);

      expect(state.isOutOfAttempts, isTrue);
    });

    test('calculates progress correctly', () {
      final state = GameState.initial(
        config: config,
        wordsToFind: ['BIRCH', 'MAPLE'],
        cluePrompts: ['BIRCH', 'MAPLE'],
        wordIndices: {},
      ).copyWith(foundWords: ['BIRCH']);

      expect(state.progress, 0.5);
    });

    test('detects all words found', () {
      final state = GameState.initial(
        config: config,
        wordsToFind: ['BIRCH'],
        cluePrompts: ['BIRCH'],
        wordIndices: {},
      ).copyWith(foundWords: ['BIRCH']);

      expect(state.allWordsFound, isTrue);
    });

    test('copyWith works correctly', () {
      final original = GameState.initial(
        config: config,
        wordsToFind: ['BIRCH'],
        cluePrompts: ['BIRCH'],
        wordIndices: {},
      );

      final copy = original.copyWith(foundWords: ['BIRCH']);

      expect(copy.foundWords, ['BIRCH']);
      expect(copy.config, equals(original.config));
    });
  });
}
