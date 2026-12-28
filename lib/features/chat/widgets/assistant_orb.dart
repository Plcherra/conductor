import "dart:math" as math;

import "package:material_ui/material_ui.dart";

import "../../../core/theme.dart";

class AssistantOrb extends StatefulWidget {
  const AssistantOrb({super.key, this.size = 88, this.thinking = false});

  final double size;
  final bool thinking;

  @override
  State<AssistantOrb> createState() => _AssistantOrbState();
}

class _AssistantOrbState extends State<AssistantOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.thinking ? 1400 : 2800),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant AssistantOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.thinking != widget.thinking) {
      _controller.duration = Duration(
        milliseconds: widget.thinking ? 1400 : 2800,
      );
    }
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
      builder: (context, _) {
        final pulse = 0.94 + (_controller.value * 0.08);
        final glow = 10 + (_controller.value * (widget.thinking ? 16 : 8));
        return Transform.scale(
          scale: pulse,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [
                  Color(0xFF8FCBBA),
                  ConductorColors.sage,
                  ConductorColors.deep,
                ],
                stops: [0.1, 0.55, 1],
              ),
              boxShadow: [
                BoxShadow(
                  color: ConductorColors.sage.withValues(alpha: 0.35),
                  blurRadius: glow,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: CustomPaint(painter: _OrbRingsPainter(_controller.value)),
          ),
        );
      },
    );
  }
}

class _OrbRingsPainter extends CustomPainter {
  _OrbRingsPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.28);
    canvas.drawCircle(
      center,
      size.width * (0.28 + 0.04 * math.sin(t * math.pi)),
      paint,
    );
    canvas.drawCircle(center, size.width * 0.18, paint);
  }

  @override
  bool shouldRepaint(covariant _OrbRingsPainter oldDelegate) =>
      oldDelegate.t != t;
}
