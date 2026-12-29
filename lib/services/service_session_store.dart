import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

class ServiceSession {
  const ServiceSession({
    required this.id,
    required this.status,
    this.updatedAt,
  });

  final String id;
  final String status;
  final DateTime? updatedAt;

  static const idle = "idle";
  static const opened = "opened";
  static const signedIn = "signed_in";
  static const blocked = "blocked";
  static const noAccount = "no_account";

  Map<String, dynamic> toJson() => {
    "id": id,
    "status": status,
    "updatedAt": updatedAt?.toIso8601String(),
  };

  factory ServiceSession.fromJson(Map<String, dynamic> json) {
    return ServiceSession(
      id: json["id"] as String? ?? "",
      status: json["status"] as String? ?? idle,
      updatedAt: DateTime.tryParse(json["updatedAt"] as String? ?? ""),
    );
  }
}

class ServiceSessionStore {
  static const _key = "conductor.service_sessions.v1";

  Future<Map<String, ServiceSession>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};
    return decoded.map((key, value) {
      final json = value is Map<String, dynamic>
          ? value
          : Map<String, dynamic>.from(value as Map);
      return MapEntry(key.toString(), ServiceSession.fromJson(json));
    });
  }

  Future<ServiceSession> save(String id, String status) async {
    final sessions = await load();
    final session = ServiceSession(
      id: id,
      status: status,
      updatedAt: DateTime.now(),
    );
    sessions[id] = session;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(sessions.map((key, value) => MapEntry(key, value.toJson()))),
    );
    return session;
  }
}
