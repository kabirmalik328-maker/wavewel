import 'package:flutter/material.dart';

class PasswordVisibilityProvider extends ChangeNotifier {
  bool _obscure = true;

  bool get obscure => _obscure;

  void toggle() {
    _obscure = !_obscure;
    notifyListeners();
  }
}
