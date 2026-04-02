import 'dart:async';

import 'package:flutter/material.dart';

class LoadingScreenProvider extends ChangeNotifier {
  bool _started = false;
  bool _shouldNavigate = false;
  Timer? _timer;

  bool get shouldNavigate => _shouldNavigate;

  void start() {
    if (_started) {
      return;
    }
    _started = true;
    _timer = Timer(const Duration(seconds: 3), () {
      _shouldNavigate = true;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class DotLoaderProvider extends ChangeNotifier {
  int _activeIndex = 0;
  Timer? _timer;

  int get activeIndex => _activeIndex;

  void start() {
    _timer ??= Timer.periodic(const Duration(milliseconds: 400), (_) {
      _activeIndex = (_activeIndex + 1) % 3;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
