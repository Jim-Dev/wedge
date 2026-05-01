import 'package:wenge/models/game_mode.dart';

/// Configuration for a single stage.
///
/// Defines the game mode, time limit, and max incorrect submissions
/// for a stage. Optional fields are reserved for future extensibility.
class StageConfig {
  final int stageNumber;
  final GameMode mode;
  final GameType type;
  final int timeLimitSeconds;
  final int maxIncorrectSubmissions;
  final int? boardSize;
  final int? maxWords;
  final String? wordPoolFilter;

  const StageConfig({
    required this.stageNumber,
    required this.mode,
    this.type = GameType.standard,
    required this.timeLimitSeconds,
    required this.maxIncorrectSubmissions,
    this.boardSize,
    this.maxWords,
    this.wordPoolFilter,
  });

  /// Creates a [StageConfig] from a JSON map.
  factory StageConfig.fromJson(Map<String, dynamic> json) {
    return StageConfig(
      stageNumber: json['stage'] as int,
      mode: _parseGameMode(json['mode'] as String),
      type: json['type'] != null ? _parseGameType(json['type'] as String) : GameType.standard,
      timeLimitSeconds: json['timeLimit'] as int,
      maxIncorrectSubmissions: json['maxIncorrect'] as int,
      boardSize: json['boardSize'] as int?,
      maxWords: json['maxWords'] as int?,
      wordPoolFilter: json['wordPoolFilter'] as String?,
    );
  }

  /// Converts this [StageConfig] to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'stage': stageNumber,
      'mode': mode.name,
      'type': type.name,
      'timeLimit': timeLimitSeconds,
      'maxIncorrect': maxIncorrectSubmissions,
      if (boardSize != null) 'boardSize': boardSize,
      if (maxWords != null) 'maxWords': maxWords,
      if (wordPoolFilter != null) 'wordPoolFilter': wordPoolFilter,
    };
  }

  static GameMode _parseGameMode(String mode) {
    return GameMode.values.firstWhere(
      (e) => e.name == mode,
      orElse: () => GameMode.basic,
    );
  }

  static GameType _parseGameType(String type) {
    return GameType.values.firstWhere(
      (e) => e.name == type,
      orElse: () => GameType.standard,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StageConfig &&
          stageNumber == other.stageNumber &&
          mode == other.mode &&
          type == other.type &&
          timeLimitSeconds == other.timeLimitSeconds &&
          maxIncorrectSubmissions == other.maxIncorrectSubmissions &&
          boardSize == other.boardSize &&
          maxWords == other.maxWords &&
          wordPoolFilter == other.wordPoolFilter;

  @override
  int get hashCode => Object.hash(
        stageNumber,
        mode,
        type,
        timeLimitSeconds,
        maxIncorrectSubmissions,
        boardSize,
        maxWords,
        wordPoolFilter,
      );
}
