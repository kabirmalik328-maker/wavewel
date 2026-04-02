import 'package:flutter/material.dart';

class AuthCallbackViewModel extends ChangeNotifier {
  String _status = 'Processing authentication...';

  String get status => _status;

  void setStatus(String value) {
    _status = value;
    notifyListeners();
  }
}
