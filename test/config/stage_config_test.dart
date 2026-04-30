import 'package:flutter_test/flutter_test.dart';
import 'package:wenge/config/stage_config.dart';
import 'package:wenge/models/game_mode.dart';

void main() {
  group('StageConfig', () {
    test('creates from json correctly', () {
      final json = {
        'stage': 1,
        'mode': 'basic',
        'timeLimit': 120,
        'maxIncorrect': 5,
      };

      final config = StageConfig.fromJson(json);

      expect(config.stageNumber, 1);
      expect(config.mode, GameMode.basic);
      expect(config.timeLimitSeconds, 120);
      expect(config.maxIncorrectSubmissions, 5);
    });

    test('converts to json correctly', () {
      const config = StageConfig(
        stageNumber: 2,
        mode: GameMode.synonym,
        timeLimitSeconds: 100,
        maxIncorrectSubmissions: 4,
      );

      final json = config.toJson();

      expect(json['stage'], 2);
      expect(json['mode'], 'synonym');
      expect(json['timeLimit'], 100);
      expect(json['maxIncorrect'], 4);
    });

    test('supports optional fields', () {
      final json = {
        'stage': 3,
        'mode': 'definition',
        'timeLimit': 90,
        'maxIncorrect': 4,
      };

      final config = StageConfig.fromJson(json);

      expect(config.boardSize, isNull);
      expect(config.maxWords, isNull);
      expect(config.wordPoolFilter, isNull);
    });

    test('equality works correctly', () {
      const config1 = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 120,
        maxIncorrectSubmissions: 5,
      );

      const config2 = StageConfig(
        stageNumber: 1,
        mode: GameMode.basic,
        timeLimitSeconds: 120,
        maxIncorrectSubmissions: 5,
      );

      expect(config1, equals(config2));
      expect(config1.hashCode, equals(config2.hashCode));
    });
  });
}
