import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

import "../core/locale_config.dart";
import "../models/chat_message.dart";
import "../models/conversation.dart";
import "elpis_supabase.dart";
import "local_keys.dart";
import "sync_failure.dart";

class HistorySnapshot {
  const HistorySnapshot({required this.conversations, this.syncFailed = false});

  final List<Conversation> conversations;
  final bool syncFailed;
}

List<Conversation> mergeConversationHistory(
  List<Conversation> local,
  List<Conversation> remote,
) {
  final merged = <String, Conversation>{
    for (final conversation in remote) conversation.id: conversation,
  };
  for (final localConversation in local) {
    final remoteConversation = merged[localConversation.id];
    if (remoteConversation == null) {
      merged[localConversation.id] = localConversation;
      continue;
    }
    final messages = <String, ChatMessage>{
      for (final message in remoteConversation.messages) message.id: message,
    };
    for (final message in localConversation.messages) {
      messages.putIfAbsent(message.id, () => message);
    }
    final sorted = messages.values.toList()..sort(compareChatMessages);
    final newer =
        localConversation.updatedAt.isAfter(remoteConversation.updatedAt)
        ? localConversation
        : remoteConversation;
    merged[localConversation.id] = newer.copyWith(messages: sorted);
  }
  final result = merged.values.toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return result;
}

bool conversationHistoryNeedsUpload(
  List<Conversation> merged,
  List<Conversation> remote,
) {
  final remoteById = {
    for (final conversation in remote) conversation.id: conversation,
  };
  for (final conversation in merged) {
    final remoteConversation = remoteById[conversation.id];
    if (remoteConversation == null) return true;
    final remoteIds = remoteConversation.messages
        .map((message) => message.id)
        .toSet();
    if (conversation.messages.any(
      (message) => !remoteIds.contains(message.id),
    )) {
      return true;
    }
  }
  return false;
}

class HistoryStore {
  const HistoryStore();

  Future<HistorySnapshot> load() async {
    await ElpisSupabase.claimLocalKeys(LocalKeys.userScoped);
    final local = await _loadLocal();
    try {
      final remote = await _loadRemote();
      if (remote != null) {
        final merged = mergeConversationHistory(local, remote);
        var syncFailed = false;
        if (conversationHistoryNeedsUpload(merged, remote)) {
          try {
            await _saveRemote(merged);
          } on SyncFailure {
            syncFailed = true;
          }
        }
        await _saveLocal(merged);
        return HistorySnapshot(conversations: merged, syncFailed: syncFailed);
      }
      return HistorySnapshot(conversations: local);
    } on SyncFailure {
      return HistorySnapshot(conversations: local, syncFailed: true);
    }
  }

  Future<void> save(List<Conversation> conversations) async {
    await _saveLocal(conversations);
    await _saveRemote(conversations);
  }

  Future<List<Conversation>> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(
      ElpisSupabase.localKey(LocalKeys.conversations),
    );
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((item) => Conversation.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _saveLocal(List<Conversation> conversations) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      ElpisSupabase.localKey(LocalKeys.conversations),
      jsonEncode(conversations.map((item) => item.toJson()).toList()),
    );
  }

  Future<List<Conversation>?> _loadRemote() async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) return null;
    try {
      final conversationRows = await client
          .from("conversations")
          .select()
          .eq("user_id", userId)
          .order("updated_at", ascending: false);
      final messageRows = await client
          .from("messages")
          .select()
          .eq("user_id", userId)
          .order("created_at", ascending: true);
      final messagesByConversation = <String, List<ChatMessage>>{};
      for (final row in messageRows) {
        final conversationId = row["conversation_id"] as String?;
        if (conversationId == null) continue;
        final payload = row["payload"] is Map
            ? Map<String, dynamic>.from(row["payload"] as Map)
            : <String, dynamic>{};
        messagesByConversation
            .putIfAbsent(conversationId, () => [])
            .add(
              ChatMessage.fromJson({
                "id": row["id"],
                "role": row["role"],
                "text": row["body"],
                "createdAt": row["created_at"]?.toString(),
                ...payload,
              }),
            );
      }
      for (final messages in messagesByConversation.values) {
        messages.sort(compareChatMessages);
      }
      return conversationRows
          .map(
            (row) => Conversation(
              id: row["id"] as String,
              title: row["title"] as String? ?? "Elpis",
              language: LocaleConfig.normalize(row["language"] as String?),
              updatedAt:
                  DateTime.tryParse(row["updated_at"] as String? ?? "") ??
                  DateTime.now(),
              messages: messagesByConversation[row["id"]] ?? const [],
            ),
          )
          .toList();
    } catch (_) {
      throw const SyncFailure();
    }
  }

  Future<void> _saveRemote(List<Conversation> conversations) async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) return;
    try {
      final existing = await client
          .from("conversations")
          .select("id")
          .eq("user_id", userId);
      final keep = conversations.map((item) => item.id).toSet();
      for (final row in existing) {
        final id = row["id"] as String?;
        if (id != null && !keep.contains(id)) {
          await client.from("conversations").delete().eq("id", id);
        }
      }
      if (conversations.isEmpty) return;
      await client
          .from("conversations")
          .upsert(
            conversations
                .map(
                  (item) => {
                    "id": item.id,
                    "user_id": userId,
                    "title": item.title,
                    "language": item.language,
                    "updated_at": item.updatedAt.toUtc().toIso8601String(),
                  },
                )
                .toList(),
          );
      final messages = <Map<String, dynamic>>[];
      for (final conversation in conversations) {
        for (final message in conversation.messages) {
          messages.add({
            "id": message.id,
            "conversation_id": conversation.id,
            "user_id": userId,
            "role": message.role == MessageRole.user ? "user" : "assistant",
            "body": message.text,
            "payload": {
              "nextSteps": message.nextSteps,
              "englishScript": message.englishScript,
              "suggestions": message.suggestions,
              "intent": message.intent,
              "language": message.language,
              "state": message.state,
            },
            "created_at": message.createdAt.toUtc().toIso8601String(),
          });
        }
      }
      if (messages.isNotEmpty) {
        await client.from("messages").upsert(messages);
      }
    } catch (_) {
      throw const SyncFailure();
    }
  }
}
