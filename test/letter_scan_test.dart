import "package:elpis/features/letter/letter_scan_screen.dart";
import "package:elpis/l10n/strings.dart";
import "package:elpis/models/letter_explanation.dart";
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

  test(
    "letter explanations keep highlighted deadlines and checklist items",
    () {
      final explanation = LetterExplanation.fromJson({
        "whatItIs": "Aviso de renovação",
        "whoSentIt": "MassHealth",
        "whatItAsks": "Envie comprovante de renda",
        "deadlines": [
          {
            "date": "2026-01-15",
            "label": "Devolver o formulário",
            "originalText": "January 15, 2026",
          },
        ],
        "amounts": [
          {"amount": "\$25.00", "label": "Taxa"},
        ],
        "nextSteps": ["Junte os papéis", "Ligue se precisar de intérprete"],
        "caution": "Confira o prazo na carta original.",
      });

      expect(explanation.deadlines.single.date, "2026-01-15");
      expect(explanation.nextSteps, hasLength(2));
      expect(explanation.summaryForChat(), contains("MassHealth"));
      expect(explanation.summaryForChat(), contains("2026-01-15"));
      expect(
        explanation.summaryForChat(maxLength: 12).length,
        lessThanOrEqualTo(12),
      );
    },
  );

  test("letter strings exist in every language", () {
    for (final language in ["en", "pt", "es"]) {
      final l10n = l10nFor(language);
      expect(l10n.letterTitle, isNotEmpty);
      expect(l10n.letterCaution, isNotEmpty);
      expect(l10n.letterTakePhoto, isNotEmpty);
      expect(l10n.letterUploadPdf, isNotEmpty);
    }
    expect(l10nFor("en").letterTitle, "Read a letter");
    expect(l10nFor("pt").letterTitle, "Ler uma carta");
    expect(l10nFor("es").letterTitle, "Leer una carta");
  });

  testWidgets("letter scan screen offers camera, photo, and PDF actions", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LetterScanScreen())),
    );
    await tester.pump();

    expect(find.text("Ler uma carta"), findsOneWidget);
    expect(find.text("Tirar foto"), findsOneWidget);
    expect(find.text("Escolher foto"), findsOneWidget);
    expect(find.text("Enviar PDF"), findsOneWidget);
  });
}
