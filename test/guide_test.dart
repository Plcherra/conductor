import "package:elpis/features/guide/phone_helper_screen.dart";
import "package:elpis/features/guide/task_guide_screen.dart";
import "package:elpis/services/guide_service.dart";
import "package:elpis/services/speech_player.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"pt","dialect":"pt-BR","stateCode":"MA","completed":true}',
    });
  });

  test("mock task plan includes official links and immigration topic", () {
    final plate = mockTaskPlan(
      goal: "Quero renovar a placa do carro.",
      language: "pt",
    );
    expect(plate.steps, isNotEmpty);
    expect(plate.officialLinks.single.url, "https://www.mass.gov/myrmv");

    final uscis = mockTaskPlan(
      goal: "Quero ver o status do meu caso no USCIS.",
      language: "pt",
    );
    expect(uscis.isImmigration, isTrue);
    expect(
      uscis.officialLinks.any((link) => link.url.contains("uscis.gov")),
      isTrue,
    );
  });

  test("mock phone script stays in English with a translation", () {
    final script = mockPhoneScript(
      description: "ligar para o MassHealth",
      language: "pt",
    );
    expect(script.englishScript, contains("Hello"));
    expect(script.englishScript, contains("MassHealth"));
    expect(script.englishScript, isNot(contains("ligar")));
    expect(script.translation, contains("MassHealth"));
    expect(script.practiceTurns, isNotEmpty);
  });

  testWidgets("checklist can be checked off and saved locally", (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: TaskGuideScreen(
            language: "pt",
            goal: "Quero renovar a placa do carro.",
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Renovar a placa"), findsOneWidget);
    expect(find.textContaining("não é aconselhamento jurídico"), findsOneWidget);
    await tester.tap(find.text("Separe os documentos desta lista"));
    await tester.pump();
    expect(find.textContaining("1 de 4 passos"), findsOneWidget);
    expect(find.text("Progresso salvo neste aparelho."), findsOneWidget);
  });

  testWidgets("phone helper builds a script and opens practice mode", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PhoneHelperScreen(
          language: "pt",
          speechPlayer: _SilentSpeech(),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining("não é aconselhamento jurídico"), findsOneWidget);
    expect(find.textContaining("não faz a ligação"), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      "ligar para uma clínica",
    );
    await tester.tap(find.text("Preparar o roteiro"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text("Ligação em inglês"), findsOneWidget);
    expect(find.text("Na ligação, diga"), findsOneWidget);
    expect(find.text("Tradução"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("Praticar em voz alta"),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text("Praticar em voz alta"));
    await tester.pump();
    expect(find.text("Eles dizem"), findsOneWidget);
    await tester.tap(find.text("Próxima fala"));
    await tester.pump();
    expect(find.text("Você diz"), findsOneWidget);
  });
}

class _SilentSpeech extends SpeechPlayer {
  @override
  Future<void> speak(String text, {String language = "en"}) async {}

  @override
  Future<void> stop() async {}
}
