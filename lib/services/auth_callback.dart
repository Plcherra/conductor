/// Snapshot of a Supabase auth redirect, read from the query or the hash.
class AuthCallbackSnapshot {
  const AuthCallbackSnapshot({
    this.error,
    this.errorCode,
    this.errorDescription,
    this.type,
    this.hasSessionGrant = false,
  });

  static const none = AuthCallbackSnapshot();

  final String? error;
  final String? errorCode;
  final String? errorDescription;
  final String? type;
  final bool hasSessionGrant;

  bool get hasError =>
      (error != null && error!.isNotEmpty) ||
      (errorCode != null && errorCode!.isNotEmpty) ||
      (errorDescription != null && errorDescription!.isNotEmpty);

  bool get isRecovery => type == "recovery";

  bool get hasExplicitType => type != null && type!.isNotEmpty;

  /// PKCE redirects often omit `type`. Use the stored recovery transaction
  /// only when the callback itself does not already name a different flow.
  bool isRecoveryFlow({required bool pendingPkceRecovery}) {
    if (isRecovery) return true;
    if (hasExplicitType) return false;
    return hasSessionGrant && pendingPkceRecovery;
  }

  bool get isConfirmation =>
      hasSessionGrant &&
      !isRecovery &&
      (type == null ||
          type == "signup" ||
          type == "invite" ||
          type == "magiclink" ||
          type == "email" ||
          type == "email_change" ||
          type == "signup_confirm");

  bool get looksLikeAuthRedirect => hasError || hasSessionGrant || type != null;
}

class AuthCallback {
  const AuthCallback._();

  static AuthCallbackSnapshot current = AuthCallbackSnapshot.none;

  static void capture([Uri? uri]) {
    current = parse(uri ?? Uri.base);
  }

  static void reset() {
    current = AuthCallbackSnapshot.none;
  }

  static AuthCallbackSnapshot parse(Uri uri) {
    final params = <String, String>{
      ...uri.queryParameters,
      ..._fragmentParameters(uri.fragment),
    };
    final error = params["error"];
    final errorCode = params["error_code"];
    final errorDescription = params["error_description"];
    final type = params["type"];
    final hasSessionGrant =
        (params["code"] ?? "").isNotEmpty ||
        (params["access_token"] ?? "").isNotEmpty;
    if ((error == null || error.isEmpty) &&
        (errorCode == null || errorCode.isEmpty) &&
        (errorDescription == null || errorDescription.isEmpty) &&
        (type == null || type.isEmpty) &&
        !hasSessionGrant) {
      return AuthCallbackSnapshot.none;
    }
    return AuthCallbackSnapshot(
      error: error,
      errorCode: errorCode,
      errorDescription: errorDescription,
      type: type,
      hasSessionGrant: hasSessionGrant,
    );
  }

  static Map<String, String> _fragmentParameters(String fragment) {
    if (fragment.isEmpty) return const {};
    final query = fragment.startsWith("/") ? "" : fragment;
    if (query.isEmpty) return const {};
    try {
      return Uri.splitQueryString(query);
    } catch (_) {
      return const {};
    }
  }
}
