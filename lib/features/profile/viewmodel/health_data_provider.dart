import 'package:flutter/material.dart';

class HealthDataProvider extends ChangeNotifier {
  bool _isLoading = false;
  double _progress = 0.0;
  String? _ageError;
  String? _weightError;
  bool _saved = false;
  bool _ageFocused = false;
  bool _weightFocused = false;

  bool get isLoading => _isLoading;
  double get progress => _progress;
  String? get ageError => _ageError;
  String? get weightError => _weightError;
  bool get saved => _saved;
  bool get ageFocused => _ageFocused;
  bool get weightFocused => _weightFocused;

  void setAgeFocus(bool value) {
    _ageFocused = value;
    notifyListeners();
  }

  void setWeightFocus(bool value) {
    _weightFocused = value;
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setProgress(double value) {
    _progress = value;
    notifyListeners();
  }

  void setAgeError(String? value) {
    _ageError = value;
    notifyListeners();
  }

  void setWeightError(String? value) {
    _weightError = value;
    notifyListeners();
  }

  void setSaved(bool value) {
    _saved = value;
    notifyListeners();
  }

  void clearErrors() {
    _ageError = null;
    _weightError = null;
    notifyListeners();
  }

  void reset() {
    _isLoading = false;
    _progress = 0.0;
    _ageError = null;
    _weightError = null;
    _saved = false;
    notifyListeners();
  }
}
