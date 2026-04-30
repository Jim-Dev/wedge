import 'package:flutter_test/flutter_test.dart';
import 'package:wenge/data/word_entry.dart';

void main() {
  group('WordEntry', () {
    test('creates from json correctly', () {
      final json = {
        'word': 'BIRCH',
        'synonyms': ['tree', 'sapling'],
        'antonyms': ['oak'],
        'definition': 'tree of whiteish wood, tall',
        'concepts': ['tree', 'nature'],
      };

      final entry = WordEntry.fromJson(json);

      expect(entry.word, 'BIRCH');
      expect(entry.synonyms, contains('TREE'));
      expect(entry.antonyms, contains('OAK'));
      expect(entry.definition, 'tree of whiteish wood, tall');
      expect(entry.concepts, contains('TREE'));
    });

    test('handles missing optional fields', () {
      final json = {'word': 'TEST'};

      final entry = WordEntry.fromJson(json);

      expect(entry.word, 'TEST');
      expect(entry.synonyms, isEmpty);
      expect(entry.antonyms, isEmpty);
      expect(entry.definition, isNull);
      expect(entry.concepts, isEmpty);
    });

    test('converts to json correctly', () {
      const entry = WordEntry(
        word: 'APPLE',
        synonyms: ['fruit'],
        concepts: ['food'],
      );

      final json = entry.toJson();

      expect(json['word'], 'APPLE');
      expect(json['synonyms'], contains('fruit'));
      expect(json['concepts'], contains('food'));
    });

    test('equality works correctly', () {
      const entry1 = WordEntry(word: 'TEST');
      const entry2 = WordEntry(word: 'TEST');

      expect(entry1, equals(entry2));
    });
  });
}
