import "dart:convert";

import "package:http/http.dart" as http;

import "../core/config.dart";
import "../models/assistant_reply.dart";
import "../models/chat_message.dart";
import "mock_assistant.dart";

/// Talks to the Conductor backend when [AppConfig.apiBaseUrl] is set.
/// Falls back to the in-app mock assistant so the prototype always works.
class AssistantService {
  AssistantService({MockAssistant? mock, http.Client? client, String? baseUrl})
    : _mock = mock ?? const MockAssistant(),
      _client = client ?? http.Client(),
      _baseUrl = (baseUrl ?? AppConfig.apiBaseUrl).trim();

  final MockAssistant _mock;
  final http.Client _client;
  final String _baseUrl;

  bool get usesRemote => _baseUrl.isNotEmpty;

  Future<AssistantReply> send({
    required String message,
    required String language,
    required List<ChatMessage> history,
    String? profileState,
    String? dialect,
    String? countryCode,
  }) async {
    if (!usesRemote) {
      return _mock.respond(
        message: message,
        language: language,
        history: history,
        profileState: profileState,
        dialect: dialect,
        countryCode: countryCode,
      );
    }

    try {
      final response = await _client
          .post(
            Uri.parse("$_baseUrl/api/chat"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "message": message,
              "language": language,
              "profileState": profileState,
              "dialect": dialect,
              "countryCode": countryCode,
              "history": history
                  .map(
                    (item) => {
                      "role": item.role.name,
                      "content": item.text,
                      "reply": item.isUser ? null : item.text,
                      "englishScript": item.englishScript,
                    },
                  )
                  .toList(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return AssistantReply.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
    } catch (_) {
      // Fall through to the local assistant.
    }

    final fallback = await _mock.respond(
      message: message,
      language: language,
      history: history,
      profileState: profileState,
      dialect: dialect,
      countryCode: countryCode,
    );
    return AssistantReply(
      language: fallback.language,
      intent: fallback.intent,
      reply: fallback.reply,
      nextSteps: fallback.nextSteps,
      englishScript: fallback.englishScript,
      suggestions: fallback.suggestions,
      source: "mock-fallback",
      warning: language == "es"
          ? "El servidor no respondió. Conductor usó el asistente local."
          : "O servidor não respondeu. O Conductor usou o assistente local.",
    );
  }
}
