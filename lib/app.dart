import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "core/theme.dart";
import "features/account/auth_screen.dart";
import "features/account/onboarding_screen.dart";
import "features/chat/chat_screen.dart";
import "state/auth_controller.dart";
import "state/profile_controller.dart";

class ConductorApp extends StatelessWidget {
  const ConductorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: "Conductor",
        debugShowCheckedModeBanner: false,
        theme: ConductorTheme.light(),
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
        backgroundColor: ConductorColors.ivory,
        body: Center(
          child: CircularProgressIndicator(color: ConductorColors.sage),
        ),
      );
    }
    if (auth.requiresAccount && (!auth.signedIn || auth.recoveringPassword)) {
      return const AuthScreen();
    }
    if (!profile.profile.completed) {
      return const OnboardingScreen();
    }
    return const ChatScreen();
  }
}
