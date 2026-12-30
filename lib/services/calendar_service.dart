import "elpis_supabase.dart";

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

class CalendarSnapshot {
  const CalendarSnapshot({
    required this.connected,
    this.email,
    this.events = const [],
    this.failed = false,
  });

  final bool connected;
  final String? email;
  final List<CalendarEvent> events;
  final bool failed;
}

class CalendarService {
  const CalendarService();

  bool get available => ElpisSupabase.ready;

  Future<CalendarSnapshot> load() async {
    final client = ElpisSupabase.client;
    if (client == null || ElpisSupabase.userId == null) {
      return const CalendarSnapshot(connected: false);
    }
    try {
      final response = await client.functions.invoke("calendar-events");
      final data = _asMap(response.data);
      if (data["error"] != null) {
        return const CalendarSnapshot(connected: false, failed: true);
      }
      final events = (data["events"] as List? ?? const [])
          .whereType<Map>()
          .map((item) => CalendarEvent.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      return CalendarSnapshot(
        connected: data["connected"] == true,
        email: data["email"] as String?,
        events: events,
      );
    } catch (_) {
      return const CalendarSnapshot(connected: false, failed: true);
    }
  }

  Future<String> startConnect() async {
    final client = ElpisSupabase.client;
    if (client == null) {
      throw StateError("calendar_unavailable");
    }
    final response = await client.functions.invoke("google-oauth-start");
    final data = _asMap(response.data);
    final url = data["url"] as String?;
    if (url == null || url.isEmpty) {
      throw StateError("oauth_start_failed");
    }
    return url;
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
