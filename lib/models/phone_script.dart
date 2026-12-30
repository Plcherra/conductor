class PhonePhrase {
  const PhonePhrase({required this.english, required this.translation});

  final String english;
  final String translation;

  factory PhonePhrase.fromJson(Map<String, dynamic> json) {
    return PhonePhrase(
      english: json["english"] as String? ?? "",
      translation: json["translation"] as String? ?? "",
    );
  }
}

class PhoneQuestion {
  const PhoneQuestion({
    required this.question,
    required this.answerEnglish,
    required this.answerTranslation,
  });

  final String question;
  final String answerEnglish;
  final String answerTranslation;

  factory PhoneQuestion.fromJson(Map<String, dynamic> json) {
    return PhoneQuestion(
      question: json["question"] as String? ?? "",
      answerEnglish:
          json["answerEnglish"] as String? ??
          json["answer_english"] as String? ??
          "",
      answerTranslation:
          json["answerTranslation"] as String? ??
          json["answer_translation"] as String? ??
          "",
    );
  }
}

class PhoneTurn {
  const PhoneTurn({
    required this.speaker,
    required this.english,
    this.translation = "",
  });

  final String speaker;
  final String english;
  final String translation;

  bool get fromUser => speaker == "you";

  factory PhoneTurn.fromJson(Map<String, dynamic> json) {
    return PhoneTurn(
      speaker: json["speaker"] as String? ?? "them",
      english: json["english"] as String? ?? "",
      translation: json["translation"] as String? ?? "",
    );
  }
}

class PhoneScript {
  const PhoneScript({
    required this.title,
    required this.englishScript,
    required this.translation,
    required this.keyPhrases,
    required this.likelyQuestions,
    required this.practiceTurns,
    this.language = "pt",
    this.source = "local",
  });

  final String title;
  final String englishScript;
  final String translation;
  final List<PhonePhrase> keyPhrases;
  final List<PhoneQuestion> likelyQuestions;
  final List<PhoneTurn> practiceTurns;
  final String language;
  final String source;

  factory PhoneScript.fromJson(Map<String, dynamic> json) {
    return PhoneScript(
      title: json["title"] as String? ?? "",
      englishScript:
          json["englishScript"] as String? ??
          json["english_script"] as String? ??
          "",
      translation: json["translation"] as String? ?? "",
      keyPhrases: _maps(json["keyPhrases"] ?? json["key_phrases"])
          .map(PhonePhrase.fromJson)
          .toList(),
      likelyQuestions: _maps(json["likelyQuestions"] ?? json["likely_questions"])
          .map(PhoneQuestion.fromJson)
          .toList(),
      practiceTurns: _maps(json["practiceTurns"] ?? json["practice_turns"])
          .map(PhoneTurn.fromJson)
          .toList(),
      language: json["language"] as String? ?? "pt",
      source: json["source"] as String? ?? "local",
    );
  }

  static List<Map<String, dynamic>> _maps(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
