import "dart:io";
import "dart:ui" as ui;

import "package:elpis/app.dart";
import "package:flutter/rendering.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

Future<void> _save(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key("screenshot-root")),
  );
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2));
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  final dir = Directory("/opt/cursor/artifacts");
  if (!dir.existsSync()) dir.createSync(recursive: true);
  File("${dir.path}/$name.png").writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const RepaintBoundary(
        key: Key("screenshot-root"),
        child: ElpisApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
  }

  final capture = Platform.environment["CAPTURE_SCREENSHOTS"] == "1";

  testWidgets("capture onboarding language screens", (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pump(tester);
    await _save(tester, "onboarding-language");
  }, skip: !capture);

  for (final language in [
    ("pt", "Português", "Como posso ajudar hoje?", "Conta"),
    ("es", "Español", "¿Cómo puedo ayudarte hoy?", "Cuenta"),
    ("en", "English", "How can I help today?", "Account"),
  ]) {
    testWidgets("capture ${language.$1} chat and settings", (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester);
      await tester.tap(find.text(language.$2));
      await tester.pump();
      await tester.enterText(find.byType(TextField), "Ana");
      await tester.pump();
      final continueLabel = language.$1 == "en" ? "Continue" : "Continuar";
      await tester.tap(find.text(continueLabel));
      await tester.pump();
      await tester.tap(find.text(continueLabel));
      await tester.pump();
      final enter = language.$1 == "es"
          ? "Entrar a Elpis"
          : language.$1 == "en"
          ? "Enter Elpis"
          : "Entrar no Elpis";
      await tester.tap(find.text(enter));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text(language.$3), findsOneWidget);
      await _save(tester, "chat-${language.$1}");

      await tester.tap(find.text(language.$4));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await _save(tester, "settings-${language.$1}");
    }, skip: !capture);
  }
}
