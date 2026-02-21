import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

class LogoGlowProvider extends ChangeNotifier {
  final TickerProvider _tickerProvider = _LogoGlowTickerProvider();
  late final AnimationController controller;
  late final Animation<double> rotation;
  late final Animation<double> translation;

  LogoGlowProvider() {
    controller = AnimationController(
      vsync: _tickerProvider,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    rotation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.15), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.15, end: 0.15), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.15, end: -0.08), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.08, end: 0.0), weight: 30),
    ]).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));

    translation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -2.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -2.0, end: 2.0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 2.0, end: -1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -1.0, end: 0.0), weight: 30),
    ]).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class _LogoGlowTickerProvider implements TickerProvider {
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}
