import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/legal_links.dart";
import "../../core/theme.dart";
import "../../l10n/strings.dart";
import "../../state/auth_controller.dart";
import "../../state/profile_controller.dart";
import "password_field.dart";

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.initialMode = "create"});

  final String initialMode;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late String _mode = widget.initialMode;
  bool _busy = false;
  String? _message;
  bool _error = false;

  AppLocalizations get _l10n =>
      l10nFor(ref.read(profileControllerProvider).profile.language);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = _l10n;
    final email = _email.text.trim();
    final password = _password.text;
    if (_mode != "recover" && (email.isEmpty || !email.contains("@"))) {
      setState(() {
        _error = true;
        _message = l10n.invalidEmail;
      });
      return;
    }
    if (_mode != "reset" && password.length < 8) {
      setState(() {
        _error = true;
        _message = l10n.passwordMin;
      });
      return;
    }
    if ((_mode == "create" || _mode == "recover") && password != _confirm.text) {
      setState(() {
        _error = true;
        _message = l10n.passwordMismatch;
      });
      return;
    }

    setState(() {
      _busy = true;
      _message = null;
    });
    final auth = ref.read(authControllerProvider.notifier);
    final language = ref.read(profileControllerProvider).profile.language;
    final result = switch (_mode) {
      "signin" => await auth.signIn(email, password),
      "reset" => await auth.sendPasswordReset(email),
      "recover" => await auth.updatePassword(password),
      _ => await auth.signUp(email, password, language: language),
    };
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = !result.ok;
      if (result.needsEmailConfirmation) {
        _message = l10n.confirmEmailThenSignIn;
        _mode = "signin";
      } else if (result.ok && _mode == "reset") {
        _message = l10n.resetEmailSent;
      } else if (!result.ok) {
        _message = _friendlyError(result.message, l10n);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final auth = ref.watch(authControllerProvider);
    final language = ref.watch(profileControllerProvider).profile.language;
    final l10n = l10nFor(language);
    final recovering = auth.recoveringPassword;
    final mode = recovering ? "recover" : _mode;

    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            Text(
              l10n.appName,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 34,
                color: ElpisColors.deep,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _subtitle(mode, l10n),
              style: const TextStyle(height: 1.45, fontSize: 16),
            ),
            const SizedBox(height: 18),
            if (!recovering) ...[
              Row(
                children: [
                  Expanded(
                    child: _modeButton(
                      l10n.createAccount,
                      mode == "create",
                      () => setState(() {
                        _mode = "create";
                        _message = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _modeButton(
                      l10n.signIn,
                      mode != "create",
                      () => setState(() {
                        _mode = "signin";
                        _message = null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            if (mode != "recover")
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: l10n.email,
                  filled: true,
                  fillColor: ElpisColors.paper,
                ),
              ),
            if (mode != "reset") ...[
              const SizedBox(height: 12),
              PasswordField(
                controller: _password,
                label: mode == "recover" ? l10n.newPassword : l10n.password,
                showLabel: l10n.showPassword,
                hideLabel: l10n.hidePassword,
                toggleKey: const Key("password-visibility-toggle"),
                autofillHints: [
                  mode == "create" || mode == "recover"
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
              ),
            ],
            if (mode == "create" || mode == "recover") ...[
              const SizedBox(height: 12),
              PasswordField(
                controller: _confirm,
                label: l10n.confirmPassword,
                showLabel: l10n.showPassword,
                hideLabel: l10n.hidePassword,
                toggleKey: const Key("confirm-password-visibility-toggle"),
                autofillHints: const [AutofillHints.newPassword],
              ),
            ],
            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(
                _message!,
                style: TextStyle(
                  color: _error ? ElpisColors.clay : ElpisColors.sage,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: ElpisColors.sage,
              ),
              child: Text(
                _busy
                    ? l10n.pleaseWait
                    : mode == "create"
                    ? l10n.createAccount
                    : mode == "reset"
                    ? l10n.sendLink
                    : mode == "recover"
                    ? l10n.savePassword
                    : l10n.signIn,
              ),
            ),
            if (!recovering && mode != "reset")
              TextButton(
                onPressed: () => setState(() {
                  _mode = "reset";
                  _message = null;
                }),
                child: Text(l10n.forgotPassword),
              ),
            const SizedBox(height: 8),
            Text(
              l10n.authPrivacy,
              style: TextStyle(color: ElpisColors.muted, height: 1.4),
            ),
            const SizedBox(height: 8),
            LegalLinks(language: language),
          ],
        ),
      ),
    );
  }

  String _subtitle(String mode, AppLocalizations l10n) {
    if (mode == "recover") return l10n.createNewPassword;
    if (mode == "reset") return l10n.resetIntro;
    if (mode == "signin") return l10n.signInIntro;
    return l10n.createIntro;
  }

  String _friendlyError(String? message, AppLocalizations l10n) {
    final text = (message ?? "").toLowerCase();
    if (text.contains("invalid login")) return l10n.wrongCredentials;
    if (text.contains("rate limit")) return l10n.rateLimited;
    if (text.contains("not confirmed") ||
        text.contains("email not confirmed")) {
      return l10n.confirmEmailFirst;
    }
    if (text.contains("already registered") ||
        text.contains("already been registered")) {
      return l10n.emailAlreadyRegistered;
    }
    if (text.contains("invalid") && text.contains("email")) {
      return l10n.invalidEmail;
    }
    return message ?? l10n.couldNotComplete;
  }

  Widget _modeButton(String label, bool selected, VoidCallback onTap) {
    return Material(
      color: selected ? ElpisColors.sage : ElpisColors.paper,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? ElpisColors.onAccent : ElpisColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
