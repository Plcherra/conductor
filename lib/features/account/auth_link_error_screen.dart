import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/legal_links.dart";
import "../../core/theme.dart";
import "../../l10n/strings.dart";
import "../../state/auth_controller.dart";
import "../../state/profile_controller.dart";

class AuthLinkErrorScreen extends ConsumerStatefulWidget {
  const AuthLinkErrorScreen({super.key});

  @override
  ConsumerState<AuthLinkErrorScreen> createState() =>
      _AuthLinkErrorScreenState();
}

class _AuthLinkErrorScreenState extends ConsumerState<AuthLinkErrorScreen> {
  final _email = TextEditingController();
  bool _busy = false;
  String? _message;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      await ref.read(authControllerProvider.notifier).restorePendingEmail();
      final pending = ref.read(authControllerProvider).pendingConfirmEmail;
      if (!mounted || pending == null || pending.isEmpty) return;
      setState(() => _email.text = pending);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _resend() async {
    final l10n = l10nFor(ref.read(profileControllerProvider).profile.language);
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains("@")) {
      setState(() {
        _error = true;
        _message = l10n.invalidEmail;
      });
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .resendConfirmation(email);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = !result.ok;
      _message = result.ok ? l10n.confirmationEmailResent : l10n.couldNotComplete;
    });
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final language = ref.watch(profileControllerProvider).profile.language;
    final l10n = l10nFor(language);
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          children: [
            Text(
              l10n.appName,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: ElpisColors.deep,
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
              decoration: BoxDecoration(
                color: ElpisColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ElpisColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.link_off_rounded,
                    color: ElpisColors.clay,
                    size: 36,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.authLinkExpiredTitle,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      color: ElpisColors.deep,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.authLinkExpiredBody,
                    style: const TextStyle(height: 1.45, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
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
              onPressed: _busy ? null : _resend,
              style: FilledButton.styleFrom(
                backgroundColor: ElpisColors.sage,
              ),
              child: Text(_busy ? l10n.pleaseWait : l10n.resendConfirmation),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).dismissLinkError(),
              child: Text(l10n.signIn),
            ),
            const SizedBox(height: 8),
            LegalLinks(language: language),
          ],
        ),
      ),
    );
  }
}
