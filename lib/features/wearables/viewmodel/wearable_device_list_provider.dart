import 'package:flutter/material.dart';

class WearableDeviceListProvider with ChangeNotifier {
  final Map<int, AnimationController> _controllers = {};
  final Map<int, Animation<Offset>> _slideAnimations = {};
  final Map<int, Animation<double>> _fadeAnimations = {};

  final List<Map<String, dynamic>> _devices = [
    {
      'deviceName': 'Apple Watch Series 8',
      'deviceType': 'Series 8',
      'connected': true,
      'battery': 85,
      'lastSync': '2 mins ago',
    },
    {
      'deviceName': 'iPhone 14 Pro',
      'deviceType': 'iPhone 14 Pro',
      'connected': true,
      'battery': 92,
      'lastSync': '5 mins ago',
    },
  ];

  List<Map<String, dynamic>> get devices => List.unmodifiable(_devices);

  void removeDeviceAt(int index) {
    if (index < 0 || index >= _devices.length) return;
    _devices.removeAt(index);
    notifyListeners();
  }

  void registerController(
    int index,
    AnimationController controller,
    TickerProvider vsync,
  ) {
    _controllers[index] = controller;

    _slideAnimations[index] = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic));

    _fadeAnimations[index] = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeIn));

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
