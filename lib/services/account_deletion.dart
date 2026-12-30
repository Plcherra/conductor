import "package:shared_preferences/shared_preferences.dart";

import "elpis_supabase.dart";
import "local_keys.dart";
import "oauth_nonce_store.dart";

class AccountDeletionResult {
  const AccountDeletionResult({required this.ok, this.message});

  final bool ok;
  final String? message;
}

class AccountDeletion {
  const AccountDeletion();

  Future<AccountDeletionResult> deleteCurrentAccount() async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) {
      return const AccountDeletionResult(
        ok: false,
        message: "not_signed_in",
      );
    }
    try {
      final response = await client.functions.invoke("delete-account");
      final data = response.data;
      final deleted = data is Map && data["deleted"] == true;
      if (!deleted) {
        return const AccountDeletionResult(ok: false, message: "delete_failed");
      }
      await _clearLocal(userId);
      try {
        await client.auth.signOut();
      } catch (_) {}
      return const AccountDeletionResult(ok: true);
    } catch (_) {
      return const AccountDeletionResult(ok: false, message: "delete_failed");
    }
  }

  Future<void> _clearLocal(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    for (final base in [
      ...LocalKeys.userScoped,
      LocalKeys.language,
      LocalKeys.theme,
      LocalKeys.pendingConfirmEmail,
    ]) {
      await prefs.remove(base);
      await prefs.remove("$base.$userId");
    }
    await const OauthNonceStore().clear();
  }
}
