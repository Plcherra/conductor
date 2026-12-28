import "dart:math" as math;

import "package:material_ui/material_ui.dart";

import "../../../core/theme.dart";

class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _AmbientPainter(_controller.value),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ConductorColors.ivory);

    void blob(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    final wave = math.sin(t * math.pi * 2);
    blob(
      Offset(size.width * (0.18 + 0.04 * wave), size.height * 0.12),
      size.width * 0.42,
      ConductorColors.glow.withValues(alpha: 0.28),
    );
    blob(
      Offset(size.width * (0.86 - 0.03 * wave), size.height * 0.78),
      size.width * 0.38,
      ConductorColors.clay.withValues(alpha: 0.12),
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientPainter oldDelegate) =>
      oldDelegate.t != t;
}
