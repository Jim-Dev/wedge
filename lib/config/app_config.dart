import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/config/stage_config.dart';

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

  /// Gets a stage config by its stage number (1-indexed).
  StageConfig getStage(int stageNumber) {
    return _stages.firstWhere(
      (s) => s.stageNumber == stageNumber,
      orElse: () => throw ArgumentError('Stage $stageNumber not found'),
    );
  }

  /// Returns the stage config for a given index (0-indexed).
  StageConfig stageAt(int index) => _stages[index];
}

/// Provider for the app config.
final appConfigProvider = FutureProvider<AppConfig>((ref) => AppConfig.load());
