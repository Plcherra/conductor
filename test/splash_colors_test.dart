import "package:elpis/core/splash_colors.dart";
import "package:elpis/core/theme.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

void main() {
  test("resting frames follow the active theme", () {
    final light = splashRestingFrame(ElpisAppearance.light, Brightness.light);
    expect(light.background, SplashPalette.white);
    expect(light.top, SplashPalette.nearBlack);
    expect(light.bottom, SplashPalette.nearBlack);

    final dark = splashRestingFrame(ElpisAppearance.dark, Brightness.light);
    expect(dark.background, SplashPalette.nearBlack);
    expect(dark.top, SplashPalette.white);
    expect(dark.bottom, SplashPalette.white);

    final elpis = splashRestingFrame(ElpisAppearance.elpis, Brightness.light);
    expect(elpis.background, SplashPalette.white);
    expect(elpis.top, SplashPalette.deepGreen);
    expect(elpis.bottom, SplashPalette.nearBlack);
    expect(elpis.colorsAreDistinct, isTrue);
  });

  test("rotation never lets two splash elements share a color", () {
    for (final appearance in [
      ElpisAppearance.light,
      ElpisAppearance.dark,
      ElpisAppearance.elpis,
    ]) {
      var frame = splashAnimationSeed(appearance, Brightness.light);
      expect(frame.colorsAreDistinct, isTrue, reason: "$appearance seed");
      expect(
        {frame.background, frame.top, frame.bottom},
        SplashPalette.colors.toSet(),
      );

      for (var i = 0; i < 300; i++) {
        final previous = frame;
        frame = nextSplashFrame(frame);
        expect(
          frame.colorsAreDistinct,
          isTrue,
          reason: "$appearance rotation $i matched",
        );
        expect(frame.background, previous.top);
        expect(frame.top, previous.bottom);
        expect(frame.bottom, previous.background);
      }
    }
  });
}
