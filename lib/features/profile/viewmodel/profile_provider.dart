import 'package:afiawellness/core/models/device_item.dart';
import 'package:flutter/material.dart';

class ProfileProvider with ChangeNotifier {
  final String _userName = 'Mohammad';
  final String _userEmail = 'mohammad@example.com';
  final String _afiaId = '8829-102';
  List<DeviceItem> _devices = [];

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get afiaId => _afiaId;
  List<DeviceItem> get devices => _devices;

  ProfileProvider() {
    _loadUserData();
  }

  void _loadUserData() {
    // In a real app, this would fetch from backend/auth service
    _devices = [
      DeviceItem(
        id: '1',
        name: 'Apple Watch S8',
        description: '• Connected 1:20 ago',
        isConnected: true,
        lastSyncTime: '1:20 ago',
      ),
    ];
    notifyListeners();
  }

  void signOut(BuildContext context) {
    // Clear user session, tokens, etc.
    _devices = [];
    notifyListeners();
    // If you use any auth service, log out there as well
  }
}
