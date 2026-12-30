import "dart:math";

import "package:elpis/core/splash_colors.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("together mode keeps all three parts distinct while rotating", () {
    var frame = SplashFrame.initial;
    expect(frame.colorsAreDistinct, isTrue);
    expect(
      {frame.background, frame.top, frame.bottom},
      SplashPalette.togetherColors.toSet(),
    );

    for (var i = 0; i < 300; i++) {
      final previous = frame;
      frame = nextSplashFrame(
        frame: frame,
        mode: SplashAnimationMode.together,
        part: SplashPart.bottom,
        random: Random(1),
      );
      expect(frame.colorsAreDistinct, isTrue, reason: "rotation $i matched");
      expect(frame.background, isNot(previous.background));
      expect(frame.top, isNot(previous.top));
      expect(frame.bottom, isNot(previous.bottom));
      expect(frame.background, previous.top);
      expect(frame.top, previous.bottom);
      expect(frame.bottom, previous.background);
    }
  });

  test("stepwise mode never lets two parts share a color", () {
    final random = Random(7);
    var frame = SplashFrame.initial;
    var part = SplashPart.bottom;
    expect(frame.colorsAreDistinct, isTrue);

    for (var i = 0; i < 4000; i++) {
      frame = nextSplashFrame(
        frame: frame,
        mode: SplashAnimationMode.stepwise,
        part: part,
        random: random,
      );
      expect(
        frame.colorsAreDistinct,
        isTrue,
        reason: "step $i left matching colors",
      );
      expect(SplashPalette.stepwiseColors, contains(frame.colorOf(part)));
      part = nextSplashPart(part);
    }
  });

  test("cycle order is bottom, then top, then background", () {
    expect(nextSplashPart(SplashPart.bottom), SplashPart.top);
    expect(nextSplashPart(SplashPart.top), SplashPart.background);
    expect(nextSplashPart(SplashPart.background), SplashPart.bottom);
  });

  test("default splash mode is together", () {
    expect(splashAnimationMode, SplashAnimationMode.together);
  });
}
