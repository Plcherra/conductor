import "dart:io";
import "dart:math";
import "dart:ui" as ui;

import "package:elpis/app.dart";
import "package:elpis/core/horizon_mark.dart";
import "package:elpis/core/splash_colors.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }

  await load("Inter", [
    "assets/fonts/Inter-Regular.ttf",
    "assets/fonts/Inter-Medium.ttf",
    "assets/fonts/Inter-SemiBold.ttf",
    "assets/fonts/Inter-Bold.ttf",
  ]);

  final flutterRoot = Platform.environment["FLUTTER_ROOT"] ?? "${Platform.environment["HOME"]}/flutter";
  final icons = File(
    "$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf",
  );
  if (icons.existsSync()) {
    final loader = FontLoader("MaterialIcons")
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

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
  setUpAll(_loadFonts);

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

  for (final theme in [
    ("light", "settings-theme-light"),
    ("dark", "settings-theme-dark"),
    ("elpis", "settings-theme-elpis"),
  ]) {
    testWidgets("capture ${theme.$1} chat onboarding settings", (tester) async {
      SharedPreferences.setMockInitialValues({
        "conductor.theme.v1": theme.$1,
      });
      await pump(tester);
      await _save(tester, "onboarding-${theme.$1}");
      await tester.tap(find.text("English"));
      await tester.pump();
      await tester.enterText(find.byType(TextField), "Ana");
      await tester.pump();
      await tester.tap(find.text("Continue"));
      await tester.pump();
      await tester.tap(find.text("Continue"));
      await tester.pump();
      await tester.tap(find.text("Enter Elpis"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text("How can I help today?"), findsOneWidget);
      await _save(tester, "chat-${theme.$1}");

      await tester.tap(find.text("Account"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await _save(tester, "settings-${theme.$1}");
    }, skip: !capture);
  }

  for (final mode in SplashAnimationMode.values) {
    testWidgets("capture splash frames for ${mode.name}", (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var frame = SplashFrame.initial;
      var part = SplashPart.bottom;
      final frames = <SplashFrame>[frame];
      final steps = mode == SplashAnimationMode.together ? 3 : 5;
      for (var i = 0; i < steps; i++) {
        frame = nextSplashFrame(
          frame: frame,
          mode: mode,
          part: part,
          random: Random(11),
        );
        frames.add(frame);
        if (mode == SplashAnimationMode.stepwise) {
          part = nextSplashPart(part);
        }
      }

      for (var i = 0; i < frames.length; i++) {
        final current = frames[i];
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key("screenshot-root"),
            child: ColoredBox(
              color: current.background,
              child: Center(
                child: CustomPaint(
                  size: const Size.square(112),
                  painter: HorizonMarkPainter(
                    top: current.top,
                    bottom: current.bottom,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await _save(tester, "splash-${mode.name}-$i");
      }
    }, skip: !capture);
  }
}
