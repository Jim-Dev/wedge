import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/game/game_notifier.dart';
import 'package:wenge/models/game_mode.dart';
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
    // Only watch the fields that require the main layout to rebuild.
    // The timer and attempt changes are handled directly by their respective widgets now.
    final grid = ref.watch(gameNotifierProvider.select((s) => s.grid));
    final isPaused = ref.watch(gameNotifierProvider.select((s) => s.isPaused));
    final foundWords = ref.watch(gameNotifierProvider.select((s) => s.foundWords));
    final wordsToFind = ref.watch(gameNotifierProvider.select((s) => s.wordsToFind));
    final cluePrompts = ref.watch(gameNotifierProvider.select((s) => s.cluePrompts));
    final configMode = ref.watch(gameNotifierProvider.select((s) => s.config.mode));

    ref.listen(gameNotifierProvider, (prev, next) {
      if (next.isGameOver && !next.isPaused) {
        if (!next.isWon) {
          Future.delayed(const Duration(milliseconds: 2000), () {
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => ResultScreen(state: next),
                ),
              );
            }
          });
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ResultScreen(state: next),
            ),
          );
        }
      }
    });

    if (grid.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('STAGE ${widget.stage.stageNumber}')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isGameOver = ref.watch(gameNotifierProvider.select((s) => s.isGameOver));
    final isWon = ref.watch(gameNotifierProvider.select((s) => s.isWon));
    final wordIndices = ref.watch(gameNotifierProvider.select((s) => s.wordIndices));

    List<int> failedIndices = [];
    if (isGameOver && !isWon) {
      for (final word in wordsToFind) {
        if (!foundWords.contains(word)) {
          if (wordIndices.containsKey(word)) {
            failedIndices.addAll(wordIndices[word]!);
          }
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('STAGE ${widget.stage.stageNumber}'),
        centerTitle: true,
        actions: [
          if (isPaused)
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {
                HapticFeedback.lightImpact();
                ref.read(gameNotifierProvider.notifier).resume();
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.pause),
              onPressed: () {
                HapticFeedback.lightImpact();
                ref.read(gameNotifierProvider.notifier).pause();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          _buildStatusBar(context),
          _buildClues(context, cluePrompts, wordsToFind, foundWords, configMode),
          Expanded(
            child: isPaused
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const DancingDuck(),
                        const SizedBox(height: 24),
                        Text(
                          'GAME PAUSED',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  )
                : WordGrid(
                    grid: grid,
                    onWordSwiped: (word) =>
                        ref.read(gameNotifierProvider.notifier).onWordSwiped(word),
                    foundWords: foundWords,
                    failedIndices: failedIndices,
                  ),
          ),
          _buildFoundWords(context, foundWords),
        ],
      ),
    );
  }

  Widget _buildStatusBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          TimerWidget(),
          TapsRemainingWidget(),
        ],
      ),
    );
  }

  Widget _buildClues(BuildContext context, List<String> cluePrompts, List<String> wordsToFind, List<String> foundWords, GameMode mode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(cluePrompts.length, (i) {
          final found = foundWords.contains(wordsToFind[i]);
          return WordClueWidget(
            mode: mode,
            clue: cluePrompts[i],
            isFound: found,
          );
        }),
      ),
    );
  }

  Widget _buildFoundWords(BuildContext context, List<String> foundWords) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(12),
      alignment: Alignment.center,
      child: Text(
        foundWords.isEmpty ? '' : 'Found: ${foundWords.join(', ')}',
        style: Theme.of(context).textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class DancingDuck extends StatefulWidget {
  const DancingDuck({super.key});

  @override
  State<DancingDuck> createState() => _DancingDuckState();
}

class _DancingDuckState extends State<DancingDuck> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: Transform.rotate(
            angle: _animation.value * 0.01,
            child: child,
          ),
        );
      },
      child: Image.asset(
        'assets/images/duck_paused.png',
        width: 150,
        height: 150,
      ),
    );
  }
}
