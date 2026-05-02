# Wenge - Wordwall Game

A clean, minimalistic Flutter wordwall game with swipe-to-discover gameplay and multiple game modes.

## Features

- **5 Game Modes**: Basic, Synonym, Antonym, Definition, Concept
- **15 Stages** (10 Standard + 5 Challenge) with increasing difficulty
- **Special Game Types**: Daily Challenge, Survival Mode
- **Progression System**: Unlock stages, earn coins, track high scores
- **Swipe Gestures** to connect letters and form words
- **Time Limits** per stage for added challenge
- **Max Incorrect Attempts** (tap limits) per stage
- **Light/Dark Theme** with purple accents, no glassmorphism
- **Local Data** - no AI, no APIs, just bundled JSON datasets
- **Haptic Feedback** for immersive gameplay

## Architecture

```
lib/
├── main.dart                    # App entry point
├── config/
│   ├── app_config.dart        # Loads stage configurations
│   └── stage_config.dart      # StageConfig model (with GameType)
├── data/
│   ├── word_bank.dart         # Word dataset loader
│   ├── word_entry.dart       # WordEntry model
│   └── progress_provider.dart # Player progress & persistence
├── models/
│   ├── game_mode.dart        # GameMode enum & GameType enum
│   └── game_state.dart       # Immutable game state
├── game/
│   ├── game_notifier.dart    # Riverpod state management
│   └── wordwall_generator.dart # Puzzle generation
├── screens/
│   ├── home_screen.dart      # App home with play button
│   ├── stage_select_screen.dart # 15-stage selector + special modes
│   ├── game_screen.dart      # Main gameplay
│   └── result_screen.dart    # Win/lose screen
├── widgets/
│   ├── word_grid.dart        # Swipe-to-connect grid
│   ├── timer_widget.dart     # Countdown timer display
│   ├── taps_remaining_widget.dart # Attempts counter
│   └── word_clue_widget.dart # Clue display by mode
└── utils/
    └── theme.dart            # Light/dark theme configuration
```

## Models

### WordEntry
```dart
class WordEntry {
  final String word;
  final List<String> synonyms;
  final List<String> antonyms;
  final String? definition;
  final List<String> concepts;
}
```

### StageConfig
```dart
class StageConfig {
  final int stageNumber;
  final GameMode mode;
  final GameType type;
  final int timeLimitSeconds;
  final int maxIncorrectSubmissions;
  final int? boardSize;
  final int? maxWords;
  final String? wordPoolFilter;
}
```

### GameState (Immutable)
```dart
class GameState {
  final StageConfig config;
  final List<List<String>> grid;
  final List<String> wordsToFind;
  final List<String> foundWords;
  final List<String> cluePrompts;
  final int incorrectAttempts;
  final int remainingSeconds;
  final bool isPaused;
  final bool isGameOver;
  final bool isWon;
}
```

### PlayerProgress
```dart
class PlayerProgress {
  final int unlockedStages;
  final int coins;
  final int survivalHighScore;
  final String? lastDailyChallengeDate;
  final String languageCode;
}
```

## Game Modes

| Mode | Clue Displayed | Word to Find |
|------|----------------|--------------|
| Basic | The word itself | Same word |
| Synonym | A synonym | Target word |
| Antonym | An antonym | Target word |
| Definition | Text definition | Target word |
| Concept | Concept (e.g., "color") | Related word (e.g., "RED") |

## Game Types

| Type | Description |
|------|-------------|
| Standard | Regular stages 1-10 |
| Challenge | Harder stages 11-15 |
| Survival | Endless mode (unlocks at stage 16) |
| Daily | New puzzle every day (+1 coin reward) |

## Stage Configuration (stages.json)

```json
[
  { "stage": 1, "mode": "basic", "timeLimit": 120, "maxIncorrect": 5, "type": "standard" },
  { "stage": 11, "mode": "synonym", "timeLimit": 90, "maxIncorrect": 3, "type": "challenge" }
]
```

## Data Format (words.json)

```json
[
  {
    "word": "BIRCH",
    "synonyms": ["tree", "sapling"],
    "antonyms": ["oak"],
    "definition": "tree of whiteish wood, tall",
    "concepts": ["tree", "nature", "wood"]
  }
]
```

## State Management

Uses `flutter_riverpod` with `Notifier<GameState>`:

- **gameNotifierProvider** - Main game state
- **wordBankProvider** - Async word bank loader
- **appConfigProvider** - Async stage config loader
- **progressProvider** - Player progress persistence (SharedPreferences)

## Progression System

- **Stage Unlocking**: Complete stages to unlock subsequent ones
- **Coins**: Earn coins by completing Daily Challenges
- **Survival High Score**: Track best score in Survival mode
- **Persistence**: All progress saved via SharedPreferences

## Running Tests

```bash
flutter test
```

## Building

```bash
flutter build windows  # Windows
flutter build apk        # Android
flutter build ios        # iOS
```

## Design Principles

- **No glassmorphism** - Clean, flat design
- **Purple accents** - Subtle purple tints (#6B46C1)
- **Minimalistic** - Shadcn-inspired clean components
- **No AI** - No AI-related features or dependencies
- **Local-first** - All data bundled, no external APIs
- **Extensible** - Future features pre-structured in models

## Dependencies

- `flutter_riverpod: ^2.6.1` - State management
- `swipe_path_typer: ^1.0.7` - Swipe gesture detection
- `shared_preferences: ^2.5.3` - Local persistence

## Future Features (Pre-structured)

- **Obscured Letters** - Show _ _ R _ _ instead of B I R C H
- **Configurable Board Size** - Per-stage grid dimensions
- **Max Words per Stage** - Limit number of words to find
- **3-Star Rating System** - Score based on time/attempts remaining
- **Hint System** - Reveal letters at a cost
- **Theme Preference Persistence** - Remember dark/light mode choice
- **Sound Effects** - Audio feedback for actions
- **Bouncing/Popping Letters** - Juicy animations
