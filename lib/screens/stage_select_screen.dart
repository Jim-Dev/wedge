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
          final unlockedStages = ref.watch(progressProvider);
          return _StageList(config: config, unlockedStages: unlockedStages);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _StageList extends StatelessWidget {
  final AppConfig config;
  final int unlockedStages;

  const _StageList({required this.config, required this.unlockedStages});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: config.stageCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final stage = config.stageAt(index);
        return _StageCard(stage: stage, unlockedStages: unlockedStages);
      },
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
                      'STAGE ${stage.stageNumber}',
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
