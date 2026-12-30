import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../l10n/strings.dart";
import "../../state/auth_controller.dart";
import "../../state/profile_controller.dart";

class AuthWelcomeScreen extends ConsumerStatefulWidget {
  const AuthWelcomeScreen({super.key});

  @override
  ConsumerState<AuthWelcomeScreen> createState() => _AuthWelcomeScreenState();
}

class _AuthWelcomeScreenState extends ConsumerState<AuthWelcomeScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(authControllerProvider.notifier).applyConfirmedLanguage();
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      Icons.mark_email_read_outlined,
                      color: ElpisColors.sage,
                      size: 36,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.emailConfirmedWelcome,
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
                      l10n.emailConfirmedBody,
                      style: const TextStyle(height: 1.45, fontSize: 16),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      ref.read(authControllerProvider.notifier).dismissWelcome(),
                  style: FilledButton.styleFrom(
                    backgroundColor: ElpisColors.sage,
                  ),
                  child: Text(l10n.continueLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
