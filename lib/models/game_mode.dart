/// Represents the different game modes for a stage.
enum GameMode {
  basic,
  synonym,
  antonym,
  definition,
  concept,
}

/// Extension to provide display names and descriptions for game modes.
extension GameModeX on GameMode {
  String get displayName {
    switch (this) {
      case GameMode.basic:
        return 'Basic';
      case GameMode.synonym:
        return 'Synonym';
      case GameMode.antonym:
        return 'Antonym';
      case GameMode.definition:
        return 'Definition';
      case GameMode.concept:
        return 'Concept';
    }
  }

  String get description {
    switch (this) {
      case GameMode.basic:
        return 'Find the word shown';
      case GameMode.synonym:
        return 'Find a synonym of the shown word';
      case GameMode.antonym:
        return 'Find an antonym of the shown word';
      case GameMode.definition:
        return 'Find the word matching the definition';
      case GameMode.concept:
        return 'Find a word belonging to the concept';
    }
  }
}

/// Represents the overarching rule set for the stage.
enum GameType {
  standard,
  challenge,
  survival,
  daily,
}

extension GameTypeX on GameType {
  String get displayName {
    switch (this) {
      case GameType.standard:
        return 'Standard';
      case GameType.challenge:
        return 'Challenge';
      case GameType.survival:
        return 'Survival';
      case GameType.daily:
        return 'Daily Challenge';
    }
  }
}
