# Wenge - Wordwall Game

A clean, minimalistic Flutter wordwall game with swipe-to-discover gameplay.

## Features

- **5 Game Modes**: Basic, Synonym, Antonym, Definition, Concept
- **10 Stages** with increasing difficulty
- **Swipe Gestures** to connect letters and form words
- **Time Limits** per stage for added challenge
- **Max Incorrect Attempts** (tap limits) per stage
- **Light/Dark Theme** with purple accents, no glassmorphism
- **Local Data** - no AI, no APIs, just bundled JSON datasets

## Architecture

```
lib/
├── main.dart                    # App entry point
├── config/
│   ├── app_config.dart        # Loads stage configurations
│   └── stage_config.dart      # StageConfig model
├── data/
│   ├── word_bank.dart         # Word dataset loader
│   └── word_entry.dart       # WordEntry model
├── models/
│   ├── game_mode.dart        # GameMode enum (basic, synonym, etc.)
│   └── game_state.dart       # Immutable game state
├── game/
│   ├── game_notifier.dart    # Riverpod state management
│   └── wordwall_generator.dart # Puzzle generation
├── screens/
│   ├── home_screen.dart      # App home with play button
│   ├── stage_select_screen.dart # 10-stage selector
│   ├── game_screen.dart      # Main gameplay
│   └── result_screen.dart    # Win/lose screen
├── widgets/
│   ├── word_grid.dart        # Swipe-to-connect grid
│   ├── timer_widget.dart     # Countdown timer display
│   ├── taps_remaining_widget.dart # Attempts counter
│   └── word_clue_widget.dart # Clue display by mode
└── utils/
    └── theme.dart            # Light/dark theme configuration

assets/
├── config/
│   └── stages.json          # 10 stage configurations
└── data/
    └── words.json            # 200+ word entries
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
  final int timeLimitSeconds;
  final int maxIncorrectSubmissions;
  final int? boardSize;        // Future: configurable
  final int? maxWords;          // Future: configurable
  final String? wordPoolFilter; // Future: concept filter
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

## Game Modes

| Mode | Clue Displayed | Word to Find |
|------|----------------|--------------|
| Basic | The word itself | Same word |
| Synonym | A synonym | Target word |
| Antonym | An antonym | Target word |
| Definition | Text definition | Target word |
| Concept | Concept (e.g., "color") | Related word (e.g., "RED") |

## Stage Configuration (stages.json)

```json
[
  { "stage": 1, "mode": "basic", "timeLimit": 120, "maxIncorrect": 5 },
  { "stage": 2, "mode": "basic", "timeLimit": 110, "maxIncorrect": 5 },
  ...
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
- **Extensible** - Future features (obscured letters, board size config) pre-structured in models

## Future Features (Pre-structured)

- **Obscured Letters** - Show _ _ R _ _ instead of B I R C H
- **Configurable Board Size** - Per-stage grid dimensions
- **Max Words per Stage** - Limit number of words to find
- **Stage Progression** - Unlock system with SharedPreferences
