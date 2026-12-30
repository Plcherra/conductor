import "package:elpis/app.dart";
import "package:elpis/core/copy.dart";
import "package:elpis/features/account/auth_screen.dart";
import "package:elpis/features/account/connections_screen.dart";
import "package:elpis/features/chat/chat_screen.dart";
import "package:elpis/models/chat_message.dart";
import "package:elpis/models/conversation.dart";
import "package:elpis/services/detect.dart";
import "package:elpis/services/history_store.dart";
import "package:elpis/services/linked_account_store.dart";
import "package:elpis/services/mock_assistant.dart";
import "package:elpis/services/sync_failure.dart";
import "package:elpis/state/chat_controller.dart";
import "package:flutter/rendering.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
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

  test(
    "detects MyChart, MassHealth, plate renewal, and another state's DMV",
    () {
      expect(detectIntent("Preciso entrar no MyChart."), "mychart");
      expect(detectIntent("I need to book a clinic appointment."), "clinic_appointment");
      expect(detectIntent("Preciso de ajuda com o MassHealth."), "masshealth");
      expect(detectIntent("Quero renovar a placa do carro."), "plate_renewal");
      expect(
        detectIntent("Quero ver o status do meu caso no USCIS."),
        "uscis_case",
      );
      expect(
        detectIntent("Quero renovar a carteira na Califórnia."),
        "dmv_other",
      );
      expect(detectStateCode("Quero renovar a carteira na Califórnia."), "CA");
    },
  );

  test("restored conversation keeps the user message before the reply", () {
    final conversation = Conversation.fromJson({
      "id": "c-1",
      "title": "Quero renovar a placa do carro.",
      "language": "pt",
      "updatedAt": "2026-12-29T03:30:51.000Z",
      "messages": [
        {
          "id": "m-2",
          "role": "assistant",
          "text": "Vamos renovar a placa.",
          "createdAt": "2026-12-29T03:30:51.121Z",
        },
        {
          "id": "m-1",
          "role": "user",
          "text": "Quero renovar a placa do carro.",
          "createdAt": "2026-12-29T03:30:50.258Z",
        },
      ],
    });
    expect(conversation.messages.first.isUser, isTrue);
    expect(conversation.messages.last.isUser, isFalse);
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

  testWidgets("chat is the home and completes an RMV example", (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Elpis"), findsOneWidget);
    expect(find.text("Como posso ajudar hoje?"), findsOneWidget);
    expect(find.text("Conversa"), findsOneWidget);
    expect(find.text("Serviços"), findsOneWidget);
    expect(find.text("Contas"), findsOneWidget);
    expect(find.text("Conta"), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      "Quero renovar minha carteira de motorista no RMV.",
    );
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    expect(find.text("Elpis está pensando"), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.textContaining("Vamos renovar sua carteira"), findsOneWidget);
    expect(find.text("Próximos passos"), findsOneWidget);
    expect(find.text("Na ligação, diga"), findsOneWidget);
    expect(find.text("Preparar renovação"), findsOneWidget);
    expect(find.text("Ligar para o RMV"), findsOneWidget);

    await tester.ensureVisible(find.text("Preparar renovação"));
    await tester.pump();
    await tester.tap(find.text("Preparar renovação"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Preparar a renovação"), findsOneWidget);
    expect(find.textContaining("não pede senha"), findsOneWidget);
  });

  testWidgets("mobile account tab shows the saved profile", (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.text("Conta"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text("Sua conta"), findsOneWidget);
    expect(find.text("Ana"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("Editar perfil"),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text("Editar perfil"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("Privacidade"),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text("Privacidade"), findsOneWidget);
    expect(find.text("Termos"), findsOneWidget);
  });

  testWidgets("account screen can create an account or sign in", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AuthScreen())),
    );
    await tester.pump();

    expect(find.text("Criar conta"), findsWidgets);
    expect(find.text("Entrar"), findsWidgets);
    await tester.tap(find.text("Entrar").first);
    await tester.pump();
    expect(
      find.text(
        "Entre com a sua conta. Suas conversas e o seu perfil ficam só com você.",
      ),
      findsOneWidget,
    );
    expect(find.text("Esqueci minha senha"), findsOneWidget);
    expect(find.text("Privacidade"), findsOneWidget);
    expect(find.text("Termos"), findsOneWidget);
  });

  testWidgets("onboarding starts with language, then country and state", (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Português"), findsOneWidget);
    expect(find.text("Español"), findsOneWidget);
    expect(find.text("English"), findsOneWidget);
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
    await tester.tap(find.text("Entrar a Elpis"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("¿Cómo puedo ayudarte hoy?"), findsOneWidget);
    expect(find.text("Quiero renovar la placa del carro."), findsOneWidget);
  });

  testWidgets(
    "official account starts a session instead of a fake connection",
    (tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ElpisApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      await tester.tap(find.text("Contas"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      expect(find.text("Já tenho conta"), findsNothing);
      expect(find.text("Gmail"), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text("Yahoo Mail"),
        240,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text("Yahoo Mail"), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text("iCloud Mail"),
        240,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text("iCloud Mail"), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text("myRMV"),
        240,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text("myRMV"), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text("USCIS Case Status"),
        240,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text("USCIS Case Status"), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text("my Social Security"),
        240,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text("my Social Security"), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text("myRMV"),
        -240,
        scrollable: find.byType(Scrollable).last,
      );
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

  testWidgets("plate renewal prepares the official myRMV steps", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.text("Quero renovar a placa do carro."));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.textContaining("Vamos renovar a placa"), findsOneWidget);
    await tester.ensureVisible(find.text("Preparar a placa"));
    await tester.pump();
    await tester.tap(find.text("Preparar a placa"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Renovar a placa"), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, "1ABC23");
    await tester.tap(find.text("O seguro do veículo está ativo."));
    await tester.tap(
      find.text("Não há tickets, excise tax nem EZ-Pass pendentes."),
    );
    await tester.pump();
    expect(find.textContaining("Use a placa 1ABC23"), findsOneWidget);
    expect(find.text("Abrir myRMV", skipOffstage: false), findsOneWidget);
  });

  testWidgets("chat title stays on one line at 320px", (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Elpis"), findsOneWidget);
    expect(find.text("Conversa"), findsOneWidget);
    expect(find.text("Serviços"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("Quero renovar minha carteira de motorista no RMV."),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text("Quero renovar minha carteira de motorista no RMV."),
      findsOneWidget,
    );
    final title = tester.renderObject<RenderParagraph>(find.text("Elpis"));
    expect(title.size.height, lessThan(30));
    expect(tester.takeException(), isNull);
  });

  testWidgets("RMV appointment prepares the official waitlist steps", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.enterText(
      find.byType(TextField),
      "Preciso marcar horário no RMV.",
    );
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 450));

    expect(
      find.textContaining("Schedule a Service Center Appointment"),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text("Preparar o horário"));
    await tester.pump();
    await tester.tap(find.text("Preparar o horário"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Preparar o horário"), findsWidgets);
    await tester.enterText(find.byType(TextField).last, "Boston");
    await tester.pump();
    expect(find.textContaining("Boston"), findsWidgets);
    expect(find.text("Abrir myRMV"), findsOneWidget);
  });

  test("save and sync errors are translated in Portuguese and Spanish", () {
    expect(
      UiCopy.portuguese.saveFailed,
      "Não foi possível salvar a conversa. Tente de novo.",
    );
    expect(
      UiCopy.spanish.saveFailed,
      "No se pudo guardar la conversación. Inténtalo de nuevo.",
    );
    expect(UiCopy.portuguese.retry, "Tentar de novo");
    expect(UiCopy.spanish.retry, "Reintentar");
    expect(UiCopy.english.saveFailed, "Could not save the conversation. Try again.");
    expect(UiCopy.english.retry, "Try again");
  });

  test(
    "merge keeps local messages when remote conversations are incomplete",
    () {
      final local = [
        Conversation(
          id: "c-1",
          title: "Placa",
          language: "pt",
          updatedAt: DateTime.utc(2026, 12, 29, 4),
          messages: [
            ChatMessage(
              id: "m-1",
              role: MessageRole.user,
              text: "Quero renovar a placa do carro.",
              createdAt: DateTime.utc(2026, 12, 29, 4),
            ),
          ],
        ),
      ];
      final remote = [
        Conversation(
          id: "c-1",
          title: "Placa",
          language: "pt",
          updatedAt: DateTime.utc(2026, 12, 29, 4),
          messages: const [],
        ),
      ];
      final merged = mergeConversationHistory(local, remote);
      expect(merged.single.messages.single.id, "m-1");
      expect(conversationHistoryNeedsUpload(merged, remote), isTrue);
    },
  );

  test(
    "history store keeps a local copy when there is no remote session",
    () async {
      const store = HistoryStore();
      await store.save([
        Conversation(
          id: "c-local",
          title: "Oi",
          language: "pt",
          updatedAt: DateTime.utc(2026, 12, 29),
          messages: const [],
        ),
      ]);
      final snapshot = await store.load();
      expect(snapshot.syncFailed, isFalse);
      expect(snapshot.conversations.single.id, "c-local");
    },
  );

  testWidgets("chat shows a retryable save error when history sync fails", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = _FailingHistoryStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [historyStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(home: ChatScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.enterText(
      find.byType(TextField),
      "Quero renovar a placa do carro.",
    );
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 450));

    expect(
      find.text("Não foi possível salvar a conversa. Tente de novo."),
      findsOneWidget,
    );
    expect(find.text("Tentar de novo"), findsOneWidget);

    store.failSave = false;
    await tester.tap(find.text("Tentar de novo"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(
      find.text("Não foi possível salvar a conversa. Tente de novo."),
      findsNothing,
    );
  });

  testWidgets("linked-account save errors stay visible with a retry", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = _FailingLinkedAccountStore();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ConnectionsScreen(
            language: "pt",
            stateCode: "MA",
            linkedAccountStore: store,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.text("Conectar exemplo").first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(
      find.text("Não foi possível salvar a conta conectada. Tente de novo."),
      findsOneWidget,
    );
    expect(find.text("Tentar de novo"), findsOneWidget);
    expect(find.text("Tirar exemplo"), findsOneWidget);
    expect(find.text("Conectar Gmail"), findsOneWidget);

    store.failSave = false;
    await tester.tap(find.text("Tentar de novo"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(
      find.text("Não foi possível salvar a conta conectada. Tente de novo."),
      findsNothing,
    );
  });

  testWidgets("a later successful account save keeps an earlier failed retry", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = _FailingLinkedAccountStore()
      ..failSave = false
      ..failIds.add("outlook");
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ConnectionsScreen(
            language: "pt",
            stateCode: "MA",
            linkedAccountStore: store,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.text("Conectar exemplo").first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(
      find.text("Não foi possível salvar a conta conectada. Tente de novo."),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text("Yahoo Mail"),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    final yahooConnect = find.descendant(
      of: find.ancestor(
        of: find.text("Yahoo Mail"),
        matching: find.byType(Container),
      ),
      matching: find.text("Conectar exemplo"),
    );
    await tester.ensureVisible(yahooConnect);
    await tester.pump();
    await tester.tap(yahooConnect);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(store.ids, containsAll(["outlook", "yahoo"]));
    expect(find.text("Tirar exemplo", skipOffstage: false), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.text("Não foi possível salvar a conta conectada. Tente de novo."),
      -240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.text("Não foi possível salvar a conta conectada. Tente de novo."),
      findsOneWidget,
    );
    expect(find.text("Tentar de novo"), findsOneWidget);
  });
}

class _FailingHistoryStore extends HistoryStore {
  bool failSave = true;

  @override
  Future<void> save(List<Conversation> conversations) async {
    await super.save(conversations);
    if (failSave) throw const SyncFailure();
  }
}

class _FailingLinkedAccountStore extends LinkedAccountStore {
  bool failSave = true;
  final failIds = <String>{};
  final ids = <String>{};

  @override
  Future<LinkedAccountSnapshot> load() async {
    return LinkedAccountSnapshot(ids: {...ids});
  }

  @override
  Future<void> setLinked(String id, bool linked) async {
    if (linked) {
      ids.add(id);
    } else {
      ids.remove(id);
    }
    if (failSave || failIds.contains(id)) throw const SyncFailure();
  }
}
