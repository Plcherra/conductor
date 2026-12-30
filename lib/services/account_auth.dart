import "package:supabase_flutter/supabase_flutter.dart";

import "../core/config.dart";
import "../core/locale_config.dart";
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

  static String? get metadataLanguage {
    final value = ElpisSupabase.user?.userMetadata?["language"];
    if (value is String && value.trim().isNotEmpty) {
      return LocaleConfig.normalize(value);
    }
    return null;
  }

  static Future<AccountAuthResult> signUp({
    required String email,
    required String password,
    required String language,
  }) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      return const AccountAuthResult(
        ok: false,
        message: "A conta precisa do Supabase.",
      );
    }
    final normalized = LocaleConfig.normalize(language);
    try {
      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: AppConfig.authRedirectTo(),
        data: {"language": normalized},
      );
      await writeLanguageToProfile(normalized);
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
      await client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: AppConfig.authRedirectTo(),
      );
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

  static Future<AccountAuthResult> sendMagicLink(String email) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      return const AccountAuthResult(
        ok: false,
        message: "A conta precisa do Supabase.",
      );
    }
    try {
      await client.auth.signInWithOtp(
        email: email.trim(),
        emailRedirectTo: AppConfig.authRedirectTo(),
      );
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

  static Future<AccountAuthResult> resendConfirmation(String email) async {
    final client = ElpisSupabase.client;
    if (client == null) {
      return const AccountAuthResult(
        ok: false,
        message: "A conta precisa do Supabase.",
      );
    }
    try {
      await client.auth.resend(
        type: OtpType.signup,
        email: email.trim(),
        emailRedirectTo: AppConfig.authRedirectTo(),
      );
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

  static Future<void> writeLanguageToProfile(String language) async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) return;
    final normalized = LocaleConfig.normalize(language);
    try {
      final existing = await client
          .from("profiles")
          .select("user_id")
          .eq("user_id", userId)
          .maybeSingle();
      if (existing == null) {
        final defaults = LocaleConfig.language(normalized);
        await client.from("profiles").insert({
          "user_id": userId,
          "language": normalized,
          "country_code": defaults.defaultCountryCode,
          "dialect": defaults.defaultDialect,
        });
      }
    } catch (_) {}
  }

  static Future<void> updateLanguageMetadata(String language) async {
    final client = ElpisSupabase.client;
    if (client == null || ElpisSupabase.userId == null) return;
    try {
      await client.auth.updateUser(
        UserAttributes(data: {"language": LocaleConfig.normalize(language)}),
      );
    } catch (_) {}
  }

  static Future<void> signOut() async {
    await ElpisSupabase.client?.auth.signOut();
  }
}
