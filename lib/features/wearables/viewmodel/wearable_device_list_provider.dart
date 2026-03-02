import 'package:flutter/material.dart';

/// Provider for Wearable Device List animations
class WearableDeviceListProvider with ChangeNotifier {
  final Map<int, AnimationController> _controllers = {};
  final Map<int, Animation<Offset>> _slideAnimations = {};
  final Map<int, Animation<double>> _fadeAnimations = {};

  void registerController(int index, AnimationController controller, TickerProvider vsync) {
    _controllers[index] = controller;
    
    _slideAnimations[index] = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimations[index] = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    ));

    controller.forward();
  }

  void disposeController(int index) {
    _controllers[index]?.dispose();
    _controllers.remove(index);
    _slideAnimations.remove(index);
    _fadeAnimations.remove(index);
  }

  Animation<Offset>? getSlideAnimation(int index) => _slideAnimations[index];
  Animation<double>? getFadeAnimation(int index) => _fadeAnimations[index];

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    _slideAnimations.clear();
    _fadeAnimations.clear();
    super.dispose();
  }
}
