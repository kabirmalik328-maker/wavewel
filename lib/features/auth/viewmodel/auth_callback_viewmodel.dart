import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class AuthCallbackViewModel extends ChangeNotifier {
  String _status = AppStrings.processingAuthentication.tr();

  String get status => _status;

  void setStatus(String value) {
    _status = value;
    notifyListeners();
  }
}
