import 'package:supabase_flutter/supabase_flutter.dart';
import 'database_tables.dart';



abstract class DatabaseQueries {
  final SupabaseClient client;

  DatabaseQueries(this.client);

  
  PostgrestFilterBuilder<PostgrestList> select({
    required String table,
    String columns = '*',
  }) {
    return client.from(table).select(columns);
  }

  
  PostgrestTransformBuilder<PostgrestList> insert({
    required String table,
    required Map<String, dynamic> data,
  }) {
    return client.from(table).insert(data).select();
  }

  
  PostgrestTransformBuilder<PostgrestList> update({
    required String table,
    required Map<String, dynamic> data,
    required String column,
    required dynamic value,
  }) {
    return client.from(table).update(data).eq(column, value).select();
  }

  
  PostgrestTransformBuilder<PostgrestList> delete({
    required String table,
    required String column,
    required dynamic value,
  }) {
    return client.from(table).delete().eq(column, value).select();
  }

  
  PostgrestTransformBuilder<PostgrestList> upsert({
    required String table,
    required List<Map<String, dynamic>> data,
    String? onConflict,
  }) {
    return client.from(table).upsert(data, onConflict: onConflict).select();
  }
}


class ProfileQueries extends DatabaseQueries {
  ProfileQueries(super.client);

  
  Future<Map<String, dynamic>?> getProfileByUserId(String userId) async {
    final response = await select(
      table: DatabaseTables.profiles,
    ).eq(ProfileColumns.userId, userId).maybeSingle();

    return response;
  }

  
  Future<Map<String, dynamic>> upsertProfile({
    required String userId,
    String? username,
    String? fullName,
    String? avatarUrl,
  }) async {
    final data = {
      ProfileColumns.userId: userId,
      if (username != null) ProfileColumns.username: username,
      if (fullName != null) ProfileColumns.fullName: fullName,
      if (avatarUrl != null) ProfileColumns.avatarUrl: avatarUrl,
      ProfileColumns.updatedAt: DateTime.now().toIso8601String(),
    };

    final response = await upsert(
      table: DatabaseTables.profiles,
      data: [data],
      onConflict: ProfileColumns.userId,
    ).single();

    return response;
  }

  
  Future<Map<String, dynamic>> updateProfile({
    required String userId,
    String? username,
    String? fullName,
    String? avatarUrl,
  }) async {
    final data = {
      if (username != null) ProfileColumns.username: username,
      if (fullName != null) ProfileColumns.fullName: fullName,
      if (avatarUrl != null) ProfileColumns.avatarUrl: avatarUrl,
      ProfileColumns.updatedAt: DateTime.now().toIso8601String(),
    };

    final response = await update(
      table: DatabaseTables.profiles,
      data: data,
      column: ProfileColumns.userId,
      value: userId,
    ).single();

    return response;
  }
}













