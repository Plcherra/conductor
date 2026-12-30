import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

import "../models/user_profile.dart";
import "elpis_supabase.dart";
import "local_keys.dart";

class ProfileStore {
  Future<UserProfile> loadLocal() => _loadLocal();

  Future<UserProfile> load() async {
    await ElpisSupabase.claimLocalKeys(LocalKeys.userScoped);
    final local = await _loadLocal();
    final remote = await _loadRemote();
    if (remote != null && remote.completed) {
      await _saveLocal(remote);
      return remote;
    }
    if (local.completed) {
      await _saveRemote(local);
    }
    return local;
  }

  Future<void> save(UserProfile profile) async {
    await _saveLocal(profile);
    await _saveRemote(profile);
  }

  Future<UserProfile> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(ElpisSupabase.localKey(LocalKeys.profile));
    if (raw == null || raw.isEmpty) return UserProfile.empty;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return UserProfile.empty;
    return UserProfile.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> _saveLocal(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      ElpisSupabase.localKey(LocalKeys.profile),
      jsonEncode(profile.toJson()),
    );
  }

  Future<UserProfile?> _loadRemote() async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) return null;
    try {
      final row = await client
          .from("profiles")
          .select()
          .eq("user_id", userId)
          .maybeSingle();
      if (row == null) return null;
      return UserProfile(
        displayName: row["display_name"] as String? ?? "",
        language: LocaleConfig.normalize(row["language"] as String?),
        countryCode: (row["country_code"] as String? ?? "BR").toUpperCase(),
        dialect: row["dialect"] as String? ?? "pt-BR",
        stateCode: (row["state_code"] as String? ?? "MA").toUpperCase(),
        completed: row["completed"] == true,
        languageChosen: true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveRemote(UserProfile profile) async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) return;
    try {
      await client.from("profiles").upsert({
        "user_id": userId,
        "display_name": profile.displayName,
        "language": profile.language,
        "country_code": profile.countryCode,
        "dialect": profile.dialect,
        "state_code": profile.stateCode,
        "completed": profile.completed,
        "updated_at": DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {}
  }
}
