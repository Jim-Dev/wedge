import 'package:flutter_test/flutter_test.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/data/word_bank.dart';
import 'package:wenge/game/wordwall_generator.dart';
import 'package:wenge/models/game_mode.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WordwallGenerator', () {
    late WordBank wordBank;
    late WordwallGenerator generator;

    setUpAll(() async {
      wordBank = await WordBank.load();
      generator = WordwallGenerator(wordBank);
    });

    test('generates puzzle with correct structure for basic mode', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      expect(puzzle.grid, isNotEmpty);
      expect(puzzle.words, isNotEmpty);
      expect(puzzle.clues, isNotEmpty);
      expect(puzzle.wordIndices, isNotEmpty);
      expect(puzzle.words.length, puzzle.clues.length);
    });

    test('basic mode uses word as clue', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      for (int i = 0; i < puzzle.words.length; i++) {
        expect(puzzle.clues[i], puzzle.words[i]);
      }
    });

    test('synonym mode generates valid puzzle', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.synonym,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      expect(puzzle.words, isNotEmpty);
      expect(puzzle.clues, isNotEmpty);
    });

    test('antonym mode generates valid puzzle', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.antonym,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      expect(puzzle.words, isNotEmpty);
      expect(puzzle.clues, isNotEmpty);
    });

    test('definition mode generates valid puzzle', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.definition,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      expect(puzzle.words, isNotEmpty);
      expect(puzzle.clues, isNotEmpty);
    });

    test('concept mode generates valid puzzle', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.concept,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      expect(puzzle.words, isNotEmpty);
      expect(puzzle.clues, isNotEmpty);
    });

    test('generates board with correct words placed', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      for (final word in puzzle.words) {
        expect(puzzle.wordIndices.containsKey(word), isTrue);
        final indices = puzzle.wordIndices[word]!;
        expect(indices, isNotEmpty);
      }
    });

    test('custom board size is used when provided', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
        boardSize: 10,
      );

      final puzzle = generator.generate(config);

      expect(puzzle.grid.length, 10);
      expect(puzzle.grid[0].length, 10);
    });

    test('custom maxWords is used when provided', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
        maxWords: 2,
      );

      final puzzle = generator.generate(config);

      expect(puzzle.words.length, lessThanOrEqualTo(2));
    });

    test('generates puzzle with no duplicate words', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
        maxWords: 5,
      );

      final puzzle = generator.generate(config);

      final uniqueWords = puzzle.words.toSet();
      expect(uniqueWords.length, puzzle.words.length);
    });

    test('all words in puzzle can be found in grid', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      for (final word in puzzle.words) {
        bool found = false;
        for (int r = 0; r < puzzle.grid.length && !found; r++) {
          for (int c = 0; c < puzzle.grid[r].length && !found; c++) {
            // Check all 8 directions
            found = _canFindWord(puzzle.grid, word, r, c);
          }
        }
        expect(found, isTrue, reason: 'Word $word not found in grid');
      }
    });

    test('word indices match actual grid positions', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
      );

      final puzzle = generator.generate(config);

      for (final entry in puzzle.wordIndices.entries) {
        final word = entry.key;
        final indices = entry.value;
        final gridSize = puzzle.grid.length;

        // Verify indices are valid
        for (final index in indices) {
          expect(index, greaterThanOrEqualTo(0));
          expect(index, lessThan(gridSize * gridSize));
        }

        // Verify letters at indices match word
        for (int i = 0; i < indices.length; i++) {
          final idx = indices[i];
          final row = idx ~/ gridSize;
          final col = idx % gridSize;
          expect(puzzle.grid[row][col], word[i]);
        }
      }
    });

    test('puzzle is solvable - all words have valid paths', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
        maxWords: 3,
      );

      final puzzle = generator.generate(config);

      for (final word in puzzle.words) {
        final indices = puzzle.wordIndices[word];
        expect(indices, isNotNull, reason: 'No indices for word $word');
        expect(indices!.length, word.length,
            reason: 'Indices length ${indices.length} does not match word length ${word.length}');

        // Verify path is contiguous (adjacent cells)
        for (int i = 1; i < indices.length; i++) {
          final prevIdx = indices[i - 1];
          final currIdx = indices[i];
          final prevRow = prevIdx ~/ puzzle.grid.length;
          final prevCol = prevIdx % puzzle.grid.length;
          final currRow = currIdx ~/ puzzle.grid.length;
          final currCol = currIdx % puzzle.grid.length;

          final rowDiff = (currRow - prevRow).abs();
          final colDiff = (currCol - prevCol).abs();

          expect(rowDiff <= 1 && colDiff <= 1, isTrue,
              reason: 'Word $word has non-contiguous path at position $i');
        }
      }
    });

    test('no word is substring of another word in puzzle', () {
      final config = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 60,
        maxIncorrectSubmissions: 3,
        maxWords: 5,
      );

      final puzzle = generator.generate(config);

      for (int i = 0; i < puzzle.words.length; i++) {
        for (int j = 0; j < puzzle.words.length; j++) {
          if (i != j) {
            expect(puzzle.words[i].contains(puzzle.words[j]), isFalse,
                reason: '${puzzle.words[i]} contains ${puzzle.words[j]}');
          }
        }
      }
    });
  });
}

bool _canFindWord(List<List<String>> grid, String word, int startRow, int startCol) {
  final directions = [
    [0, 1], // horizontal right
    [1, 0], // vertical down
    [1, 1], // diagonal down-right
    [1, -1], // diagonal down-left
    [0, -1], // horizontal left
    [-1, 0], // vertical up
    [-1, -1], // diagonal up-left
    [-1, 1], // diagonal up-right
  ];

  for (final dir in directions) {
    bool found = true;
    int row = startRow;
    int col = startCol;

    for (int i = 0; i < word.length; i++) {
      if (row < 0 || row >= grid.length || col < 0 || col >= grid[0].length) {
        found = false;
        break;
      }
      if (grid[row][col] != word[i]) {
        found = false;
        break;
      }
      row += dir[0];
      col += dir[1];
    }

    if (found) return true;
  }

  return false;
}

