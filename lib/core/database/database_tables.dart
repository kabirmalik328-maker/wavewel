import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';


class DatabaseTables {
  
  static const String users = 'users';
  static const String profiles = 'profiles';
  
  
  static const String sessions = 'sessions';
  
  
  
  
  
}


class UserColumns {
  static const String id = 'id';
  static  String email = AppStrings.email.tr();
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}


class ProfileColumns {
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String username = 'username';
  static  String fullName = AppStrings.fullName.tr();
  static const String avatarUrl = 'avatar_url';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}










