import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:supabase_flutter/supabase_flutter.dart" as supabase;

import "../services/account_auth.dart";
import "../services/conductor_supabase.dart";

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
  });

  final bool ready;
  final bool requiresAccount;
  final bool signedIn;
  final String? email;
  final bool recoveringPassword;
}

class AuthController extends Notifier<AuthState> {
  StreamSubscription<supabase.AuthState>? _subscription;

  @override
  AuthState build() {
    ref.onDispose(() => _subscription?.cancel());
    final client = ConductorSupabase.client;
    if (client != null) {
      _subscription = client.auth.onAuthStateChange.listen((event) {
        state = AuthState(
          ready: true,
          requiresAccount: true,
          signedIn: event.session != null,
          email: event.session?.user.email,
          recoveringPassword:
              event.event == supabase.AuthChangeEvent.passwordRecovery ||
              state.recoveringPassword && event.session != null,
        );
      });
    }
    return AuthState(
      ready: true,
      requiresAccount: ConductorSupabase.initialized,
      signedIn: AccountAuth.signedIn,
      email: AccountAuth.email,
    );
  }

  Future<AccountAuthResult> signUp(String email, String password) {
    return AccountAuth.signUp(email: email, password: password);
  }

  Future<AccountAuthResult> signIn(String email, String password) {
    return AccountAuth.signIn(email: email, password: password);
  }

  Future<AccountAuthResult> sendPasswordReset(String email) {
    return AccountAuth.sendPasswordReset(email);
  }

  Future<AccountAuthResult> updatePassword(String password) async {
    final result = await AccountAuth.updatePassword(password);
    if (result.ok) {
      state = AuthState(
        ready: true,
        requiresAccount: state.requiresAccount,
        signedIn: AccountAuth.signedIn,
        email: AccountAuth.email,
      );
    }
    return result;
  }

  Future<void> signOut() => AccountAuth.signOut();
}
