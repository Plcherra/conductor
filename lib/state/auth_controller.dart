import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:supabase_flutter/supabase_flutter.dart" as supabase;

import "../services/account_auth.dart";
import "../services/auth_callback.dart";
import "../services/elpis_supabase.dart";
import "../services/local_keys.dart";

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthState {
  const AuthState({
    required this.ready,
    required this.requiresAccount,
    required this.signedIn,
    this.email,
    this.recoveringPassword = false,
    this.authLinkError = false,
    this.showEmailConfirmedWelcome = false,
    this.pendingConfirmEmail,
    this.preferSignIn = false,
  });

  final bool ready;
  final bool requiresAccount;
  final bool signedIn;
  final String? email;
  final bool recoveringPassword;
  final bool authLinkError;
  final bool showEmailConfirmedWelcome;
  final String? pendingConfirmEmail;
  final bool preferSignIn;

  AuthState copyWith({
    bool? ready,
    bool? requiresAccount,
    bool? signedIn,
    String? email,
    bool? recoveringPassword,
    bool? authLinkError,
    bool? showEmailConfirmedWelcome,
    String? pendingConfirmEmail,
    bool? preferSignIn,
  }) {
    return AuthState(
      ready: ready ?? this.ready,
      requiresAccount: requiresAccount ?? this.requiresAccount,
      signedIn: signedIn ?? this.signedIn,
      email: email ?? this.email,
      recoveringPassword: recoveringPassword ?? this.recoveringPassword,
      authLinkError: authLinkError ?? this.authLinkError,
      showEmailConfirmedWelcome:
          showEmailConfirmedWelcome ?? this.showEmailConfirmedWelcome,
      pendingConfirmEmail: pendingConfirmEmail ?? this.pendingConfirmEmail,
      preferSignIn: preferSignIn ?? this.preferSignIn,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  StreamSubscription<supabase.AuthState>? _subscription;

  @override
  AuthState build() {
    ref.onDispose(() => _subscription?.cancel());
    final callback = AuthCallback.current;
    final client = ElpisSupabase.client;
    if (client != null) {
      _subscription = client.auth.onAuthStateChange.listen((event) {
        final recovering =
            event.event == supabase.AuthChangeEvent.passwordRecovery ||
            state.recoveringPassword && event.session != null;
        final signedIn = event.session != null;
        state = state.copyWith(
          ready: true,
          requiresAccount: true,
          signedIn: signedIn,
          email: event.session?.user.email,
          recoveringPassword: recovering,
          showEmailConfirmedWelcome:
              state.showEmailConfirmedWelcome ||
              (signedIn &&
                  !recovering &&
                  callback.hasSessionGrant &&
                  !callback.hasError),
        );
      });
    }

    final signedIn = AccountAuth.signedIn;
    final recovering =
        signedIn &&
        (callback.isRecovery ||
            (callback.hasSessionGrant &&
                ElpisSupabase.passwordRecoveryRedirect));
    final failedGrant =
        callback.looksLikeAuthRedirect &&
        !signedIn &&
        ElpisSupabase.initialized;
    return AuthState(
      ready: true,
      requiresAccount: ElpisSupabase.initialized,
      signedIn: signedIn,
      email: AccountAuth.email,
      recoveringPassword: recovering,
      authLinkError: callback.hasError || failedGrant,
      showEmailConfirmedWelcome:
          signedIn &&
          callback.hasSessionGrant &&
          !recovering &&
          !callback.hasError,
      pendingConfirmEmail: null,
    );
  }

  Future<void> restorePendingEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(LocalKeys.pendingConfirmEmail);
    if (email == null || email.isEmpty) return;
    state = state.copyWith(pendingConfirmEmail: email);
  }

  Future<AccountAuthResult> signUp(
    String email,
    String password, {
    required String language,
  }) async {
    final result = await AccountAuth.signUp(
      email: email,
      password: password,
      language: language,
    );
    if (result.needsEmailConfirmation) {
      await _savePendingEmail(email);
    }
    return result;
  }

  Future<AccountAuthResult> signIn(String email, String password) {
    return AccountAuth.signIn(email: email, password: password);
  }

  Future<AccountAuthResult> sendPasswordReset(String email) async {
    final result = await AccountAuth.sendPasswordReset(email);
    if (result.ok) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(LocalKeys.pendingPasswordRecovery, true);
      ElpisSupabase.passwordRecoveryRedirect = true;
    }
    return result;
  }

  Future<AccountAuthResult> resendConfirmation(String email) async {
    final result = await AccountAuth.resendConfirmation(email);
    if (result.ok) await _savePendingEmail(email);
    return result;
  }

  Future<AccountAuthResult> updatePassword(String password) async {
    final result = await AccountAuth.updatePassword(password);
    if (result.ok) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(LocalKeys.pendingPasswordRecovery);
      ElpisSupabase.passwordRecoveryRedirect = false;
      state = state.copyWith(
        signedIn: AccountAuth.signedIn,
        email: AccountAuth.email,
        recoveringPassword: false,
      );
    }
    return result;
  }

  Future<void> applyConfirmedLanguage() async {
    final language = AccountAuth.metadataLanguage;
    if (language == null) return;
    await AccountAuth.writeLanguageToProfile(language);
  }

  void dismissWelcome() {
    state = state.copyWith(showEmailConfirmedWelcome: false);
    AuthCallback.reset();
  }

  void dismissLinkError() {
    state = state.copyWith(authLinkError: false, preferSignIn: true);
    AuthCallback.reset();
  }

  Future<void> signOut() => AccountAuth.signOut();

  Future<void> _savePendingEmail(String email) async {
    final trimmed = email.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LocalKeys.pendingConfirmEmail, trimmed);
    state = state.copyWith(pendingConfirmEmail: trimmed);
  }
}
