import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

import "../models/chat_message.dart";
import "../models/conversation.dart";
import "conductor_supabase.dart";
import "local_keys.dart";
import "sync_failure.dart";

class HistorySnapshot {
  const HistorySnapshot({required this.conversations, this.syncFailed = false});

  final List<Conversation> conversations;
  final bool syncFailed;
}

class HistoryStore {
  const HistoryStore();

  Future<HistorySnapshot> load() async {
    await ConductorSupabase.claimLocalKeys(LocalKeys.userScoped);
    final local = await _loadLocal();
    try {
      final remote = await _loadRemote();
      if (remote != null) {
        if (remote.isEmpty && local.isNotEmpty) {
          await _saveRemote(local);
          return HistorySnapshot(conversations: local);
        }
        await _saveLocal(remote);
        return HistorySnapshot(conversations: remote);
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
      ConductorSupabase.localKey(LocalKeys.conversations),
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
      ConductorSupabase.localKey(LocalKeys.conversations),
      jsonEncode(conversations.map((item) => item.toJson()).toList()),
    );
  }

  Future<List<Conversation>?> _loadRemote() async {
    final client = ConductorSupabase.client;
    final userId = ConductorSupabase.userId;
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
              title: row["title"] as String? ?? "Conductor",
              language: row["language"] == "es" ? "es" : "pt",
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
    final client = ConductorSupabase.client;
    final userId = ConductorSupabase.userId;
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
