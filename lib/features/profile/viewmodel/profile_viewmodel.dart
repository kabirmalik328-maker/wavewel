import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/profile/repository/profile_repository.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ProfileViewModel with ChangeNotifier {
  final ProfileRepository _repository;
  Map<String, dynamic>? _profile;
  bool _loading = false;
  bool _forceComplete = false;

  ProfileViewModel({required ProfileRepository repository})
    : _repository = repository;

  Map<String, dynamic>? get profile => _profile;
  bool get loading => _loading;
  bool get forceComplete => _forceComplete;

  String get name {
    final user = SupabaseService.currentUser;
    final authName =
        user?.userMetadata?['full_name'] ?? user?.userMetadata?['name'] ?? '';
    return (_profile?['full_name']?.toString() ?? authName);
  }

  String get email {
    final user = SupabaseService.currentUser;
    return _profile?['email']?.toString() ?? user?.email ?? '';
  }

  String get avatarUrl {
    final user = SupabaseService.currentUser;
    return _profile?['avatar_url']?.toString() ??
        user?.userMetadata?['avatar_url']?.toString() ??
        user?.userMetadata?['picture']?.toString() ??
        '';
  }

  String get afiaId => _profile?['afia_id']?.toString() ?? '';
  String? get sahhaId => _profile?['sahha_profile_id']?.toString();

  Future<void> loadProfile() async {
    _loading = true;
    notifyListeners();
    _profile = await _repository.getProfile();
    _loading = false;
    notifyListeners();
  }

  void refreshProfile() async {
    await loadProfile();
  }

  void setForceComplete(bool value) {
    _forceComplete = value;
    notifyListeners();
  }

  Map<String, double> getProgressInfo(SettingsViewModel settingsViewModel) {
    final currentName =
        (settingsViewModel.loaded &&
            settingsViewModel.userName.trim().isNotEmpty)
        ? settingsViewModel.userName
        : name;
    final currentEmail =
        (settingsViewModel.loaded &&
            settingsViewModel.userEmail.trim().isNotEmpty)
        ? settingsViewModel.userEmail
        : email;
    final providerAge = settingsViewModel.age?.trim();
    final providerWeight = settingsViewModel.weight?.trim();

    final checks = <String, bool>{
      AppStrings.name.tr(): currentName.trim().isNotEmpty,
      AppStrings.email.tr(): currentEmail.trim().isNotEmpty,
      AppStrings.avatar.tr(): avatarUrl.trim().isNotEmpty,
      AppStrings.phone.tr():
          (_profile?['phone']?.toString().trim().isNotEmpty == true),
      AppStrings.age.tr():
          (providerAge != null && providerAge.isNotEmpty) ||
          (_profile?['age']?.toString().trim().isNotEmpty == true),
      AppStrings.weight.tr():
          (providerWeight != null && providerWeight.isNotEmpty) ||
          (_profile?['weight']?.toString().trim().isNotEmpty == true),
      AppStrings.afiaId.tr(): afiaId.isNotEmpty,
    };

    final total = checks.length;
    final filled = checks.values.where((v) => v).length;
    final progress = total == 0 ? 0.0 : (filled / total);

    return {
      'progress': progress,
      'filled': filled.toDouble(),
      'total': total.toDouble(),
    };
  }

  String getSubtitle(SettingsViewModel settingsViewModel, double progress) {
    if (_forceComplete || progress >= 1.0) {
      return AppStrings.profileCompleteGreatJob.tr();
    }

    final providerAge = settingsViewModel.age?.trim();
    final providerWeight = settingsViewModel.weight?.trim();

    final checks = <String, bool>{
      AppStrings.name.tr(): name.trim().isNotEmpty,
      AppStrings.email.tr(): email.trim().isNotEmpty,
      AppStrings.avatar.tr(): avatarUrl.trim().isNotEmpty,
      AppStrings.phone.tr():
          (_profile?['phone']?.toString().trim().isNotEmpty == true),
      AppStrings.age.tr():
          (providerAge != null && providerAge.isNotEmpty) ||
          (_profile?['age']?.toString().trim().isNotEmpty == true),
      AppStrings.weight.tr():
          (providerWeight != null && providerWeight.isNotEmpty) ||
          (_profile?['weight']?.toString().trim().isNotEmpty == true),
      AppStrings.afiaId.tr(): afiaId.isNotEmpty,
    };

    final missing = checks.entries
        .where((e) => !e.value)
        .map((e) => e.key)
        .toList();
    return "${AppStrings.completeLabel.tr()}: ${missing.take(3).join(', ')}${missing.length > 3 ? '...' : ''}";
  }

  String getMemberSince(BuildContext context) {
    final created = _profile?['created_at']?.toString();
    if (created == null) return AppStrings.unknown.tr();
    try {
      final dt = DateTime.parse(created).toLocal();
      return DateFormat.yMMMd(context.locale.toString()).format(dt);
    } catch (_) {
      return AppStrings.unknown.tr();
    }
  }

  bool isProfileComplete(double progress) {
    return _forceComplete || progress >= 1.0;
  }
}
