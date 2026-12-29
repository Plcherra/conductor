import "package:shared_preferences/shared_preferences.dart";

class ConnectionStore {
  static const _key = "conductor.connections.v1";

  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key)?.toSet() ?? <String>{};
  }

  Future<void> setConnected(String id, bool connected) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await load();
    if (connected) {
      current.add(id);
    } else {
      current.remove(id);
    }
    await prefs.setStringList(_key, current.toList());
  }
}
