import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wenge/models/game_mode.dart';
import 'package:wenge/models/game_state.dart';
import 'package:wenge/screens/stage_select_screen.dart';
import 'package:wenge/screens/game_screen.dart';

/// Screen displayed when a stage ends (win or lose).
class ResultScreen extends StatelessWidget {
  final GameState state;

  const ResultScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final won = state.isWon;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                won ? Icons.emoji_events_outlined : Icons.refresh,
                size: 64,
                color: won ? theme.colorScheme.primary : theme.colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                won ? 'STAGE CLEAR' : 'STAGE FAILED',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                won
                    ? 'You found all ${state.wordsToFind.length} words!'
                    : 'You ran out of ${state.config.mode == GameMode.basic ? "time" : "attempts"}',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Found: ${state.foundWords.length}/${state.wordsToFind.length}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const StageSelectScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  child: const Text('BACK TO STAGES'),
                ),
              ),
              if (!won) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => GameScreen(stage: state.config),
                        ),
                      );
                    },
                    child: const Text('RETRY'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
