import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SahhaAuthenticationTestViewModel extends ChangeNotifier {
  String appId = '';
  String appSecret = '';
  String externalId = '';

  void updateAppId(String value) {
    appId = value;
    notifyListeners();
  }

  void updateAppSecret(String value) {
    appSecret = value;
    notifyListeners();
  }

  void updateExternalId(String value) {
    externalId = value;
    notifyListeners();
  }

  Future<void> loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    appId = prefs.getString('appId') ?? '';
    appSecret = prefs.getString('appSecret') ?? '';
    externalId = prefs.getString('externalId') ?? '';
    notifyListeners();
  }

  Future<void> savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('appId', appId);
    await prefs.setString('appSecret', appSecret);
    await prefs.setString('externalId', externalId);
  }
}
