class Vocabulary {
  int id;
  String word;
  String sentence;
  String? translation;
  String? partOfSpeech;
  List<String> additionalMeanings;
  List<String> derivations;
  DateTime createdAt;

  Vocabulary({
    required this.id,
    required this.word,
    required this.sentence,
    this.translation,
    this.partOfSpeech,
    this.additionalMeanings = const [],
    this.derivations = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'sentence': sentence,
      'translation': translation,
      'partOfSpeech': partOfSpeech,
      'additionalMeanings': additionalMeanings,
      'derivations': derivations,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Vocabulary.fromJson(Map<String, dynamic> json) {
    return Vocabulary(
      id: json['id'],
      word: json['word'],
      sentence: json['sentence'],
      translation: json['translation'],
      partOfSpeech: json['partOfSpeech'],
      additionalMeanings: json['additionalMeanings'] != null ? List<String>.from(json['additionalMeanings']) : [],
      derivations: json['derivations'] != null ? List<String>.from(json['derivations']) : [],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
