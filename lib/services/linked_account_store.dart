import "package:shared_preferences/shared_preferences.dart";

class LinkedAccountStore {
  static const _key = "conductor.linked_accounts.v1";

  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key)?.toSet() ?? <String>{};
  }

  Future<void> setLinked(String id, bool linked) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await load();
    if (linked) {
      current.add(id);
    } else {
      current.remove(id);
    }
    await prefs.setStringList(_key, current.toList());
  }
}
