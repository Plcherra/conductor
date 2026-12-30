import "dart:convert";

import "calendar_service.dart";
import "elpis_supabase.dart";

class GmailMessage {
  const GmailMessage({
    required this.id,
    required this.from,
    required this.subject,
    this.snippet = "",
    this.date,
    this.body,
  });

  final String id;
  final String from;
  final String subject;
  final String snippet;
  final String? date;
  final String? body;

  factory GmailMessage.fromJson(Map<String, dynamic> json) {
    return GmailMessage(
      id: json["id"] as String? ?? "",
      from: json["from"] as String? ?? "",
      subject: json["subject"] as String? ?? "",
      snippet: json["snippet"] as String? ?? "",
      date: json["date"] as String?,
      body: json["body"] as String?,
    );
  }
}

class GmailSnapshot {
  const GmailSnapshot({
    required this.connected,
    required this.granted,
    this.email,
    this.messages = const [],
    this.failed = false,
  });

  final bool connected;
  final bool granted;
  final String? email;
  final List<GmailMessage> messages;
  final bool failed;
}

class GmailService {
  const GmailService();

  bool get available => ElpisSupabase.ready;

  Future<GmailSnapshot> load({String query = ""}) async {
    final client = ElpisSupabase.client;
    if (client == null || ElpisSupabase.userId == null) {
      return const GmailSnapshot(connected: false, granted: false);
    }

    var connected = false;
    var granted = false;
    String? email;
    try {
      final status = await client.rpc("google_connection_status");
      if (status is List && status.isNotEmpty) {
        final row = Map<String, dynamic>.from(status.first as Map);
        connected = true;
        email = row["google_email"] as String?;
        final scopes = (row["scopes"] as List? ?? const [])
            .map((item) => item.toString())
            .toList();
        granted = scopes.contains(gmailReadonlyScope);
      }
    } catch (_) {
      // Fall through to the Gmail function for connection state.
    }

    if (connected && !granted) {
      return GmailSnapshot(
        connected: true,
        granted: false,
        email: email,
      );
    }

    try {
      final response = await client.functions.invoke(
        "gmail-messages",
        body: {if (query.trim().isNotEmpty) "q": query.trim()},
      );
      final data = _asMap(response.data);
      final messages = (data["messages"] as List? ?? const [])
          .whereType<Map>()
          .map((item) => GmailMessage.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      return GmailSnapshot(
        connected: data["connected"] == true || connected,
        granted: data["granted"] == true || granted,
        email: (data["email"] as String?) ?? email,
        messages: messages,
        failed: data["error"] != null,
      );
    } catch (_) {
      return GmailSnapshot(
        connected: connected,
        granted: granted,
        email: email,
        failed: true,
      );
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
}
