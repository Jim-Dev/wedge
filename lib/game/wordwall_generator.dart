import 'dart:math';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/data/word_bank.dart';
import 'package:wenge/data/word_entry.dart';
import 'package:wenge/models/game_mode.dart';

/// Result of generating a wordwall puzzle.
class WordwallPuzzle {
  final List<List<String>> grid;
  final List<String> words;
  final List<String> clues;
  final Map<String, List<int>> wordIndices;

  const WordwallPuzzle({
    required this.grid,
    required this.words,
    required this.clues,
    required this.wordIndices,
  });
}

/// Generates wordwall puzzles based on stage configuration and word bank.
class WordwallGenerator {
  final WordBank wordBank;
  final Random _random = Random();

  WordwallGenerator(this.wordBank);

  /// Generates a puzzle for the given stage config.
  ///
  /// Returns a [WordwallPuzzle] with the grid, words to find, and clues.
  WordwallPuzzle generate(StageConfig config) {
    final entries = _getWordPool(config);
    final selected = wordBank.randomSubset(_getWordCount(config), from: entries);

    if (selected.isEmpty) {
      throw StateError('No suitable words found for stage ${config.stageNumber}');
    }

    final words = selected.map((e) => e.word.toUpperCase()).toList();
    final clues = _generateClues(config.mode, selected);

    final size = config.boardSize ?? _calculateBoardSize(words);
    final Map<String, List<int>> wordIndices = {};
    final grid = _createPuzzleGrid(words, size, wordIndices);

    return WordwallPuzzle(grid: grid, words: words, clues: clues, wordIndices: wordIndices);
  }

  List<WordEntry> _getWordPool(StageConfig config) {
    switch (config.mode) {
      case GameMode.basic:
        return wordBank.all;
      case GameMode.synonym:
        return wordBank.withSynonyms;
      case GameMode.antonym:
        return wordBank.withAntonyms;
      case GameMode.definition:
        return wordBank.withDefinition;
      case GameMode.concept:
        if (config.wordPoolFilter != null) {
          return wordBank.byConcept(config.wordPoolFilter!);
        }
        return wordBank.withConcepts;
    }
  }

  int _getWordCount(StageConfig config) {
    return config.maxWords ?? 5;
  }

  List<String> _generateClues(GameMode mode, List<WordEntry> entries) {
    return entries.map((e) => _clueFor(mode, e)).toList();
  }

  String _clueFor(GameMode mode, WordEntry entry) {
    switch (mode) {
      case GameMode.basic:
        return entry.word;
      case GameMode.synonym:
        return entry.synonyms.isNotEmpty
            ? entry.synonyms.first
            : entry.word;
      case GameMode.antonym:
        return entry.antonyms.isNotEmpty
            ? entry.antonyms.first
            : entry.word;
      case GameMode.definition:
        return entry.definition ?? entry.word;
      case GameMode.concept:
        return entry.concepts.isNotEmpty
            ? entry.concepts.first
            : entry.word;
    }
  }

  int _calculateBoardSize(List<String> words) {
    if (words.isEmpty) return 10;
    final maxWordLength = words.map((w) => w.length).reduce((a, b) => a > b ? a : b);
    return (maxWordLength + 4).clamp(8, 12);
  }

  List<List<String>> _createPuzzleGrid(List<String> words, int size, Map<String, List<int>> wordIndices) {
    final grid = List.generate(size, (_) => List.filled(size, ''));

    for (final word in words) {
      final indices = _placeWord(grid, word, size);
      if (indices != null) {
        wordIndices[word] = indices;
      }
    }

    _fillEmptyCells(grid, size);
    return grid;
  }

  List<int>? _placeWord(List<List<String>> grid, String word, int size) {
    const orientations = ['horizontal', 'vertical', 'diagonal'];
    var attempts = 0;

    while (attempts < 100) {
      attempts++;
      final orientation = orientations[_random.nextInt(orientations.length)];

      int row, col, dRow, dCol;

      switch (orientation) {
        case 'horizontal':
          row = _random.nextInt(size);
          col = _random.nextInt(size - word.length + 1);
          dRow = 0;
          dCol = 1;
          break;
        case 'vertical':
          row = _random.nextInt(size - word.length + 1);
          col = _random.nextInt(size);
          dRow = 1;
          dCol = 0;
          break;
        case 'diagonal':
          row = _random.nextInt(size - word.length + 1);
          col = _random.nextInt(size - word.length + 1);
          dRow = 1;
          dCol = 1;
          break;
        default:
          return null;
      }

      if (_canPlace(grid, word, row, col, dRow, dCol, size)) {
        return _writeWord(grid, word, row, col, dRow, dCol, size);
      }
    }
    return null;
  }

  bool _canPlace(List<List<String>> grid, String word, int row, int col, int dRow, int dCol, int size) {
    for (int i = 0; i < word.length; i++) {
      final r = row + i * dRow;
      final c = col + i * dCol;
      if (r < 0 || r >= size || c < 0 || c >= size) return false;
      if (grid[r][c] != '' && grid[r][c] != word[i]) return false;
    }
    return true;
  }

  List<int> _writeWord(List<List<String>> grid, String word, int row, int col, int dRow, int dCol, int size) {
    final indices = <int>[];
    for (int i = 0; i < word.length; i++) {
      grid[row + i * dRow][col + i * dCol] = word[i];
      indices.add((row + i * dRow) * size + (col + i * dCol));
    }
    return indices;
  }

  void _fillEmptyCells(List<List<String>> grid, int size) {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (grid[r][c] == '') {
          grid[r][c] = letters[_random.nextInt(letters.length)];
        }
      }
    }
  }
}
