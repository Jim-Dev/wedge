/// Represents a single word entry with its linguistic relationships.
///
/// Used as the data model for the bundled word dataset.
/// All fields except [word] are optional to support partial entries.
class WordEntry {
  final String word;
  final List<String> synonyms;
  final List<String> antonyms;
  final String? definition;
  final List<String> concepts;

  const WordEntry({
    required this.word,
    this.synonyms = const [],
    this.antonyms = const [],
    this.definition,
    this.concepts = const [],
  });

  /// Creates a [WordEntry] from a JSON map.
  factory WordEntry.fromJson(Map<String, dynamic> json) {
    return WordEntry(
      word: (json['word'] as String).toUpperCase(),
      synonyms: _parseStringList(json['synonyms']),
      antonyms: _parseStringList(json['antonyms']),
      definition: json['definition'] as String?,
      concepts: _parseStringList(json['concepts']),
    );
  }

  /// Converts this [WordEntry] to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'word': word,
      if (synonyms.isNotEmpty) 'synonyms': synonyms,
      if (antonyms.isNotEmpty) 'antonyms': antonyms,
      if (definition != null) 'definition': definition,
      if (concepts.isNotEmpty) 'concepts': concepts,
    };
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value.map((e) => (e as String).toUpperCase()).toList();
    }
    return const [];
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordEntry &&
          word == other.word &&
          _listEquals(synonyms, other.synonyms) &&
          _listEquals(antonyms, other.antonyms) &&
          definition == other.definition &&
          _listEquals(concepts, other.concepts);

  @override
  int get hashCode => Object.hash(
        word,
        Object.hashAll(synonyms),
        Object.hashAll(antonyms),
        definition,
        Object.hashAll(concepts),
      );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
