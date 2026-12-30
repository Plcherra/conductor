import "../core/locale_config.dart";
import "chat_message.dart";

class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.language,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  final String title;
  final String language;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  Conversation copyWith({
    String? title,
    String? language,
    DateTime? updatedAt,
    List<ChatMessage>? messages,
  }) {
    return Conversation(
      id: id,
      title: title ?? this.title,
      language: language ?? this.language,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "language": language,
    "updatedAt": updatedAt.toIso8601String(),
    "messages": messages.map((message) => message.toJson()).toList(),
  };

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json["id"] as String,
      title: json["title"] as String? ?? "Elpis",
      language: LocaleConfig.normalize(json["language"] as String?),
      updatedAt:
          DateTime.tryParse(json["updatedAt"] as String? ?? "") ??
          DateTime.now(),
      messages: _sortedMessages(json["messages"]),
    );
  }

  static List<ChatMessage> _sortedMessages(Object? raw) {
    final messages = (raw as List? ?? [])
        .whereType<Map>()
        .map((item) => ChatMessage.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    messages.sort(compareChatMessages);
    return messages;
  }
}
