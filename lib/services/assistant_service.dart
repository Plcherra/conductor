import "dart:convert";

import "package:http/http.dart" as http;
import "package:supabase_flutter/supabase_flutter.dart";

import "../core/config.dart";
import "../core/locale_config.dart";
import "../l10n/strings.dart";
import "../models/assistant_reply.dart";
import "../models/chat_message.dart";
import "detect.dart";
import "elpis_supabase.dart";
import "mock_assistant.dart";

class ChatFailure implements Exception {
  const ChatFailure(this.code);

  final String code;
}

/// Signed-in users talk to the `chat` Edge Function.
/// Tests and unsigned local runs keep the in-app mock assistant.
class AssistantService {
  AssistantService({
    MockAssistant? mock,
    http.Client? client,
    String? baseUrl,
    this.forceLiveChat = false,
  }) : _mock = mock ?? const MockAssistant(),
       _client = client ?? http.Client(),
       _baseUrl = (baseUrl ?? AppConfig.apiBaseUrl).trim();

  final MockAssistant _mock;
  final http.Client _client;
  final String _baseUrl;
  final bool forceLiveChat;

  bool get usesRemote => usesLiveChat || _baseUrl.isNotEmpty;

  bool get usesLiveChat => forceLiveChat || ElpisSupabase.ready;

  Future<AssistantReply> send({
    required String message,
    required String language,
    required List<ChatMessage> history,
    String? conversationId,
    String? userMessageId,
    String? assistantMessageId,
    String? profileState,
    String? dialect,
    String? countryCode,
    String? gmailMessageId,
    String? taskPlanId,
  }) async {
    if (usesLiveChat) {
      return _sendLive(
        message: message,
        language: language,
        conversationId: conversationId,
        userMessageId: userMessageId,
        assistantMessageId: assistantMessageId,
        profileState: profileState,
        gmailMessageId: gmailMessageId,
        taskPlanId: taskPlanId,
      );
    }

    if (_baseUrl.isEmpty) {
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
      warning: l10nFor(LocaleConfig.normalize(language)).serverFallback,
    );
  }

  Future<AssistantReply> _sendLive({
    required String message,
    required String language,
    String? conversationId,
    String? userMessageId,
    String? assistantMessageId,
    String? profileState,
    String? gmailMessageId,
    String? taskPlanId,
  }) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      throw const ChatFailure("failed");
    }
    try {
      final response = await client.functions.invoke(
        "chat",
        body: {
          "message": message,
          "conversationId": conversationId,
          "userMessageId": userMessageId,
          "assistantMessageId": assistantMessageId,
          if (gmailMessageId != null && gmailMessageId.isNotEmpty)
            "gmailMessageId": gmailMessageId,
          if (taskPlanId != null && taskPlanId.isNotEmpty) "taskPlanId": taskPlanId,
        },
      );
      final data = _asMap(response.data);
      final error = data["error"] as String?;
      if (error != null) {
        throw ChatFailure(error);
      }
      final reply = AssistantReply.fromJson({
        ...data,
        "language": data["language"] ?? language,
        "intent": detectIntent(message),
        "state": profileState,
        "source": data["source"] ?? "grok",
        "assistantMessageId": data["assistantMessageId"] ?? assistantMessageId,
      });
      if (reply.reply.trim().isEmpty) {
        throw const ChatFailure("failed");
      }
      return reply;
    } on ChatFailure {
      rethrow;
    } on FunctionException catch (error) {
      throw ChatFailure(_codeFromDetails(error.details) ?? "failed");
    } catch (_) {
      throw const ChatFailure("failed");
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.isNotEmpty) {
      final decoded = jsonDecode(data);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{};
  }

  String? _codeFromDetails(Object? details) {
    if (details is Map && details["error"] is String) {
      return details["error"] as String;
    }
    if (details is String && details.isNotEmpty) {
      try {
        final decoded = jsonDecode(details);
        if (decoded is Map && decoded["error"] is String) {
          return decoded["error"] as String;
        }
      } catch (_) {}
    }
    return null;
  }
}
