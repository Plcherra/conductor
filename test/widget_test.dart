import "package:conductor/app.dart";
import "package:conductor/services/detect.dart";
import "package:conductor/services/mock_assistant.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1": '{"displayName":"Ana","language":"pt","dialect":"pt-BR","stateCode":"MA","completed":true}',
    });
  });

  test("detects Portuguese RMV renewal", () {
    const message = "Quero renovar minha carteira de motorista no RMV.";
    expect(detectLanguage(message), "pt");
    expect(detectIntent(message), "rmv_renewal");
  });

  test("detects Spanish clinic appointment", () {
    const message = "Necesito hacer una cita en la clínica.";
    expect(detectLanguage(message), "es");
    expect(detectIntent(message), "clinic_appointment");
  });

  test("detects MyChart, MassHealth, and another state's DMV", () {
    expect(detectIntent("Preciso entrar no MyChart."), "mychart");
    expect(detectIntent("Preciso de ajuda com o MassHealth."), "masshealth");
    expect(
      detectIntent("Quero renovar a carteira na Califórnia."),
      "dmv_other",
    );
    expect(detectStateCode("Quero renovar a carteira na Califórnia."), "CA");
  });

  test("mock assistant returns steps and an English script", () async {
    const assistant = MockAssistant();
    final reply = await assistant.respond(
      message: "Preciso marcar horário no RMV.",
      language: "pt",
    );
    expect(reply.language, "pt");
    expect(reply.nextSteps, isNotEmpty);
    expect(reply.englishScript, contains("RMV"));
  });

  testWidgets("chat screen shows Conductor and completes an RMV example", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ConductorApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Conductor"), findsOneWidget);
    expect(find.text("Olá, Ana"), findsOneWidget);
    expect(find.text("Habilidades"), findsOneWidget);
    expect(find.text("Contas oficiais"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("RMV Massachusetts"),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text("RMV Massachusetts"), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text("Falar com o Conductor"),
      -240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text("Falar com o Conductor"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Como posso ajudar hoje?"), findsOneWidget);

    await tester.tap(
      find.text("Quero renovar minha carteira de motorista no RMV."),
    );
    await tester.pump();
    expect(find.text("Conductor está pensando"), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.textContaining("Vamos renovar sua carteira"), findsOneWidget);
    expect(find.text("Próximos passos"), findsOneWidget);
    expect(find.text("Na ligação, diga"), findsOneWidget);
    expect(find.text("Preparar renovação"), findsOneWidget);
    expect(find.text("Ligar para o RMV"), findsOneWidget);

    await tester.drag(
      find.byKey(const Key("conversation-list")),
      const Offset(0, -1400),
    );
    await tester.pump();
    await tester.tap(find.text("Preparar renovação"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Preparar a renovação"), findsOneWidget);
    expect(find.textContaining("não pede senha"), findsOneWidget);
  });

  testWidgets("onboarding starts with language, then country and state", (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ConductorApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Português"), findsOneWidget);
    expect(find.text("Español"), findsOneWidget);
    expect(find.textContaining("dialeto"), findsNothing);
    await tester.tap(find.text("Español"));
    await tester.pump();
    await tester.enterText(find.byType(TextField), "Ana");
    await tester.pump();
    await tester.tap(find.text("Continuar"));
    await tester.pump();
    expect(find.text("¿De qué país eres?"), findsOneWidget);
    await tester.tap(find.text("Puerto Rico"));
    await tester.pump();
    await tester.tap(find.text("Continuar"));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text("California (CA)"),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text("California (CA)"));
    await tester.pump();
    await tester.tap(find.text("Entrar a Conductor"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Hola, Ana"), findsOneWidget);
    expect(find.text("Puerto Rico"), findsOneWidget);
    expect(find.text("California"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("DMV de tu estado"),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text("DMV de tu estado"), findsOneWidget);
  });

  testWidgets(
    "official account starts a session instead of a fake connection",
    (tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ConductorApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      await tester.tap(find.text("Contas oficiais"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      expect(find.text("Já tenho conta"), findsNothing);
      expect(find.text("myRMV"), findsOneWidget);
      expect(find.textContaining("não se ligam com uma senha"), findsOneWidget);
      await tester.tap(find.text("Começar").first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      expect(find.text("Abrir login oficial"), findsOneWidget);
      expect(find.textContaining("não recebe a senha"), findsOneWidget);
      expect(find.text("Consegui entrar"), findsOneWidget);
      await tester.tap(find.text("Consegui entrar"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text("Preparar a renovação"), findsOneWidget);
    },
  );
}
