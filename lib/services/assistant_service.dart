import "dart:convert";

import "package:supabase_flutter/supabase_flutter.dart";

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
    this.forceLiveChat = false,
  }) : _mock = mock ?? const MockAssistant();

  final MockAssistant _mock;
  final bool forceLiveChat;

  bool get usesRemote => usesLiveChat;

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

    return _mock.respond(
      message: message,
      language: language,
      history: history,
      profileState: profileState,
      dialect: dialect,
      countryCode: countryCode,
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
