import 'package:flutter/material.dart';

class Signupviewmodel extends ChangeNotifier {
  bool _kvkkAccepted = true;
  bool _termsAccepted = true;

  bool get kvkkAccepted => _kvkkAccepted;
  bool get termsAccepted => _termsAccepted;

  void setKvkkAccepted(bool value) {
    _kvkkAccepted = value;
    notifyListeners();
  }

  void setTermsAccepted(bool value) {
    _termsAccepted = value;
    notifyListeners();
  }
  bool _isConsentGiven = false;

  bool get isConsentGiven => _isConsentGiven;

  void toggleConsent(bool? value) {
    _isConsentGiven = value ?? false;
    notifyListeners();
  }

  void setConsent(bool value) {
    _isConsentGiven = value;
    notifyListeners();
  }

  void reset() {
    _isConsentGiven = false;
    notifyListeners();
  }
}