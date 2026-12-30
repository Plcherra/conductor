import "dart:async";
import "dart:math";

import "package:material_ui/material_ui.dart";

import "../../core/horizon_mark.dart";
import "../../core/splash_colors.dart";

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.ready,
    required this.onFinished,
    this.random,
  });

  final bool ready;
  final VoidCallback onFinished;
  final Random? random;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _minVisible = Duration(milliseconds: 720);

  Duration get _fade => splashAnimationMode == SplashAnimationMode.together
      ? const Duration(milliseconds: 300)
      : const Duration(milliseconds: 400);

  Duration get _hold => splashAnimationMode == SplashAnimationMode.together
      ? const Duration(milliseconds: 700)
      : const Duration(milliseconds: 160);

  late final Random _random;
  late final AnimationController _fadeController;
  SplashFrame _from = SplashFrame.initial;
  SplashFrame _to = SplashFrame.initial;
  SplashPart _part = SplashPart.bottom;
  Timer? _timer;
  DateTime? _shownAt;
  bool _finishing = false;
  bool _reduceMotion = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _random = widget.random ?? Random();
    _shownAt = DateTime.now();
    _fadeController = AnimationController(vsync: this, duration: _fade)
      ..value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_started) {
      _started = true;
      if (!_reduceMotion && !_inTest) {
        _timer = Timer(_hold, _step);
      }
    }
    _maybeFinish();
  }

  @override
  void didUpdateWidget(covariant SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeFinish();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _step() async {
    if (!mounted || _reduceMotion || _finishing) return;
    setState(() {
      _from = _to;
      _to = nextSplashFrame(
        frame: _to,
        mode: splashAnimationMode,
        part: _part,
        random: _random,
      );
      if (splashAnimationMode == SplashAnimationMode.stepwise) {
        _part = nextSplashPart(_part);
      }
    });
    _fadeController.value = 0;
    await _fadeController.forward();
    if (!mounted || _finishing) return;
    _timer = Timer(_hold, _step);
  }

  void _maybeFinish() {
    if (_finishing || !widget.ready) return;
    final elapsed = DateTime.now().difference(_shownAt ?? DateTime.now());
    final wait = _inTest || _reduceMotion
        ? Duration.zero
        : (_minVisible - elapsed).isNegative
        ? Duration.zero
        : _minVisible - elapsed;
    _finishing = true;
    _timer?.cancel();
    Future<void>.delayed(wait, () {
      if (mounted) widget.onFinished();
    });
  }

  bool get _inTest {
    return WidgetsBinding.instance.runtimeType.toString().contains(
      "TestWidgetsFlutterBinding",
    );
  }

  @override
  Widget build(BuildContext context) {
    final markSize =
        MediaQuery.sizeOf(context).shortestSide < 380 ? 88.0 : 112.0;
    return AnimatedBuilder(
      animation: _fadeController,
      builder: (context, _) {
        final t = _reduceMotion ? 1.0 : _fadeController.value;
        final background =
            Color.lerp(_from.background, _to.background, t) ?? _to.background;
        final top = Color.lerp(_from.top, _to.top, t) ?? _to.top;
        final bottom = Color.lerp(_from.bottom, _to.bottom, t) ?? _to.bottom;
        return ColoredBox(
          color: background,
          child: Center(
            child: CustomPaint(
              size: Size.square(markSize),
              painter: HorizonMarkPainter(top: top, bottom: bottom),
            ),
          ),
        );
      },
    );
  }
}
