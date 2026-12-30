import "dart:math" as math;

import "package:material_ui/material_ui.dart";

import "theme.dart";

/// Horizon mark: a circle split by a horizontal cut slightly below center.
/// Geometry matches the brand kit: cut center 3/32 of the diameter below the
/// circle center, gap 1/16 of the diameter.
class HorizonMark extends StatelessWidget {
  const HorizonMark({
    super.key,
    this.size = 36,
    this.top,
    this.bottom,
    this.style,
  });

  final double size;
  final Color? top;
  final Color? bottom;
  final ElpisLogoStyle? style;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final resolved = style ?? ElpisColors.logoStyle;
    final colors = _colorsFor(resolved);
    return Semantics(
      label: "Elpis",
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: HorizonMarkPainter(
          top: top ?? colors.$1,
          bottom: bottom ?? colors.$2,
        ),
      ),
    );
  }

  (Color, Color) _colorsFor(ElpisLogoStyle style) {
    switch (style) {
      case ElpisLogoStyle.black:
        return (ElpisColors.ink, ElpisColors.ink);
      case ElpisLogoStyle.white:
        return (const Color(0xFFFFFFFF), const Color(0xFFFFFFFF));
      case ElpisLogoStyle.twoTone:
        return (ElpisColors.sage, ElpisColors.ink);
    }
  }
}

class HorizonMarkPainter extends CustomPainter {
  const HorizonMarkPainter({required this.top, required this.bottom});

  final Color top;
  final Color bottom;

  static const offset = 3 / 32;
  static const gap = 1 / 16;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = d / 2;
    final a = cy + (offset - gap / 2) * d;
    final b = cy + (offset + gap / 2) * d;

    canvas.drawPath(_upper(cx, cy, r, a), Paint()..color = top);
    canvas.drawPath(_lower(cx, cy, r, b), Paint()..color = bottom);
  }

  Path _upper(double cx, double cy, double r, double y) {
    final half = _halfChord(cy, r, y);
    return Path()
      ..moveTo(cx - half, y)
      ..arcToPoint(
        Offset(cx + half, y),
        radius: Radius.circular(r),
        largeArc: true,
        clockwise: true,
      )
      ..close();
  }

  Path _lower(double cx, double cy, double r, double y) {
    final half = _halfChord(cy, r, y);
    return Path()
      ..moveTo(cx - half, y)
      ..lineTo(cx + half, y)
      ..arcToPoint(
        Offset(cx - half, y),
        radius: Radius.circular(r),
        largeArc: false,
        clockwise: true,
      )
      ..close();
  }

  double _halfChord(double cy, double r, double y) {
    final dy = y - cy;
    final squared = r * r - dy * dy;
    if (squared <= 0) return 0;
    return math.sqrt(squared);
  }

  @override
  bool shouldRepaint(covariant HorizonMarkPainter oldDelegate) =>
      oldDelegate.top != top || oldDelegate.bottom != bottom;
}
