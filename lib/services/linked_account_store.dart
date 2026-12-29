import "package:shared_preferences/shared_preferences.dart";

import "conductor_supabase.dart";
import "local_keys.dart";
import "sync_failure.dart";

class LinkedAccountSnapshot {
  const LinkedAccountSnapshot({required this.ids, this.syncFailed = false});

  final Set<String> ids;
  final bool syncFailed;
}

class LinkedAccountStore {
  const LinkedAccountStore();

  Future<LinkedAccountSnapshot> load() async {
    await ConductorSupabase.claimLocalKeys(LocalKeys.userScoped);
    final local = await _loadLocal();
    try {
      final remote = await _loadRemote();
      if (remote != null) {
        if (remote.isEmpty && local.isNotEmpty) {
          for (final id in local) {
            await _saveRemote(id, true);
          }
          return LinkedAccountSnapshot(ids: local);
        }
        await _saveLocal(remote);
        return LinkedAccountSnapshot(ids: remote);
      }
      return LinkedAccountSnapshot(ids: local);
    } on SyncFailure {
      return LinkedAccountSnapshot(ids: local, syncFailed: true);
    }
  }

  Future<void> setLinked(String id, bool linked) async {
    final current = await _loadLocal();
    if (linked) {
      current.add(id);
    } else {
      current.remove(id);
    }
    await _saveLocal(current);
    await _saveRemote(id, linked);
  }

  Future<Set<String>> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs
            .getStringList(ConductorSupabase.localKey(LocalKeys.linkedAccounts))
            ?.toSet() ??
        <String>{};
  }

  Future<void> _saveLocal(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      ConductorSupabase.localKey(LocalKeys.linkedAccounts),
      ids.toList(),
    );
  }

  Future<Set<String>?> _loadRemote() async {
    final client = ConductorSupabase.client;
    final userId = ConductorSupabase.userId;
    if (client == null || userId == null) return null;
    try {
      final rows = await client
          .from("linked_accounts")
          .select("account_id")
          .eq("user_id", userId);
      return {
        for (final row in rows)
          if (row["account_id"] is String) row["account_id"] as String,
      };
    } catch (_) {
      throw const SyncFailure();
    }
  }

  Future<void> _saveRemote(String id, bool linked) async {
    final client = ConductorSupabase.client;
    final userId = ConductorSupabase.userId;
    if (client == null || userId == null) return;
    try {
      if (linked) {
        await client.from("linked_accounts").upsert({
          "user_id": userId,
          "account_id": id,
          "linked_at": DateTime.now().toUtc().toIso8601String(),
        });
      } else {
        await client
            .from("linked_accounts")
            .delete()
            .eq("user_id", userId)
            .eq("account_id", id);
      }
    } catch (_) {
      throw const SyncFailure();
    }
  }
}
