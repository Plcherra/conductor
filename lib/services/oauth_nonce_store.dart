import "package:shared_preferences/shared_preferences.dart";

class OauthNonceStore {
  const OauthNonceStore();

  static const _key = "elpis.google.oauth.nonce";

  Future<void> save(String nonce) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, nonce);
  }

  Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value == null || value.isEmpty) return null;
    return value;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
