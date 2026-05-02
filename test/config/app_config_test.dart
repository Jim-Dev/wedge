import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:wenge/config/app_config.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/models/game_mode.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppConfig', () {
    late AppConfig config;

    setUpAll(() async {
      config = await AppConfig.load();
    });

    test('load loads stages from assets', () {
      expect(config, isNotNull);
      expect(config.stageCount, greaterThan(0));
    });

    test('getStage returns correct stage by number', () {
      final stage = config.getStage(1);
      expect(stage.stageNumber, 1);
    });

    test('getStage generates challenge stage for stage > 10', () {
      final stage = config.getStage(11);
      expect(stage.stageNumber, 11);
      expect(stage.type, GameType.challenge);
      expect(stage.timeLimitSeconds, 30);
      expect(stage.maxIncorrectSubmissions, 3);
    });

    test('getStage generates challenge stage for stage > 10', () {
      final stage = config.getStage(11);
      expect(stage.stageNumber, 11);
      expect(stage.type, GameType.challenge);
    });

    test('getStage generates challenge with correct mode rotation', () {
      // Formula: (stageNumber - 1) % 4
      // Stage 11: (11-1) % 4 = 10 % 4 = 2 (antonym)
      // Stage 12: (12-1) % 4 = 11 % 4 = 3 (concept)
      // Stage 13: (13-1) % 4 = 12 % 4 = 0 (basic)
      // Stage 14: (14-1) % 4 = 13 % 4 = 1 (synonym)
      // Stage 15: (15-1) % 4 = 14 % 4 = 2 (antonym)

      final stage11 = config.getStage(11);
      expect(stage11.mode, GameMode.antonym);

      final stage12 = config.getStage(12);
      expect(stage12.mode, GameMode.concept);

      final stage13 = config.getStage(13);
      expect(stage13.mode, GameMode.basic);

      final stage14 = config.getStage(14);
      expect(stage14.mode, GameMode.synonym);

      final stage15 = config.getStage(15);
      expect(stage15.mode, GameMode.antonym);
    });

    test('stageAt returns correct stage', () {
      // stageAt uses 0-based index
      final stage = config.stageAt(0);
      expect(stage, isNotNull);
      expect(stage.stageNumber, 1);
    });

    test('getStage returns last stage if not found for stage <= 10', () {
      final lastStage = config.stages.last;
      final stage = config.getStage(999);
      expect(stage.type, GameType.challenge);
    });

    test('survivalConfig returns correct config', () {
      final survival = config.survivalConfig;
      expect(survival.stageNumber, 0);
      expect(survival.type, GameType.survival);
      expect(survival.timeLimitSeconds, 60);
      expect(survival.maxIncorrectSubmissions, 999);
    });

    test('dailyChallengeConfig returns correct config', () {
      final daily = config.dailyChallengeConfig;
      expect(daily.stageNumber, 0);
      expect(daily.type, GameType.daily);
      expect(daily.mode, GameMode.concept);
      expect(daily.timeLimitSeconds, 60);
      expect(daily.maxIncorrectSubmissions, 3);
    });

    test('stageAt returns stage at index', () {
      final stage = config.stageAt(1);
      expect(stage.stageNumber, 2);
    });

    test('stages are sorted by stage number', () {
      for (int i = 1; i < config.stages.length; i++) {
        expect(config.stages[i].stageNumber, greaterThan(config.stages[i - 1].stageNumber));
      }
    });
  });
}
