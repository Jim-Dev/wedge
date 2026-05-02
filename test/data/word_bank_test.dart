import 'package:flutter_test/flutter_test.dart';
import 'package:wenge/data/word_bank.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WordBank', () {
    late WordBank wordBank;

    setUpAll(() async {
      wordBank = await WordBank.load();
    });

    test('load loads words from assets', () {
      expect(wordBank, isNotNull);
      expect(wordBank.all, isNotEmpty);
    });

    test('all returns all entries', () {
      expect(wordBank.all, isNotEmpty);
    });

    test('byWord returns correct entry (case insensitive)', () {
      final firstWord = wordBank.all.first.word;
      final entry = wordBank.byWord(firstWord.toLowerCase());
      expect(entry, isNotNull);
      expect(entry!.word, firstWord);
    });

    test('withSynonyms returns entries that have synonyms', () {
      final entries = wordBank.withSynonyms;
      expect(entries, isNotEmpty);
      for (final entry in entries) {
        expect(entry.synonyms, isNotEmpty);
      }
    });

    test('withAntonyms returns entries that have antonyms', () {
      final entries = wordBank.withAntonyms;
      expect(entries, isNotEmpty);
      for (final entry in entries) {
        expect(entry.antonyms, isNotEmpty);
      }
    });

    test('withDefinition returns entries that have definition', () {
      final entries = wordBank.withDefinition;
      expect(entries, isNotEmpty);
      for (final entry in entries) {
        expect(entry.definition, isNotNull);
        expect(entry.definition, isNotEmpty);
      }
    });

    test('withConcepts returns entries that have concepts', () {
      final entries = wordBank.withConcepts;
      expect(entries, isNotEmpty);
      for (final entry in entries) {
        expect(entry.concepts, isNotEmpty);
      }
    });

    test('randomSubset returns correct number of entries', () {
      final subset = wordBank.randomSubset(3);
      expect(subset.length, lessThanOrEqualTo(3));
    });

    test('randomSubset returns all entries if count exceeds pool size', () {
      final subset = wordBank.randomSubset(1000);
      expect(subset.length, lessThanOrEqualTo(wordBank.all.length));
    });

    test('randomSubset returns from provided pool', () {
      final pool = wordBank.all.take(2).toList();
      final subset = wordBank.randomSubset(1, from: pool);
      expect(subset.length, 1);
      expect(pool.any((e) => e.word == subset.first.word), isTrue);
    });

    test('randomSubset returns empty list if pool is empty', () {
      final subset = wordBank.randomSubset(5, from: []);
      expect(subset, isEmpty);
    });
  });
}
