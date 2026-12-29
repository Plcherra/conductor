import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "core/theme.dart";
import "features/account/auth_screen.dart";
import "features/account/onboarding_screen.dart";
import "features/shell/app_shell.dart";
import "state/auth_controller.dart";
import "state/profile_controller.dart";

class ElpisApp extends StatelessWidget {
  const ElpisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: "Elpis",
        debugShowCheckedModeBanner: false,
        theme: ElpisTheme.light(),
        home: const _RootGate(),
      ),
    );
  }
}

class _RootGate extends ConsumerWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final profile = ref.watch(profileControllerProvider);
    final waitingForProfile =
        !profile.ready && (!auth.requiresAccount || auth.signedIn);
    if (!auth.ready || waitingForProfile) {
      return const Scaffold(
        backgroundColor: ElpisColors.ivory,
        body: Center(
          child: CircularProgressIndicator(color: ElpisColors.sage),
        ),
      );
    }
    if (auth.requiresAccount && (!auth.signedIn || auth.recoveringPassword)) {
      return const AuthScreen();
    }
    if (!profile.profile.completed) {
      return const OnboardingScreen();
    }
    return const AppShell();
  }
}
