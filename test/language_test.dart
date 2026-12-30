import "package:elpis/app.dart";
import "package:elpis/core/locale_config.dart";
import "package:elpis/l10n/strings.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(390, 844)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
  }

  testWidgets("onboarding language choice offers PT, ES, and EN in native labels", (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpApp(tester);

    expect(find.text("Português"), findsOneWidget);
    expect(find.text("Español"), findsOneWidget);
    expect(find.text("English"), findsOneWidget);

    await tester.tap(find.text("English"));
    await tester.pump();
    expect(find.text("What should we call you?"), findsOneWidget);
    expect(find.text("Como podemos chamar você?"), findsNothing);
    expect(find.text("¿Cómo te llamamos?"), findsNothing);
  });

  testWidgets("settings language change updates chat, tabs, and services", (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"pt","countryCode":"BR","dialect":"pt-BR","stateCode":"MA","completed":true,"languageChosen":true}',
    });
    await pumpApp(tester);

    expect(find.text("Como posso ajudar hoje?"), findsOneWidget);
    expect(find.text("Conversa"), findsOneWidget);
    expect(find.text("Serviços"), findsOneWidget);
    expect(find.text("Contas"), findsOneWidget);
    expect(find.text("PT"), findsNothing);
    expect(find.text("ES"), findsNothing);

    await tester.tap(find.text("Conta"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text("Configurações"), findsOneWidget);
    expect(find.text("Idioma"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("Privacidade"),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text("Privacidade"), findsOneWidget);
    expect(find.text("Termos"), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key("settings-language-en")),
      -240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key("settings-language-en")));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.scrollUntilVisible(
      find.text("Settings"),
      -240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text("Settings"), findsOneWidget);
    expect(find.text("Language"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("Privacy"),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text("Privacy"), findsOneWidget);
    expect(find.text("Terms"), findsOneWidget);
    expect(find.text("Privacidade"), findsNothing);
    expect(find.text("Configurações"), findsNothing);
    expect(find.text("Chat"), findsOneWidget);
    expect(find.text("Services"), findsOneWidget);
    expect(find.text("Accounts"), findsOneWidget);
    expect(find.text("Account"), findsOneWidget);
    expect(find.text("Serviços"), findsNothing);
    expect(find.text("Contas"), findsNothing);

    await tester.tap(find.text("Chat"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text("How can I help today?"), findsOneWidget);
    expect(find.text("Como posso ajudar hoje?"), findsNothing);
    expect(find.text("I want to renew my car plate."), findsOneWidget);

    await tester.tap(find.text("Services"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text("Hello, Ana"), findsOneWidget);
    expect(find.text("Skills"), findsOneWidget);
    expect(find.text("Olá, Ana"), findsNothing);
    expect(find.text("Habilidades"), findsNothing);
  });

  testWidgets("wide layout rail follows the settings language", (tester) async {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"pt","countryCode":"BR","dialect":"pt-BR","stateCode":"MA","completed":true,"languageChosen":true}',
    });
    await pumpApp(tester, size: const Size(1200, 900));

    expect(find.text("Conversas"), findsOneWidget);
    expect(find.text("Habilidades"), findsOneWidget);
    expect(find.text("Serviços"), findsOneWidget);
    expect(find.text("Preparar uma ligação"), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key("settings-language-es")));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final settingsBack = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.arrow_back),
    );
    expect(settingsBack, findsOneWidget);
    await tester.tap(settingsBack);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text("Conversaciones"), findsOneWidget);
    expect(find.text("Servicios"), findsOneWidget);
    expect(find.text("Preparar una llamada"), findsOneWidget);
    expect(find.text("Conversas"), findsNothing);
    expect(find.text("Preparar uma ligação"), findsNothing);
  });

  testWidgets("no fallback-language leaks on Spanish chat and tabs", (tester) async {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"es","countryCode":"MX","dialect":"es-MX","stateCode":"MA","completed":true,"languageChosen":true}',
    });
    await pumpApp(tester);

    expect(find.text("¿Cómo puedo ayudarte hoy?"), findsOneWidget);
    expect(find.text("Como posso ajudar hoje?"), findsNothing);
    expect(find.text("How can I help today?"), findsNothing);
    expect(find.text("Servicios"), findsOneWidget);
    expect(find.text("Serviços"), findsNothing);
    expect(find.text("Cuentas"), findsOneWidget);
    expect(find.text("Contas"), findsNothing);

    await tester.tap(find.text("Servicios"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text("Hola, Ana"), findsOneWidget);
    expect(find.text("Olá, Ana"), findsNothing);
    expect(find.text("Hello, Ana"), findsNothing);
  });

  testWidgets("suggestion chips stay fully visible at 390px", (tester) async {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"pt","countryCode":"BR","dialect":"pt-BR","stateCode":"MA","completed":true,"languageChosen":true}',
    });
    await pumpApp(tester);

    await tester.tap(find.text("Quero renovar a placa do carro."));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 450));

    final chip = find.text("O seguro não aparece no RMV.");
    expect(chip, findsOneWidget);
    final box = tester.getRect(chip);
    expect(box.left, greaterThanOrEqualTo(0));
    expect(box.right, lessThanOrEqualTo(390));
    expect(find.text("Contas"), findsOneWidget);
    expect(find.text("Serviços"), findsOneWidget);
  });

  test("supported languages come from config", () {
    expect(LocaleConfig.languageCodes, ["pt", "es", "en"]);
    expect(l10nFor("en").settings, "Settings");
  });
}
