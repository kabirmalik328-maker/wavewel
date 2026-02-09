import 'dart:async';

import 'package:flutter/material.dart';

class FadeSlideProvider extends ChangeNotifier {
  FadeSlideProvider({required Duration delay}) : _delay = delay;

  final Duration _delay;
  bool _shown = false;
  Timer? _timer;

  bool get shown => _shown;

  void start() {
    if (_shown) {
      return;
    }
    if (_delay == Duration.zero) {
      _shown = true;
      notifyListeners();
      return;
    }
    _timer = Timer(_delay, () {
      _shown = true;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
