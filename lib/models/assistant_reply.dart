import "../core/locale_config.dart";

class AssistantReply {
  const AssistantReply({
    required this.language,
    required this.intent,
    required this.reply,
    required this.nextSteps,
    required this.suggestions,
    required this.source,
    this.englishScript,
    this.warning,
    this.state,
    this.assistantMessageId,
  });

  final String language;
  final String intent;
  final String reply;
  final List<String> nextSteps;
  final String? englishScript;
  final List<String> suggestions;
  final String source;
  final String? warning;
  final String? state;
  final String? assistantMessageId;

  factory AssistantReply.fromJson(Map<String, dynamic> json) {
    return AssistantReply(
      language: LocaleConfig.normalize(json["language"] as String?),
      intent: (json["intent"] as String?) ?? "general_help",
      reply: (json["reply"] as String?) ?? "",
      nextSteps: _stringList(json["nextSteps"]),
      englishScript: json["englishScript"] as String?,
      suggestions: _stringList(json["suggestions"]),
      source: (json["source"] as String?) ?? "remote",
      warning: json["warning"] as String?,
      state: json["state"] as String?,
      assistantMessageId: json["assistantMessageId"] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    "language": language,
    "intent": intent,
    "reply": reply,
    "nextSteps": nextSteps,
    "englishScript": englishScript,
    "suggestions": suggestions,
    "source": source,
    "warning": warning,
    "state": state,
    "assistantMessageId": assistantMessageId,
  };

  static List<String> _stringList(Object? value) {
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList();
  }
}
