import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/fade_slide_provider.dart';

/// Lightweight entry animation with optional delay.
class AppFadeSlide extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final Offset offset;
  final Curve curve;

  const AppFadeSlide({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 420),
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.08),
    this.curve = Curves.easeOutCubic,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FadeSlideProvider(delay: delay)..start(),
      child: Consumer<FadeSlideProvider>(
        builder: (context, provider, childWidget) {
          return AnimatedOpacity(
            opacity: provider.shown ? 1.0 : 0.0,
            duration: duration,
            curve: curve,
            child: AnimatedSlide(
              offset: provider.shown ? Offset.zero : offset,
              duration: duration,
              curve: curve,
              child: childWidget,
            ),
          );
        },
        child: child,
      ),
    );
  }
}

