import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/game/game_notifier.dart';
import 'package:wenge/models/game_state.dart';
import 'package:wenge/screens/result_screen.dart';
import 'package:wenge/widgets/timer_widget.dart';
import 'package:wenge/widgets/taps_remaining_widget.dart';
import 'package:wenge/widgets/word_clue_widget.dart';
import 'package:wenge/widgets/word_grid.dart';

/// Main gameplay screen for a stage.
class GameScreen extends ConsumerStatefulWidget {
  final StageConfig stage;

  const GameScreen({super.key, required this.stage});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(gameNotifierProvider.notifier).startStage(widget.stage);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameNotifierProvider);

    ref.listen(gameNotifierProvider, (prev, next) {
      if (next.isGameOver && !next.isPaused) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ResultScreen(state: next),
          ),
        );
      }
    });

    if (state.grid.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('STAGE ${widget.stage.stageNumber}')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('STAGE ${widget.stage.stageNumber}'),
        centerTitle: true,
        actions: [
          if (state.isPaused)
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () =>
                  ref.read(gameNotifierProvider.notifier).resume(),
            )
          else
            IconButton(
              icon: const Icon(Icons.pause),
              onPressed: () =>
                  ref.read(gameNotifierProvider.notifier).pause(),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildStatusBar(context, state),
          _buildClues(context, state),
          Expanded(
            child: WordGrid(
              grid: state.grid,
              onWordSwiped: (word) =>
                  ref.read(gameNotifierProvider.notifier).onWordSwiped(word),
              foundWords: state.foundWords,
            ),
          ),
          _buildFoundWords(context, state),
        ],
      ),
    );
  }

  Widget _buildStatusBar(BuildContext context, GameState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TimerWidget(remainingSeconds: state.remainingSeconds),
          TapsRemainingWidget(remaining: state.remainingAttempts),
        ],
      ),
    );
  }

  Widget _buildClues(BuildContext context, GameState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(state.cluePrompts.length, (i) {
          final found = i < state.foundWords.length;
          return WordClueWidget(
            mode: state.config.mode,
            clue: state.cluePrompts[i],
            isFound: found,
          );
        }),
      ),
    );
  }

  Widget _buildFoundWords(BuildContext context, GameState state) {
    if (state.foundWords.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      child: Text(
        'Found: ${state.foundWords.join(', ')}',
        style: Theme.of(context).textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}
