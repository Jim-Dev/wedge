import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/config/app_config.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:flutter/services.dart';
import 'package:wenge/models/game_mode.dart';
import 'package:wenge/screens/game_screen.dart';
import 'package:wenge/data/progress_provider.dart';

/// Screen displaying all 10 stages for selection.
class StageSelectScreen extends ConsumerWidget {
  const StageSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configAsync = ref.watch(appConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SELECT STAGE'),
      ),
      body: configAsync.when(
        data: (config) {
          final progress = ref.watch(progressProvider);
          return _StageList(config: config, progress: progress);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _StageList extends StatelessWidget {
  final AppConfig config;
  final PlayerProgress progress;

  const _StageList({required this.config, required this.progress});

  Widget build(BuildContext context) {
    final int itemCount = math.max(config.stageCount, progress.unlockedStages + 1);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _SpecialModesHeader(progress: progress, config: config),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final stageNumber = index + 1;
                final stage = config.getStage(stageNumber);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _StageCard(stage: stage, unlockedStages: progress.unlockedStages),
                );
              },
              childCount: itemCount,
            ),
          ),
        ),
      ],
    );
  }
}

class _SpecialModesHeader extends StatelessWidget {
  final PlayerProgress progress;
  final AppConfig config;

  const _SpecialModesHeader({required this.progress, required this.config});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSurvivalUnlocked = progress.unlockedStages >= 16;
    
    final today = DateTime.now().toIso8601String().split('T').first;
    final isDailyCompleted = progress.lastDailyChallengeDate == today;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SPECIAL MODES', style: theme.textTheme.titleSmall),
              Row(
                children: [
                  const Icon(Icons.monetization_on, color: Colors.amber, size: 20),
                  const SizedBox(width: 4),
                  Text('${progress.coins} Coins', style: theme.textTheme.titleMedium),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          ElevatedButton.icon(
            onPressed: isDailyCompleted ? null : () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => GameScreen(stage: config.dailyChallengeConfig)),
              );
            },
            icon: Icon(isDailyCompleted ? Icons.check_circle : Icons.calendar_today),
            label: Text(isDailyCompleted ? 'Daily Complete!' : 'Play Daily Challenge (+1 Coin)'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: isDailyCompleted ? theme.disabledColor : theme.colorScheme.secondary,
              foregroundColor: theme.colorScheme.onSecondary,
            ),
          ),
          
          const SizedBox(height: 12),
          
          OutlinedButton.icon(
            onPressed: !isSurvivalUnlocked ? null : () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => GameScreen(stage: config.survivalConfig)),
              );
            },
            icon: const Icon(Icons.timer),
            label: Text(
              !isSurvivalUnlocked 
                  ? 'Survival (Unlocks at Challenge 5)' 
                  : 'Survival Mode (Best: ${progress.survivalHighScore})'
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 24),
          Text('STAGES', style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  final StageConfig stage;
  final int unlockedStages;

  const _StageCard({required this.stage, required this.unlockedStages});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLocked = stage.stageNumber > unlockedStages;

    return Card(
      child: InkWell(
        onTap: isLocked ? null : () => _startStage(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _StageNumber(number: stage.stageNumber, isLocked: isLocked),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage.type == GameType.challenge 
                          ? 'CHALLENGE ${stage.stageNumber - 10}'
                          : 'STAGE ${stage.stageNumber}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stage.mode.displayName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${stage.timeLimitSeconds}s • ${stage.maxIncorrectSubmissions} attempts',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isLocked)
                Icon(
                  Icons.lock_outline,
                  size: 20,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                )
              else
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _startStage(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(stage: stage),
      ),
    );
  }
}

class _StageNumber extends StatelessWidget {
  final int number;
  final bool isLocked;

  const _StageNumber({required this.number, required this.isLocked});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isLocked
        ? theme.colorScheme.onSurface.withValues(alpha: 0.3)
        : theme.colorScheme.primary;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
