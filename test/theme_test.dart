import "package:elpis/app.dart";
import "package:elpis/core/theme.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      "conductor.profile.v1":
          '{"displayName":"Ana","language":"en","dialect":"en-US","stateCode":"MA","completed":true}',
    });
    ElpisColors.apply(ElpisPalette.light);
  });

  Future<void> openSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ElpisApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.text("Account"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
  }

  testWidgets("settings can switch among light, dark, Elpis, and system", (
    tester,
  ) async {
    await openSettings(tester);
    expect(find.text("Appearance"), findsOneWidget);
    expect(find.byKey(const Key("settings-theme-system")), findsOneWidget);

    await tester.tap(find.byKey(const Key("settings-theme-dark")));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(ElpisColors.logoStyle, ElpisLogoStyle.white);
    expect(ElpisColors.ivory, ElpisPalette.dark.ivory);

    await tester.tap(find.byKey(const Key("settings-theme-elpis")));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(ElpisColors.logoStyle, ElpisLogoStyle.twoTone);
    expect(ElpisColors.sage, ElpisPalette.elpis.sage);

    await tester.tap(find.byKey(const Key("settings-theme-light")));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(ElpisColors.logoStyle, ElpisLogoStyle.black);
    expect(ElpisColors.ivory, ElpisPalette.light.ivory);

    await tester.tap(find.byKey(const Key("settings-theme-system")));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);
  });

  testWidgets("switching to dark recolors the services tab", (tester) async {
    await openSettings(tester);
    await tester.tap(find.byKey(const Key("settings-theme-dark")));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.text("Services"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor ?? ElpisColors.ivory, ElpisPalette.dark.ivory);
    expect(ElpisColors.ivory, ElpisPalette.dark.ivory);
    final title = tester.widget<Text>(find.text("Elpis").first);
    expect(title.style?.color, ElpisPalette.dark.deep);
  });
}
