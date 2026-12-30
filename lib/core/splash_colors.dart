import "dart:math";
import "dart:ui";

/// Owner-facing switch. `together` is the default 3-color rotation.
/// Change to [SplashAnimationMode.stepwise] to preview the 4-color version.
const splashAnimationMode = SplashAnimationMode.together;

enum SplashAnimationMode { together, stepwise }

class SplashPalette {
  const SplashPalette._();

  static const white = Color(0xFFFFFFFF);
  static const nearBlack = Color(0xFF111111);
  static const deepGreen = Color(0xFF125E50);
  static const sage = Color(0xFFCFE0DA);

  /// Mode A uses only these three colors.
  static const togetherColors = <Color>[white, nearBlack, deepGreen];

  /// Mode B adds sage so one element can change without matching another.
  static const stepwiseColors = <Color>[white, nearBlack, deepGreen, sage];

  static List<Color> colorsFor(SplashAnimationMode mode) {
    switch (mode) {
      case SplashAnimationMode.together:
        return togetherColors;
      case SplashAnimationMode.stepwise:
        return stepwiseColors;
    }
  }
}

enum SplashPart { bottom, top, background }

class SplashFrame {
  const SplashFrame({
    required this.bottom,
    required this.top,
    required this.background,
  });

  /// Resting Elpis mark: green top, black bottom, white field.
  static const initial = SplashFrame(
    bottom: SplashPalette.nearBlack,
    top: SplashPalette.deepGreen,
    background: SplashPalette.white,
  );

  final Color bottom;
  final Color top;
  final Color background;

  bool get colorsAreDistinct =>
      bottom != top && bottom != background && top != background;

  Color colorOf(SplashPart part) {
    switch (part) {
      case SplashPart.bottom:
        return bottom;
      case SplashPart.top:
        return top;
      case SplashPart.background:
        return background;
    }
  }

  SplashFrame withPart(SplashPart part, Color color) {
    switch (part) {
      case SplashPart.bottom:
        return SplashFrame(bottom: color, top: top, background: background);
      case SplashPart.top:
        return SplashFrame(bottom: bottom, top: color, background: background);
      case SplashPart.background:
        return SplashFrame(bottom: bottom, top: top, background: color);
    }
  }
}

/// Mode A: rotate (background, top, bottom) so top's color moves to the
/// background, bottom's color moves to the top, and the background color
/// moves to the bottom. The three stay distinct.
SplashFrame rotateSplashColors(SplashFrame frame) {
  return SplashFrame(
    background: frame.top,
    top: frame.bottom,
    bottom: frame.background,
  );
}

/// Mode B: pick the next color for [part]. The result never matches the other
/// two parts. When another legal color exists, the changing part also leaves
/// its current color.
Color pickNextSplashColor({
  required SplashFrame frame,
  required SplashPart part,
  required Random random,
}) {
  final current = frame.colorOf(part);
  final others = SplashPart.values
      .where((item) => item != part)
      .map(frame.colorOf)
      .toSet();
  final allowed = SplashPalette.stepwiseColors
      .where((color) => !others.contains(color))
      .toList();
  final changing = allowed.where((color) => color != current).toList();
  final pool = changing.isNotEmpty ? changing : allowed;
  if (pool.isEmpty) return current;
  return pool[random.nextInt(pool.length)];
}

SplashPart nextSplashPart(SplashPart part) {
  switch (part) {
    case SplashPart.bottom:
      return SplashPart.top;
    case SplashPart.top:
      return SplashPart.background;
    case SplashPart.background:
      return SplashPart.bottom;
  }
}

SplashFrame nextSplashFrame({
  required SplashFrame frame,
  required SplashAnimationMode mode,
  required SplashPart part,
  required Random random,
}) {
  switch (mode) {
    case SplashAnimationMode.together:
      return rotateSplashColors(frame);
    case SplashAnimationMode.stepwise:
      return frame.withPart(
        part,
        pickNextSplashColor(frame: frame, part: part, random: random),
      );
  }
}
