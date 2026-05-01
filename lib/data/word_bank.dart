import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:wenge/data/word_entry.dart';

/// Loads and provides access to the bundled word dataset.
///
/// Words are loaded from `assets/data/words.json` and indexed for fast lookup.
class WordBank {
  final List<WordEntry> _entries;
  final Map<String, WordEntry> _byWord;

  WordBank._(this._entries) : _byWord = {for (final e in _entries) e.word: e};

  static Future<WordBank> load({String localeCode = 'en'}) async {
    final path = localeCode == 'en' ? 'assets/data/words.json' : 'assets/data/words_$localeCode.json';
    final jsonStr = await rootBundle.loadString(path);
    final List<dynamic> jsonList = jsonDecode(jsonStr);
    final entries = jsonList.map((e) => WordEntry.fromJson(e)).toList();
    return WordBank._(entries);
  }

  /// Returns all word entries.
  List<WordEntry> get all => _entries;

  /// Finds a [WordEntry] by its exact word (case-insensitive).
  WordEntry? byWord(String word) => _byWord[word.toUpperCase()];

  /// Returns entries that contain at least one of the given concepts.
  List<WordEntry> byConcept(String concept) {
    final lower = concept.toLowerCase();
    return _entries
        .where((e) => e.concepts.any((c) => c.toLowerCase() == lower))
        .toList();
  }

  /// Returns entries that have synonyms.
  List<WordEntry> get withSynonyms =>
      _entries.where((e) => e.synonyms.isNotEmpty).toList();

  /// Returns entries that have antonyms.
  List<WordEntry> get withAntonyms =>
      _entries.where((e) => e.antonyms.isNotEmpty).toList();

  /// Returns entries that have a definition.
  List<WordEntry> get withDefinition =>
      _entries.where((e) => e.definition != null && e.definition!.isNotEmpty).toList();

  /// Returns entries that have concepts.
  List<WordEntry> get withConcepts =>
      _entries.where((e) => e.concepts.isNotEmpty).toList();

  /// Returns a random subset of entries, limited by [count].
  List<WordEntry> randomSubset(int count, {List<WordEntry>? from}) {
    final pool = from ?? _entries;
    if (pool.length <= count) return List.from(pool);
    final shuffled = List<WordEntry>.from(pool)..shuffle();
    return shuffled.take(count).toList();
  }
}
