import "dart:convert";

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
    final pending = await _loadPending();
    try {
      final remote = await _loadRemote();
      if (remote != null) {
        final next = {...remote};
        pending.forEach((id, linked) {
          if (linked) {
            next.add(id);
          } else {
            next.remove(id);
          }
        });
        if (pending.isEmpty && remote.isEmpty && local.isNotEmpty) {
          for (final id in local) {
            pending[id] = true;
            next.add(id);
          }
        }
        var syncFailed = false;
        final remaining = <String, bool>{};
        for (final entry in pending.entries) {
          try {
            await _saveRemote(entry.key, entry.value);
          } on SyncFailure {
            remaining[entry.key] = entry.value;
            syncFailed = true;
          }
        }
        await _savePending(remaining);
        await _saveLocal(next);
        return LinkedAccountSnapshot(ids: next, syncFailed: syncFailed);
      }
      return LinkedAccountSnapshot(ids: local, syncFailed: pending.isNotEmpty);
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
    final pending = await _loadPending();
    pending[id] = linked;
    await _savePending(pending);
    try {
      await _saveRemote(id, linked);
      pending.remove(id);
      await _savePending(pending);
    } on SyncFailure {
      rethrow;
    }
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

  Future<Map<String, bool>> _loadPending() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(
      ConductorSupabase.localKey(LocalKeys.linkedAccountsPending),
    );
    if (raw == null || raw.isEmpty) return <String, bool>{};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return <String, bool>{};
    return {
      for (final entry in decoded.entries)
        if (entry.key is String && entry.value is bool)
          entry.key as String: entry.value as bool,
    };
  }

  Future<void> _savePending(Map<String, bool> pending) async {
    final prefs = await SharedPreferences.getInstance();
    final key = ConductorSupabase.localKey(LocalKeys.linkedAccountsPending);
    if (pending.isEmpty) {
      await prefs.remove(key);
      return;
    }
    await prefs.setString(key, jsonEncode(pending));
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
