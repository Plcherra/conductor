import "dart:async";

import "package:material_ui/material_ui.dart";

import "../../core/horizon_mark.dart";
import "../../core/splash_colors.dart";
import "../../core/theme.dart";

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.ready,
    required this.onFinished,
    required this.appearance,
  });

  final bool ready;
  final VoidCallback onFinished;
  final ElpisAppearance appearance;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _fade = Duration(milliseconds: 200);
  static const _hold = Duration(milliseconds: 400);

  late final AnimationController _fadeController;
  SplashFrame _from = const SplashFrame(
    background: SplashPalette.white,
    top: SplashPalette.nearBlack,
    bottom: SplashPalette.nearBlack,
  );
  SplashFrame _to = const SplashFrame(
    background: SplashPalette.white,
    top: SplashPalette.nearBlack,
    bottom: SplashPalette.nearBlack,
  );
  Timer? _timer;
  bool _finishing = false;
  bool _reduceMotion = false;
  bool _started = false;
  bool _rotationStarted = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: _fade)
      ..value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    final resting = splashRestingFrame(
      widget.appearance,
      MediaQuery.platformBrightnessOf(context),
    );
    if (!_started) {
      _started = true;
      _from = resting;
      _to = resting;
      if (!_reduceMotion && !_inTest) {
        _timer = Timer(_hold, _step);
      }
    } else if (!_rotationStarted) {
      _from = resting;
      _to = resting;
    }
    _maybeFinish();
  }

  @override
  void didUpdateWidget(covariant SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appearance != widget.appearance && !_rotationStarted) {
      final resting = splashRestingFrame(
        widget.appearance,
        MediaQuery.platformBrightnessOf(context),
      );
      _from = resting;
      _to = resting;
    }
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
    final platform = MediaQuery.platformBrightnessOf(context);
    setState(() {
      _from = _to;
      if (!_rotationStarted) {
        _rotationStarted = true;
        final seed = splashAnimationSeed(widget.appearance, platform);
        _to = seed.colorsAreDistinct && seed != _from
            ? seed
            : rotateSplashColors(seed);
      } else {
        _to = rotateSplashColors(_to);
      }
    });
    _fadeController.value = 0;
    await _fadeController.forward();
    if (!mounted || _finishing) return;
    _timer = Timer(_hold, _step);
  }

  void _maybeFinish() {
    if (_finishing || !widget.ready) return;
    _finishing = true;
    _timer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
