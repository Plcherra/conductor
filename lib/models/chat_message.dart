enum MessageRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
    this.nextSteps = const [],
    this.englishScript,
    this.suggestions = const [],
    this.intent,
    this.language,
    this.state,
  });

  final String id;
  final MessageRole role;
  final String text;
  final DateTime createdAt;
  final List<String> nextSteps;
  final String? englishScript;
  final List<String> suggestions;
  final String? intent;
  final String? language;
  final String? state;

  bool get isUser => role == MessageRole.user;

  Map<String, dynamic> toJson() => {
    "id": id,
    "role": role.name,
    "text": text,
    "createdAt": createdAt.toIso8601String(),
    "nextSteps": nextSteps,
    "englishScript": englishScript,
    "suggestions": suggestions,
    "intent": intent,
    "language": language,
    "state": state,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json["id"] as String,
      role: json["role"] == "user" ? MessageRole.user : MessageRole.assistant,
      text: json["text"] as String? ?? "",
      createdAt:
          DateTime.tryParse(json["createdAt"]?.toString() ?? "") ??
          DateTime.now(),
      nextSteps:
          (json["nextSteps"] as List?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      englishScript: json["englishScript"] as String?,
      suggestions:
          (json["suggestions"] as List?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      intent: json["intent"] as String?,
      language: json["language"] as String?,
      state: json["state"] as String?,
    );
  }
}

int compareChatMessages(ChatMessage a, ChatMessage b) {
  final byTime = a.createdAt.compareTo(b.createdAt);
  if (byTime != 0) return byTime;
  if (a.isUser != b.isUser) return a.isUser ? -1 : 1;
  return a.id.compareTo(b.id);
}
