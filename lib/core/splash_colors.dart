import "dart:ui";

import "theme.dart";

class SplashPalette {
  const SplashPalette._();

  static const white = Color(0xFFFFFFFF);
  static const nearBlack = Color(0xFF111111);
  static const deepGreen = Color(0xFF125E50);

  static const colors = <Color>[white, nearBlack, deepGreen];
}

class SplashFrame {
  const SplashFrame({
    required this.bottom,
    required this.top,
    required this.background,
  });

  final Color bottom;
  final Color top;
  final Color background;

  bool get colorsAreDistinct =>
      bottom != top && bottom != background && top != background;

  @override
  bool operator ==(Object other) {
    return other is SplashFrame &&
        other.bottom == bottom &&
        other.top == top &&
        other.background == background;
  }

  @override
  int get hashCode => Object.hash(bottom, top, background);
}

/// Theme resting mark shown at the start of the splash, and whenever motion
/// is reduced.
SplashFrame splashRestingFrame(ElpisAppearance appearance, Brightness platform) {
  final palette = ElpisTheme.resolve(appearance, platform);
  switch (palette.logoStyle) {
    case ElpisLogoStyle.black:
      return const SplashFrame(
        background: SplashPalette.white,
        top: SplashPalette.nearBlack,
        bottom: SplashPalette.nearBlack,
      );
    case ElpisLogoStyle.white:
      return const SplashFrame(
        background: SplashPalette.nearBlack,
        top: SplashPalette.white,
        bottom: SplashPalette.white,
      );
    case ElpisLogoStyle.twoTone:
      return const SplashFrame(
        background: SplashPalette.white,
        top: SplashPalette.deepGreen,
        bottom: SplashPalette.nearBlack,
      );
  }
}

/// Distinct 3-color seed used once the rotation starts. Light and dark resting
/// marks use one ink color, so the unused brand color is introduced on the
/// first animated step.
SplashFrame splashAnimationSeed(
  ElpisAppearance appearance,
  Brightness platform,
) {
  final resting = splashRestingFrame(appearance, platform);
  if (resting.colorsAreDistinct) return resting;
  final palette = ElpisTheme.resolve(appearance, platform);
  if (palette.logoStyle == ElpisLogoStyle.white) {
    return const SplashFrame(
      background: SplashPalette.nearBlack,
      top: SplashPalette.white,
      bottom: SplashPalette.deepGreen,
    );
  }
  return const SplashFrame(
    background: SplashPalette.white,
    top: SplashPalette.nearBlack,
    bottom: SplashPalette.deepGreen,
  );
}

/// Rotate (background, top, bottom) so top's color moves to the background,
/// bottom's color moves to the top, and the background color moves to the
/// bottom. Distinct inputs stay distinct.
SplashFrame rotateSplashColors(SplashFrame frame) {
  return SplashFrame(
    background: frame.top,
    top: frame.bottom,
    bottom: frame.background,
  );
}

SplashFrame nextSplashFrame(SplashFrame frame) => rotateSplashColors(frame);
