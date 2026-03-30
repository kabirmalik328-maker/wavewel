import 'package:flutter/foundation.dart';
import '../repository/menu_repository.dart';

class MenuViewModel extends ChangeNotifier {
  final MenuRepository repository;

  MenuViewModel({required this.repository});

  Map<String, dynamic>? _profileData;
  bool _isLoading = false;

  Map<String, dynamic>? get profileData => _profileData;
  bool get isLoading => _isLoading;

  String? get afiaId =>
      _profileData?['afia_id']?.toString() ??
      _profileData?['local_afia_id']?.toString();
  String? get sahhaId => _profileData?['sahha_profile_id']?.toString();

  Future<void> loadProfile(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _profileData = await repository.getCompleteProfile(userId);
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading menu profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
