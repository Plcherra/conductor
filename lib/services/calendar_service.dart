import "../core/config.dart";
import "elpis_supabase.dart";
import "oauth_nonce_store.dart";

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.summary,
    this.start,
    this.end,
    this.location,
  });

  final String id;
  final String summary;
  final DateTime? start;
  final DateTime? end;
  final String? location;

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json["id"] as String? ?? "",
      summary: json["summary"] as String? ?? "",
      start: DateTime.tryParse(json["start"]?.toString() ?? ""),
      end: DateTime.tryParse(json["end"]?.toString() ?? ""),
      location: json["location"] as String?,
    );
  }
}

const gmailReadonlyScope = "https://www.googleapis.com/auth/gmail.readonly";

class CalendarSnapshot {
  const CalendarSnapshot({
    required this.connected,
    this.email,
    this.events = const [],
    this.failed = false,
    this.scopes = const [],
  });

  final bool connected;
  final String? email;
  final List<CalendarEvent> events;
  final bool failed;
  final List<String> scopes;

  bool get gmailGranted => scopes.contains(gmailReadonlyScope);
}

class CalendarService {
  const CalendarService({this.nonceStore = const OauthNonceStore()});

  final OauthNonceStore nonceStore;

  bool get available => ElpisSupabase.ready;

  Future<CalendarSnapshot> load() async {
    final client = ElpisSupabase.client;
    if (client == null || ElpisSupabase.userId == null) {
      return const CalendarSnapshot(connected: false);
    }

    var connected = false;
    String? email;
    var scopes = const <String>[];
    try {
      final status = await client.rpc("google_connection_status");
      if (status is List && status.isNotEmpty) {
        final row = Map<String, dynamic>.from(status.first as Map);
        connected = true;
        email = row["google_email"] as String?;
        scopes = (row["scopes"] as List? ?? const [])
            .map((item) => item.toString())
            .toList();
      }
    } catch (_) {
      // Fall through to the events function for connection state.
    }

    try {
      final response = await client.functions.invoke("calendar-events");
      final data = _asMap(response.data);
      final events = (data["events"] as List? ?? const [])
          .whereType<Map>()
          .map((item) => CalendarEvent.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      final eventConnected = data["connected"] == true || connected;
      final failed = data["error"] != null;
      return CalendarSnapshot(
        connected: eventConnected,
        email: (data["email"] as String?) ?? email,
        events: events,
        failed: failed,
        scopes: scopes,
      );
    } catch (_) {
      return CalendarSnapshot(
        connected: connected,
        email: email,
        failed: true,
        scopes: scopes,
      );
    }
  }

  Future<String> startConnect() async {
    final client = ElpisSupabase.client;
    if (client == null) {
      throw StateError("calendar_unavailable");
    }
    final response = await client.functions.invoke(
      "google-oauth-start",
      body: {"returnTo": AppConfig.calendarReturnTo()},
    );
    final data = _asMap(response.data);
    final url = data["url"] as String?;
    final nonce = data["nonce"] as String?;
    if (url == null || url.isEmpty || nonce == null || nonce.isEmpty) {
      throw StateError("oauth_start_failed");
    }
    await nonceStore.save(nonce);
    return url;
  }

  Future<void> completeConnect(String ticket) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      throw StateError("calendar_unavailable");
    }
    final nonce = await nonceStore.read();
    if (nonce == null) {
      final current = await load();
      if (current.connected) return;
      throw StateError("oauth_complete_failed");
    }
    final response = await client.functions.invoke(
      "google-oauth-complete",
      body: {"ticket": ticket, "nonce": nonce},
    );
    final data = _asMap(response.data);
    await nonceStore.clear();
    if (data["connected"] != true) {
      throw StateError("oauth_complete_failed");
    }
  }

  Future<void> disconnect() async {
    final client = ElpisSupabase.client;
    if (client == null) {
      throw StateError("calendar_unavailable");
    }
    final response = await client.functions.invoke("google-disconnect");
    final data = _asMap(response.data);
    if (data["disconnected"] != true) {
      throw StateError("disconnect_failed");
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }
}
