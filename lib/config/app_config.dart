import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/models/game_mode.dart';

/// Loads and provides access to the stage configurations.
///
/// Stage configs are loaded from `assets/config/stages.json`.
class AppConfig {
  final List<StageConfig> _stages;

  AppConfig._(this._stages);

  /// Loads the app configuration from bundled assets.
  static Future<AppConfig> load() async {
    final jsonStr = await rootBundle.loadString('assets/config/stages.json');
    final List<dynamic> jsonList = jsonDecode(jsonStr);
    final stages = jsonList.map((e) => StageConfig.fromJson(e)).toList()
      ..sort((a, b) => a.stageNumber.compareTo(b.stageNumber));
    return AppConfig._(stages);
  }

  /// Returns all stage configs.
  List<StageConfig> get stages => _stages;

  /// Returns the total number of stages.
  int get stageCount => _stages.length;

  /// Gets a stage config by its stage number (1-indexed). Generates challenges if > 10.
  StageConfig getStage(int stageNumber) {
    if (stageNumber <= _stages.length) {
      return _stages.firstWhere(
        (s) => s.stageNumber == stageNumber,
        orElse: () => _stages.last,
      );
    } else {
      // Procedural Challenge Stages
      final modes = [GameMode.basic, GameMode.synonym, GameMode.antonym, GameMode.concept];
      final mode = modes[(stageNumber - 1) % modes.length];
      return StageConfig(
        stageNumber: stageNumber,
        mode: mode,
        type: GameType.challenge,
        timeLimitSeconds: 30, // 30 seconds for a single stage beyond 10
        maxIncorrectSubmissions: 3,
      );
    }
  }

  StageConfig get survivalConfig {
    return const StageConfig(
      stageNumber: 0, // Special modes use 0
      mode: GameMode.basic,
      type: GameType.survival,
      timeLimitSeconds: 60,
      maxIncorrectSubmissions: 999,
    );
  }

  StageConfig get dailyChallengeConfig {
    return const StageConfig(
      stageNumber: 0,
      mode: GameMode.concept,
      type: GameType.daily,
      timeLimitSeconds: 60,
      maxIncorrectSubmissions: 3,
    );
  }

  /// Returns the stage config for a given index (0-indexed).
  StageConfig stageAt(int index) => _stages[index];
}

/// Provider for the app config.
final appConfigProvider = FutureProvider<AppConfig>((ref) => AppConfig.load());
