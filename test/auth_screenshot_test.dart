import "dart:io";
import "dart:ui" as ui;

import "package:elpis/core/theme.dart";
import "package:elpis/features/account/auth_link_error_screen.dart";
import "package:elpis/features/account/auth_screen.dart";
import "package:elpis/features/account/auth_welcome_screen.dart";
import "package:elpis/l10n/app_localizations.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

Future<void> _loadFonts() async {
  Future<void> load(String family, String path) async {
    final loader = FontLoader(family)..addFont(rootBundle.load(path));
    await loader.load();
  }

  await load("Outfit", "assets/fonts/Outfit-Variable.ttf");
  await load("Fraunces", "assets/fonts/Fraunces-Regular.ttf");
  final flutterRoot =
      Platform.environment["FLUTTER_ROOT"] ?? "/tmp/flutter-install/flutter";
  final icons = File(
    "$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf",
  );
  if (icons.existsSync()) {
    final bytes = icons.readAsBytesSync();
    final loader = FontLoader("MaterialIcons")
      ..addFont(Future.value(ByteData.sublistView(bytes)));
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

Widget _harness(Widget home) {
  return RepaintBoundary(
    key: const Key("screenshot-root"),
    child: ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ElpisTheme.light(),
        locale: const Locale("pt", "BR"),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: home,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final capture = Platform.environment["CAPTURE_SCREENSHOTS"] == "1";

  setUp(() {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"pt","dialect":"pt-BR","countryCode":"BR","stateCode":"MA","completed":false,"languageChosen":true}',
    });
  });

  testWidgets("capture PT login with password toggle", (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(const AuthScreen(initialMode: "signin")));
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(1), "senha-secreta");
    await tester.tap(find.byKey(const Key("password-visibility-toggle")));
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await _save(tester, "login_password_toggle_pt_ready");
  }, skip: !capture);

  testWidgets("capture PT welcome after confirm", (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(const AuthWelcomeScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await _save(tester, "welcome_after_confirm_pt_phone");
  }, skip: !capture);

  testWidgets("capture PT expired link screen", (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(const AuthLinkErrorScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await _save(tester, "expired_link_pt_phone");
  }, skip: !capture);
}
