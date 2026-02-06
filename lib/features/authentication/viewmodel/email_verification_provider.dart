import 'package:flutter/foundation.dart';

class EmailVerificationProvider extends ChangeNotifier {
  bool _isResending = false;

  bool get isResending => _isResending;

  void setResending(bool value) {
    _isResending = value;
    notifyListeners();
  }
}
