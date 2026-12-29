import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

import "../models/user_profile.dart";

class ProfileStore {
  static const _key = "conductor.profile.v1";

  Future<UserProfile> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return UserProfile.empty;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return UserProfile.empty;
    return UserProfile.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> save(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profile.toJson()));
  }
}
