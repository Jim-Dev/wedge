import 'package:flutter_test/flutter_test.dart';
import 'package:wenge/models/game_mode.dart';

void main() {
  group('GameMode', () {
    test('has correct values', () {
      expect(GameMode.values.length, 5);
      expect(GameMode.values, contains(GameMode.basic));
      expect(GameMode.values, contains(GameMode.synonym));
      expect(GameMode.values, contains(GameMode.antonym));
      expect(GameMode.values, contains(GameMode.definition));
      expect(GameMode.values, contains(GameMode.concept));
    });

    group('displayName', () {
      test('basic returns Basic', () {
        expect(GameMode.basic.displayName, 'Basic');
      });

      test('synonym returns Synonym', () {
        expect(GameMode.synonym.displayName, 'Synonym');
      });

      test('antonym returns Antonym', () {
        expect(GameMode.antonym.displayName, 'Antonym');
      });

      test('definition returns Definition', () {
        expect(GameMode.definition.displayName, 'Definition');
      });

      test('concept returns Concept', () {
        expect(GameMode.concept.displayName, 'Concept');
      });
    });

    group('description', () {
      test('basic returns correct description', () {
        expect(GameMode.basic.description, 'Find the word shown');
      });

      test('synonym returns correct description', () {
        expect(GameMode.synonym.description, 'Find a synonym of the shown word');
      });

      test('antonym returns correct description', () {
        expect(GameMode.antonym.description, 'Find an antonym of the shown word');
      });

      test('definition returns correct description', () {
        expect(GameMode.definition.description, 'Find the word matching the definition');
      });

      test('concept returns correct description', () {
        expect(GameMode.concept.description, 'Find a word belonging to the concept');
      });
    });
  });

  group('GameType', () {
    test('has correct values', () {
      expect(GameType.values.length, 4);
      expect(GameType.values, contains(GameType.standard));
      expect(GameType.values, contains(GameType.challenge));
      expect(GameType.values, contains(GameType.survival));
      expect(GameType.values, contains(GameType.daily));
    });

    group('displayName', () {
      test('standard returns Standard', () {
        expect(GameType.standard.displayName, 'Standard');
      });

      test('challenge returns Challenge', () {
        expect(GameType.challenge.displayName, 'Challenge');
      });

      test('survival returns Survival', () {
        expect(GameType.survival.displayName, 'Survival');
      });

      test('daily returns Daily Challenge', () {
        expect(GameType.daily.displayName, 'Daily Challenge');
      });
    });
  });
}
