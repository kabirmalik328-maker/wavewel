import 'package:flutter/material.dart';

class LoadingProvider extends ChangeNotifier {
  bool _isNavigating = false;
  bool get isNavigating => _isNavigating;

  void startNavigation() {
    _isNavigating = true;
    notifyListeners();
  }

  void resetNavigation() {
    _isNavigating = false;
    notifyListeners();
  }
}
