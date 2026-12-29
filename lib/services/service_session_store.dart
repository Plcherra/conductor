import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

import "conductor_supabase.dart";
import "local_keys.dart";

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
  Future<Map<String, ServiceSession>> load() async {
    await ConductorSupabase.claimLocalKeys(LocalKeys.userScoped);
    final local = await _loadLocal();
    final remote = await _loadRemote();
    if (remote != null) {
      if (remote.isEmpty && local.isNotEmpty) {
        for (final session in local.values) {
          await _saveRemote(session);
        }
        return local;
      }
      await _saveLocal(remote);
      return remote;
    }
    return local;
  }

  Future<ServiceSession> save(String id, String status) async {
    final sessions = await _loadLocal();
    final session = ServiceSession(
      id: id,
      status: status,
      updatedAt: DateTime.now(),
    );
    sessions[id] = session;
    await _saveLocal(sessions);
    await _saveRemote(session);
    return session;
  }

  Future<Map<String, ServiceSession>> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(
      ConductorSupabase.localKey(LocalKeys.serviceSessions),
    );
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

  Future<void> _saveLocal(Map<String, ServiceSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      ConductorSupabase.localKey(LocalKeys.serviceSessions),
      jsonEncode(sessions.map((key, value) => MapEntry(key, value.toJson()))),
    );
  }

  Future<Map<String, ServiceSession>?> _loadRemote() async {
    final client = ConductorSupabase.client;
    final userId = ConductorSupabase.userId;
    if (client == null || userId == null) return null;
    try {
      final rows = await client
          .from("service_sessions")
          .select()
          .eq("user_id", userId);
      return {
        for (final row in rows)
          row["service_id"] as String: ServiceSession(
            id: row["service_id"] as String,
            status: row["status"] as String? ?? ServiceSession.idle,
            updatedAt: DateTime.tryParse(row["updated_at"] as String? ?? ""),
          ),
      };
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveRemote(ServiceSession session) async {
    final client = ConductorSupabase.client;
    final userId = ConductorSupabase.userId;
    if (client == null || userId == null) return;
    try {
      await client.from("service_sessions").upsert({
        "user_id": userId,
        "service_id": session.id,
        "status": session.status,
        "updated_at": (session.updatedAt ?? DateTime.now())
            .toUtc()
            .toIso8601String(),
      });
    } catch (_) {}
  }
}
