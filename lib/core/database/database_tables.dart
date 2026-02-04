/// Database table names
/// Centralized table name management
class DatabaseTables {
  // User related tables
  static const String users = 'users';
  static const String profiles = 'profiles';
  
  // Auth related tables
  static const String sessions = 'sessions';
  
  // Add your custom tables here
  // Example:
  // static const String posts = 'posts';
  // static const String comments = 'comments';
}

/// Database column names for Users table
class UserColumns {
  static const String id = 'id';
  static const String email = 'email';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

/// Database column names for Profiles table
class ProfileColumns {
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String username = 'username';
  static const String fullName = 'full_name';
  static const String avatarUrl = 'avatar_url';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Add more column classes for your custom tables
// Example:
// class PostColumns {
//   static const String id = 'id';
//   static const String title = 'title';
//   static const String content = 'content';
//   static const String authorId = 'author_id';
//   static const String createdAt = 'created_at';
// }
