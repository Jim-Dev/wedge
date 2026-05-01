import 'package:wenge/config/stage_config.dart';

/// Immutable state representing the current game session.
class GameState {
  final StageConfig config;
  final List<List<String>> grid;
  final List<String> wordsToFind;
  final List<String> foundWords;
  final List<String> cluePrompts;
  final Map<String, List<int>> wordIndices;
  final int incorrectAttempts;
  final int remainingSeconds;
  final bool isPaused;
  final bool isGameOver;
  final bool isWon;

  const GameState({
    required this.config,
    this.grid = const [],
    required this.wordsToFind,
    this.foundWords = const [],
    required this.cluePrompts,
    this.wordIndices = const {},
    this.incorrectAttempts = 0,
    required this.remainingSeconds,
    this.isPaused = false,
    this.isGameOver = false,
    this.isWon = false,
  });

  /// Creates the initial state for a stage.
  factory GameState.initial({
    required StageConfig config,
    List<List<String>> grid = const [],
    required List<String> wordsToFind,
    required List<String> cluePrompts,
    required Map<String, List<int>> wordIndices,
  }) {
    return GameState(
      config: config,
      grid: grid,
      wordsToFind: wordsToFind,
      cluePrompts: cluePrompts,
      wordIndices: wordIndices,
      remainingSeconds: config.timeLimitSeconds,
    );
  }

  /// Whether the player has run out of incorrect attempts.
  bool get isOutOfAttempts => incorrectAttempts >= config.maxIncorrectSubmissions;

  /// Number of incorrect attempts remaining.
  int get remainingAttempts => config.maxIncorrectSubmissions - incorrectAttempts;

  /// Progress as a fraction (0.0 to 1.0).
  double get progress => wordsToFind.isEmpty ? 0 : foundWords.length / wordsToFind.length;

  /// Whether all words have been found.
  bool get allWordsFound => foundWords.length == wordsToFind.length;

  GameState copyWith({
    StageConfig? config,
    List<List<String>>? grid,
    List<String>? wordsToFind,
    List<String>? foundWords,
    List<String>? cluePrompts,
    Map<String, List<int>>? wordIndices,
    int? incorrectAttempts,
    int? remainingSeconds,
    bool? isPaused,
    bool? isGameOver,
    bool? isWon,
  }) {
    return GameState(
      config: config ?? this.config,
      grid: grid ?? this.grid,
      wordsToFind: wordsToFind ?? this.wordsToFind,
      foundWords: foundWords ?? this.foundWords,
      cluePrompts: cluePrompts ?? this.cluePrompts,
      wordIndices: wordIndices ?? this.wordIndices,
      incorrectAttempts: incorrectAttempts ?? this.incorrectAttempts,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isPaused: isPaused ?? this.isPaused,
      isGameOver: isGameOver ?? this.isGameOver,
      isWon: isWon ?? this.isWon,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameState &&
          config == other.config &&
          _listEquals(grid, other.grid) &&
          _listEquals(wordsToFind, other.wordsToFind) &&
          _listEquals(foundWords, other.foundWords) &&
          _listEquals(cluePrompts, other.cluePrompts) &&
          incorrectAttempts == other.incorrectAttempts &&
          remainingSeconds == other.remainingSeconds &&
          isPaused == other.isPaused &&
          isGameOver == other.isGameOver &&
          isWon == other.isWon;

  @override
  int get hashCode => Object.hash(
        config,
        Object.hashAll(grid.expand((row) => row)),
        Object.hashAll(wordsToFind),
        Object.hashAll(foundWords),
        Object.hashAll(cluePrompts),
        incorrectAttempts,
        remainingSeconds,
        isPaused,
        isGameOver,
        isWon,
      );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
