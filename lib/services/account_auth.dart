import "package:supabase_flutter/supabase_flutter.dart";

import "elpis_supabase.dart";

class AccountAuthResult {
  const AccountAuthResult({
    required this.ok,
    this.needsEmailConfirmation = false,
    this.message,
  });

  final bool ok;
  final bool needsEmailConfirmation;
  final String? message;
}

class AccountAuth {
  const AccountAuth._();

  static bool get available => ElpisSupabase.initialized;

  static bool get signedIn => ElpisSupabase.userId != null;

  static String? get email => ElpisSupabase.email;

  static Future<AccountAuthResult> signUp({
    required String email,
    required String password,
  }) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      return const AccountAuthResult(
        ok: false,
        message: "A conta precisa do Supabase.",
      );
    }
    try {
      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      if (response.session == null) {
        return const AccountAuthResult(ok: true, needsEmailConfirmation: true);
      }
      return const AccountAuthResult(ok: true);
    } on AuthException catch (error) {
      return AccountAuthResult(ok: false, message: error.message);
    } catch (_) {
      return const AccountAuthResult(
        ok: false,
        message: "Não foi possível criar a conta.",
      );
    }
  }

  static Future<AccountAuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      return const AccountAuthResult(
        ok: false,
        message: "A conta precisa do Supabase.",
      );
    }
    try {
      await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return const AccountAuthResult(ok: true);
    } on AuthException catch (error) {
      return AccountAuthResult(ok: false, message: error.message);
    } catch (_) {
      return const AccountAuthResult(
        ok: false,
        message: "Não foi possível entrar.",
      );
    }
  }

  static Future<AccountAuthResult> sendPasswordReset(String email) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      return const AccountAuthResult(
        ok: false,
        message: "A conta precisa do Supabase.",
      );
    }
    try {
      await client.auth.resetPasswordForEmail(email.trim());
      return const AccountAuthResult(ok: true);
    } on AuthException catch (error) {
      return AccountAuthResult(ok: false, message: error.message);
    } catch (_) {
      return const AccountAuthResult(
        ok: false,
        message: "Não foi possível enviar o e-mail.",
      );
    }
  }

  static Future<AccountAuthResult> updatePassword(String password) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      return const AccountAuthResult(
        ok: false,
        message: "A conta precisa do Supabase.",
      );
    }
    try {
      await client.auth.updateUser(UserAttributes(password: password));
      return const AccountAuthResult(ok: true);
    } on AuthException catch (error) {
      return AccountAuthResult(ok: false, message: error.message);
    } catch (_) {
      return const AccountAuthResult(
        ok: false,
        message: "Não foi possível trocar a senha.",
      );
    }
  }

  static Future<void> signOut() async {
    await ElpisSupabase.client?.auth.signOut();
  }
}
