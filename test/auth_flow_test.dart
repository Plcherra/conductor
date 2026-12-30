import "package:elpis/app.dart";
import "package:elpis/core/config.dart";
import "package:elpis/features/account/auth_link_error_screen.dart";
import "package:elpis/features/account/auth_screen.dart";
import "package:elpis/features/account/auth_welcome_screen.dart";
import "package:elpis/services/auth_callback.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AuthCallback.reset();
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"pt","dialect":"pt-BR","countryCode":"BR","stateCode":"MA","completed":false,"languageChosen":true}',
    });
  });

  tearDown(AuthCallback.reset);

  Future<void> setPhone(WidgetTester tester, {double width = 390}) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  test("auth redirect uses localhost origin in development", () {
    expect(
      AppConfig.authRedirectTo(Uri.parse("http://localhost:43191/app/")),
      "http://localhost:43191/app/",
    );
    expect(
      AppConfig.authRedirectTo(Uri.parse("http://127.0.0.1:8080/")),
      "http://127.0.0.1:8080/",
    );
    expect(
      AppConfig.authRedirectTo(Uri.parse("https://helloelpis.com/app/")),
      "https://helloelpis.com/app/",
    );
  });

  test("mobile auth redirect uses the custom scheme", () {
    expect(AppConfig.mobileAuthRedirect, "com.helloelpis.app://login-callback/");
    expect(
      AppConfig.calendarReturnTo(),
      AppConfig.isMobileNative
          ? AppConfig.mobileAuthRedirect
          : AppConfig.authRedirectTo(),
    );
  });

  test("parses a mobile custom-scheme confirmation redirect", () {
    final confirmed = AuthCallback.parse(
      Uri.parse(
        "com.helloelpis.app://login-callback/?code=pkce-code&type=signup",
      ),
    );
    expect(confirmed.hasSessionGrant, isTrue);
    expect(confirmed.isConfirmation, isTrue);
  });

  test("parses confirmation and expired auth redirects from hash or query", () {
    final confirmed = AuthCallback.parse(
      Uri.parse("https://helloelpis.com/app/#access_token=tok&type=signup"),
    );
    expect(confirmed.hasSessionGrant, isTrue);
    expect(confirmed.isConfirmation, isTrue);
    expect(confirmed.hasError, isFalse);

    final expired = AuthCallback.parse(
      Uri.parse(
        "https://helloelpis.com/app/?error=access_denied&error_code=otp_expired&error_description=Email+link+is+invalid+or+has+expired",
      ),
    );
    expect(expired.hasError, isTrue);
    expect(expired.errorCode, "otp_expired");

    final hashedError = AuthCallback.parse(
      Uri.parse(
        "https://helloelpis.com/app/#error=access_denied&error_code=otp_expired",
      ),
    );
    expect(hashedError.hasError, isTrue);
  });

  test("pending PKCE recovery does not override an explicit signup callback", () {
    final signup = AuthCallback.parse(
      Uri.parse("https://helloelpis.com/app/?code=abc&type=signup"),
    );
    expect(signup.isRecoveryFlow(pendingPkceRecovery: true), isFalse);

    final untyped = AuthCallback.parse(
      Uri.parse("https://helloelpis.com/app/?code=abc"),
    );
    expect(untyped.isRecoveryFlow(pendingPkceRecovery: true), isTrue);
    expect(untyped.isRecoveryFlow(pendingPkceRecovery: false), isFalse);

    final recovery = AuthCallback.parse(
      Uri.parse("https://helloelpis.com/app/#access_token=tok&type=recovery"),
    );
    expect(recovery.isRecoveryFlow(pendingPkceRecovery: false), isTrue);
  });

  testWidgets("password toggle shows and hides the password on a phone", (
    tester,
  ) async {
    await setPhone(tester, width: 320);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AuthScreen())),
    );
    await tester.pump();

    expect(find.byKey(const Key("password-visibility-toggle")), findsOneWidget);
    expect(
      find.byKey(const Key("confirm-password-visibility-toggle")),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).at(1), "secret-password");
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isTrue,
    );

    await tester.tap(find.byKey(const Key("password-visibility-toggle")));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isFalse,
    );
    expect(find.byTooltip("Ocultar senha"), findsOneWidget);

    await tester.tap(find.byKey(const Key("password-visibility-toggle")));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("login password field also has a visibility toggle", (
    tester,
  ) async {
    await setPhone(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AuthScreen())),
    );
    await tester.pump();
    await tester.tap(find.text("Entrar").first);
    await tester.pump();

    expect(find.byKey(const Key("password-visibility-toggle")), findsOneWidget);
    expect(
      find.byKey(const Key("confirm-password-visibility-toggle")),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key("password-visibility-toggle")));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isFalse,
    );
  });

  testWidgets("welcome screen greets the user after email confirmation", (
    tester,
  ) async {
    await setPhone(tester);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AuthWelcomeScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.text("E-mail confirmado, bem-vindo ao Elpis"), findsOneWidget);
    expect(find.text("Continuar"), findsOneWidget);
  });

  testWidgets("expired confirmation link shows resend and login actions", (
    tester,
  ) async {
    await setPhone(tester);
    AuthCallback.current = AuthCallback.parse(
      Uri.parse(
        "https://helloelpis.com/app/#error=access_denied&error_code=otp_expired",
      ),
    );

    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Este link expirou ou não é válido"), findsOneWidget);
    expect(find.text("Reenviar e-mail de confirmação"), findsOneWidget);
    expect(find.text("Entrar"), findsOneWidget);
  });

  testWidgets("login mode is available after an expired confirmation link", (
    tester,
  ) async {
    await setPhone(tester);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AuthScreen(initialMode: "signin")),
      ),
    );
    await tester.pump();
    expect(
      find.text(
        "Entre com a sua conta. Suas conversas e o seu perfil ficam só com você.",
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key("password-visibility-toggle")), findsOneWidget);
  });

  testWidgets("expired link screen can be pumped on its own", (tester) async {
    await setPhone(tester);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AuthLinkErrorScreen()),
      ),
    );
    await tester.pump();
    expect(find.text("Este link expirou ou não é válido"), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
