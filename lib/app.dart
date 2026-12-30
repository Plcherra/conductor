import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "core/locale_config.dart";
import "core/theme.dart";
import "features/account/auth_link_error_screen.dart";
import "features/account/auth_screen.dart";
import "features/account/auth_welcome_screen.dart";
import "features/account/onboarding_screen.dart";
import "features/account/pending_calendar_oauth.dart";
import "features/shell/app_shell.dart";
import "features/splash/splash_screen.dart";
import "l10n/app_localizations.dart";
import "state/auth_controller.dart";
import "state/profile_controller.dart";
import "state/theme_controller.dart";

class ElpisApp extends StatelessWidget {
  const ElpisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(child: _ElpisRoot());
  }
}

class _ElpisRoot extends ConsumerStatefulWidget {
  const _ElpisRoot();

  @override
  ConsumerState<_ElpisRoot> createState() => _ElpisRootState();
}

class _ElpisRootState extends ConsumerState<_ElpisRoot> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final profile = ref.watch(profileControllerProvider).profile;
    final language = LocaleConfig.normalize(profile.language);
    final appearance = ref.watch(themeControllerProvider);
    final platform = MediaQuery.platformBrightnessOf(context);
    final palette = ElpisTheme.resolve(appearance, platform);
    ElpisColors.apply(palette);

    return MaterialApp(
      title: "Elpis",
      debugShowCheckedModeBanner: false,
      theme: appearance == ElpisAppearance.elpis
          ? ElpisTheme.elpis()
          : ElpisTheme.light(),
      darkTheme: ElpisTheme.dark(),
      themeMode: ElpisTheme.themeMode(appearance),
      locale: LocaleConfig.localeFor(language),
      supportedLocales: LocaleConfig.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) {
        final resolved = ElpisTheme.resolve(
          appearance,
          MediaQuery.platformBrightnessOf(context),
        );
        ElpisColors.apply(resolved);
        return ElpisPaletteScope(
          palette: resolved,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _RootGate(
        splashDone: _splashDone,
        onSplashFinished: () {
          if (mounted) setState(() => _splashDone = true);
        },
      ),
    );
  }
}

class _RootGate extends ConsumerWidget {
  const _RootGate({
    required this.splashDone,
    required this.onSplashFinished,
  });

  final bool splashDone;
  final VoidCallback onSplashFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    final auth = ref.watch(authControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final profile = profileState.profile;
    final ready = auth.ready && profileState.ready;

    final inTest = WidgetsBinding.instance.runtimeType.toString().contains(
      "TestWidgetsFlutterBinding",
    );
    if (!splashDone && !inTest) {
      return SplashScreen(
        ready: ready,
        onFinished: onSplashFinished,
        appearance: ref.watch(themeControllerProvider),
      );
    }
    if (!ready) {
      return Scaffold(
        backgroundColor: ElpisColors.ivory,
        body: Center(
          child: CircularProgressIndicator(color: ElpisColors.sage),
        ),
      );
    }
    if (auth.authLinkError) {
      return const AuthLinkErrorScreen();
    }
    if (auth.showEmailConfirmedWelcome &&
        auth.signedIn &&
        !auth.recoveringPassword) {
      return const AuthWelcomeScreen();
    }
    if (!profile.completed && !profile.languageChosen) {
      return const OnboardingScreen();
    }
    if (auth.requiresAccount && (!auth.signedIn || auth.recoveringPassword)) {
      return AuthScreen(initialMode: auth.preferSignIn ? "signin" : "create");
    }
    if (!profile.completed) {
      return const OnboardingScreen();
    }
    return const PendingCalendarOauth(child: AppShell());
  }
}
