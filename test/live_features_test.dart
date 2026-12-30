import "package:elpis/core/locale_config.dart";
import "package:elpis/features/account/connections_screen.dart";
import "package:elpis/features/chat/chat_errors.dart";
import "package:elpis/features/chat/chat_screen.dart";
import "package:elpis/l10n/strings.dart";
import "package:elpis/plugins/connectable_catalog.dart";
import "package:elpis/models/assistant_reply.dart";
import "package:elpis/models/chat_message.dart";
import "package:elpis/services/assistant_service.dart";
import "package:elpis/services/calendar_service.dart";
import "package:elpis/state/chat_controller.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:intl/date_symbol_data_local.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"pt","dialect":"pt-BR","stateCode":"MA","completed":true}',
    });
    await initializeDateFormatting("pt_BR");
    await initializeDateFormatting("es");
    await initializeDateFormatting("en_US");
  });

  test("chat loading and error strings exist in every language", () {
    for (final language in LocaleConfig.languageCodes) {
      final l10n = l10nFor(language);
      expect(l10n.thinking, isNotEmpty);
      expect(l10n.errorRetry, isNotEmpty);
      expect(l10n.chatRateLimited, isNotEmpty);
      expect(l10n.chatTooLong, isNotEmpty);
      expect(l10n.calendarConnect, isNotEmpty);
      expect(l10n.comingSoon, isNotEmpty);
    }
    expect(l10nFor("en").comingSoon, isNot(l10nFor("pt").comingSoon));
  });

  test("chat error codes map to localized retry text", () {
    expect(chatErrorText("rate_limited", "pt"), l10nFor("pt").chatRateLimited);
    expect(chatErrorText("too_long", "es"), l10nFor("es").chatTooLong);
    expect(chatErrorText("unauthorized", "en"), l10nFor("en").chatUnauthorized);
    expect(chatErrorText("chat_failed", "pt"), l10nFor("pt").errorRetry);
    expect(chatErrorText("unknown_code", "en"), l10nFor("en").errorRetry);
  });

  test("connectable catalog keeps Gmail and Calendar without mail stubs", () {
    final ids = ConnectableCatalog.all.map((account) => account.id).toList();
    expect(ids, containsAll(["gmail", "google-calendar"]));
    expect(ids, isNot(contains("outlook")));
    expect(ids, isNot(contains("yahoo")));
    expect(AssistantService().usesRemote, isFalse);
  });

  testWidgets("chat shows a localized loading state while a reply is pending", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assistantServiceProvider.overrideWithValue(_DelayedAssistant()),
        ],
        child: const MaterialApp(home: ChatScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.enterText(find.byType(TextField), "Preciso de ajuda.");
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    expect(find.text("Elpis está pensando"), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text("Resposta de teste."), findsOneWidget);
  });

  testWidgets("chat shows a localized error when the live assistant fails", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assistantServiceProvider.overrideWithValue(
            _FailingAssistant("rate_limited"),
          ),
        ],
        child: const MaterialApp(home: ChatScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.enterText(find.byType(TextField), "Preciso de ajuda.");
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(
      find.text("Houve mensagens demais nesta hora. Espere e tente de novo."),
      findsOneWidget,
    );
  });

  testWidgets("Gmail stays coming soon and Calendar uses the real flow", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final calendar = _FakeCalendarService();
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionsScreen(
          language: "pt",
          stateCode: "MA",
          calendarService: calendar,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Gmail"), findsOneWidget);
    expect(find.text("Outlook"), findsNothing);
    expect(find.text("Yahoo Mail"), findsNothing);
    expect(find.text("Em breve."), findsWidgets);
    await tester.scrollUntilVisible(
      find.text("Conectar Google Calendar"),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text("Conectar Google Calendar"));
    await tester.pump();
    expect(find.text("Conectar Google Calendar"), findsOneWidget);
    expect(find.text("Exemplo: horário do RMV na terça às 10:00."), findsNothing);

    await tester.tap(find.text("Conectar Google Calendar"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(calendar.started, isTrue);

    calendar.connected = true;
    calendar.events = [
      CalendarEvent(
        id: "evt-1",
        summary: "RMV",
        start: DateTime.utc(2026, 12, 31, 15),
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionsScreen(
          key: const Key("calendar-connected"),
          language: "pt",
          stateCode: "MA",
          calendarService: calendar,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.scrollUntilVisible(
      find.text("Desconectar Calendar"),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text("Desconectar Calendar"));
    await tester.pump();
    expect(find.text("O Google Calendar está conectado."), findsOneWidget);
    expect(find.textContaining("RMV"), findsWidgets);
    expect(find.text("Desconectar Calendar"), findsOneWidget);

    await tester.tap(find.text("Desconectar Calendar"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(calendar.disconnected, isTrue);
    expect(find.text("O Google Calendar foi desconectado."), findsOneWidget);
  });

  testWidgets("chat maps backend chat_failed to localized retry text", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assistantServiceProvider.overrideWithValue(
            _FailingAssistant("chat_failed"),
          ),
        ],
        child: const MaterialApp(home: ChatScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.enterText(find.byType(TextField), "Preciso de ajuda.");
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Não consegui responder agora. Tente de novo."), findsOneWidget);
    expect(find.text("chat_failed"), findsNothing);
  });

  testWidgets("calendar load errors stay visible", (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionsScreen(
          language: "es",
          stateCode: "MA",
          calendarService: _FakeCalendarService()
            ..connected = true
            ..failLoad = true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.scrollUntilVisible(
      find.text(
        "No se pudieron cargar los eventos del calendario. Inténtalo de nuevo.",
      ),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.text(
        "No se pudieron cargar los eventos del calendario. Inténtalo de nuevo.",
      ),
      findsOneWidget,
    );
    expect(find.text("Desconectar Calendar"), findsOneWidget);
    expect(find.text("Reintentar"), findsOneWidget);
  });
}

class _DelayedAssistant extends AssistantService {
  @override
  Future<AssistantReply> send({
    required String message,
    required String language,
    required List<ChatMessage> history,
    String? conversationId,
    String? userMessageId,
    String? assistantMessageId,
    String? profileState,
    String? dialect,
    String? countryCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const AssistantReply(
      language: "pt",
      intent: "general_help",
      reply: "Resposta de teste.",
      nextSteps: [],
      suggestions: [],
      source: "test",
    );
  }
}

class _FailingAssistant extends AssistantService {
  _FailingAssistant(this.code);

  final String code;

  @override
  Future<AssistantReply> send({
    required String message,
    required String language,
    required List<ChatMessage> history,
    String? conversationId,
    String? userMessageId,
    String? assistantMessageId,
    String? profileState,
    String? dialect,
    String? countryCode,
  }) async {
    throw ChatFailure(code);
  }
}

class _FakeCalendarService extends CalendarService {
  bool connected = false;
  bool failLoad = false;
  bool started = false;
  bool disconnected = false;
  List<CalendarEvent> events = const [];

  @override
  bool get available => true;

  @override
  Future<CalendarSnapshot> load() async {
    if (failLoad) {
      return CalendarSnapshot(connected: connected, failed: true);
    }
    return CalendarSnapshot(
      connected: connected,
      email: connected ? "ana@example.com" : null,
      events: events,
    );
  }

  @override
  Future<String> startConnect() async {
    started = true;
    return "https://accounts.google.com/o/oauth2/v2/auth";
  }

  @override
  Future<void> disconnect() async {
    disconnected = true;
    connected = false;
    events = const [];
  }
}
