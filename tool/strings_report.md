# Extracted strings report
Generated: 2026-02-22 00:24:04.369166

## supabase_url
**Text:** SUPABASE_URL
**Occurrences:**
- lib/app/config/app_config.dart (line 8): `'SUPABASE_URL',`

## supabase_anon_key
**Text:** SUPABASE_ANON_KEY
**Occurrences:**
- lib/app/config/app_config.dart (line 13): `'SUPABASE_ANON_KEY',`

## warning_supabase_credentials_not_configu
**Text:** âš ï¸ Warning: Supabase credentials not configured
**Occurrences:**
- lib/app/config/app_config.dart (line 25): `print('âš ï¸ Warning: Supabase credentials not configured');`

## please_set_supabase_url_and_supabase_ano
**Text:** Please set SUPABASE_URL and SUPABASE_ANON_KEY
**Occurrences:**
- lib/app/config/app_config.dart (line 26): `print('Please set SUPABASE_URL and SUPABASE_ANON_KEY');`

## supabase_configuration_is_missing
**Text:** Supabase configuration is missing
**Occurrences:**
- lib/app/config/app_config.dart (line 28): `throw Exception('Supabase configuration is missing');`

## dart_async
**Text:** dart:async
**Occurrences:**
- lib/app/routes/app_router.dart (line 1): `import 'dart:async';`
- lib/shared/services/sahha_service.dart (line 1): `import 'dart:async';`
- lib/shared/services/session_refresh_service.dart (line 1): `import 'dart:async';`
- lib/shared/components/fade_slide_provider.dart (line 1): `import 'dart:async';`
- lib/features/auth/view/check_your_email_screen.dart (line 1): `import 'dart:async';`
- lib/features/auth/view/email_verification_screen.dart (line 1): `import 'dart:async';`
- lib/features/auth/viewmodel/loading_screen_providers.dart (line 1): `import 'dart:async';`
- lib/features/dashboard/viewmodel/home_provider.dart (line 1): `import 'dart:async';`
- lib/features/notifications/viewmodel/notification_provider.dart (line 8): `import 'dart:async';`

## redirect_path_currentpath_auth_isauthent
**Text:** redirect -> path=$currentPath auth=$isAuthenticated user=${user?.email}
**Occurrences:**
- lib/app/routes/app_router.dart (line 199): `'redirect -> path=$currentPath auth=$isAuthenticated user=${user?.email}',`

## users
**Text:** users
**Occurrences:**
- lib/shared/services/database_tables.dart (line 6): `static const String users = 'users';`

## profiles
**Text:** profiles
**Occurrences:**
- lib/shared/services/database_tables.dart (line 7): `static const String profiles = 'profiles';`
- lib/shared/services/supabase_service.dart (line 77): `.from('profiles')`
- lib/shared/services/supabase_service.dart (line 155): `await client.from('profiles').upsert(row, onConflict: 'id');`
- lib/shared/services/supabase_service.dart (line 202): `.from('profiles')`
- lib/shared/services/supabase_service.dart (line 209): `await client.from('profiles').update({AppStrings.afiaId.tr(): candidate}).eq('id', u.id);`
- lib/features/auth/viewmodel/auth_provider.dart (line 363): `await SupabaseService.client.from('profiles').upsert(`
- lib/features/auth/viewmodel/auth_provider.dart (line 380): `.from('profiles')`
- lib/features/auth/viewmodel/auth_provider.dart (line 398): `.from('profiles')`
- lib/features/auth/viewmodel/auth_provider.dart (line 405): `.from('profiles')`
- lib/features/auth/viewmodel/auth_provider.dart (line 435): `await SupabaseService.client.from('profiles').upsert(`
- lib/features/dashboard/view/relatives_screen.dart (line 861): `.from('profiles')`
- lib/features/notifications/viewmodel/notification_provider.dart (line 204): `.from('profiles')`

## sessions
**Text:** sessions
**Occurrences:**
- lib/shared/services/database_tables.dart (line 10): `static const String sessions = 'sessions';`

## created_at
**Text:** created_at
**Occurrences:**
- lib/shared/services/database_tables.dart (line 22): `static const String createdAt = 'created_at';`
- lib/shared/services/database_tables.dart (line 33): `static const String createdAt = 'created_at';`
- lib/features/dashboard/view/relatives_screen.dart (line 91): `.order('created_at', ascending: false);`
- lib/features/dashboard/view/relatives_screen.dart (line 438): `final lastActive = (member['updated_at'] ?? member['created_at'])`
- lib/features/dashboard/view/relatives_screen.dart (line 847): `'created_at': DateTime.now()`
- lib/features/dashboard/viewmodel/home_provider.dart (line 163): `.order('created_at', ascending: false);`
- lib/features/profile/view/profile_screen.dart (line 157): `final created = profile?['created_at']?.toString();`

## updated_at
**Text:** updated_at
**Occurrences:**
- lib/shared/services/database_tables.dart (line 23): `static const String updatedAt = 'updated_at';`
- lib/shared/services/database_tables.dart (line 34): `static const String updatedAt = 'updated_at';`
- lib/features/auth/viewmodel/auth_provider.dart (line 371): `'updated_at': DateTime.now().toIso8601String(),`
- lib/features/auth/viewmodel/auth_provider.dart (line 440): `'updated_at': DateTime.now().toIso8601String(),`
- lib/features/dashboard/model/family_member.dart (line 110): `(json['updated_at'] ?? json['last_active'] ?? json['lastActive'])?.toString();`
- lib/features/dashboard/view/relatives_screen.dart (line 438): `final lastActive = (member['updated_at'] ?? member['created_at'])`
- lib/features/dashboard/view/relatives_screen.dart (line 849): `'updated_at': DateTime.now()`

## user_id
**Text:** user_id
**Occurrences:**
- lib/shared/services/database_tables.dart (line 29): `static const String userId = 'user_id';`
- lib/shared/services/sahha_service.dart (line 83): `'user_id': userId,`
- lib/shared/services/sahha_service.dart (line 263): `'user_id': userId,`
- lib/shared/services/sahha_service.dart (line 299): `'user_id': userId,`
- lib/shared/services/sahha_service.dart (line 338): `'user_id': userId,`
- lib/shared/services/sahha_service.dart (line 372): `'user_id': userId,`
- lib/shared/services/sahha_service.dart (line 390): `'user_id': userId,`
- lib/shared/services/sahha_service.dart (line 405): `'user_id': userId,`
- lib/shared/services/sahha_service.dart (line 459): `final res = await SupabaseService.client.from(t).select().eq('user_id', userId);`
- lib/features/auth/viewmodel/auth_provider.dart (line 517): `'user_id': response.user!.id,`
- lib/features/dashboard/view/relatives_screen.dart (line 87): `.eq('user_id', user.id)`
- lib/features/dashboard/view/relatives_screen.dart (line 842): `'user_id': user.id,`
- lib/features/dashboard/view/relatives_screen.dart (line 913): `'user_id': target['id'],`
- lib/features/dashboard/view/relatives_screen.dart (line 1210): `.eq('user_id', user!.id);`
- lib/features/dashboard/viewmodel/home_provider.dart (line 125): `.eq('user_id', user.id)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 137): `.eq('user_id', user.id)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 161): `.eq('user_id', user.id)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 241): `.eq('user_id', user.id)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 255): `.eq('user_id', user.id)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 273): `.eq('user_id', user.id)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 295): `.eq('user_id', user.id)`
- lib/features/notifications/viewmodel/notification_provider.dart (line 235): `'user_id': me?['id'] ?? SupabaseService.currentUser?.id,`
- lib/features/notifications/viewmodel/notification_provider.dart (line 248): `'user_id': me?['id'] ?? SupabaseService.currentUser?.id,`

## username
**Text:** username
**Occurrences:**
- lib/shared/services/database_tables.dart (line 30): `static const String username = 'username';`

## avatar_url
**Text:** avatar_url
**Occurrences:**
- lib/shared/services/database_tables.dart (line 32): `static const String avatarUrl = 'avatar_url';`
- lib/shared/services/supabase_service.dart (line 145): `if (avatarUrl != null) row['avatar_url'] = avatarUrl;`
- lib/features/auth/viewmodel/auth_provider.dart (line 369): `'avatar_url': user.userMetadata?['avatar_url'] ??`
- lib/features/auth/viewmodel/auth_provider.dart (line 369): `'avatar_url': user.userMetadata?['avatar_url'] ??`
- lib/features/dashboard/model/family_member.dart (line 101): `final avatar = (json['avatar_url'] ??`
- lib/features/dashboard/model/family_member.dart (line 151): `'avatar_url': avatarUrl,`
- lib/features/dashboard/view/relatives_screen.dart (line 100): `final av = m['avatar_url'] ?? m['avatarUrl'] ?? m['profile_image'] ?? m['photo_url'];`
- lib/features/dashboard/view/relatives_screen.dart (line 103): `if (resolved != null && resolved.isNotEmpty) m['avatar_url'] = resolved;`
- lib/features/dashboard/view/relatives_screen.dart (line 468): `child: (member['avatar_url'] ?? '').toString().isNotEmpty`
- lib/features/dashboard/view/relatives_screen.dart (line 471): `(member['avatar_url'] ?? '').toString(),`
- lib/features/dashboard/view/relatives_screen.dart (line 887): `final avatarUrl = target['avatar_url'] ?? target['avatarUrl'] ?? target['profile_image'] ?? target['photo_url'];`
- lib/features/dashboard/view/relatives_screen.dart (line 901): `_members[idx]['avatar_url'] = resolvedAvatar;`
- lib/features/dashboard/view/relatives_screen.dart (line 903): `_members[idx]['avatar_url'] = avatarUrl;`
- lib/features/dashboard/view/relatives_screen.dart (line 934): `requesterAvatar = myProfile?['avatar_url'] ?? myProfile?['avatarUrl'] ?? myProfile?['photo_url'] ?? myProfile?['profile_image'];`
- lib/features/dashboard/view/widgets/top_bar.dart (line 92): `user?.userMetadata?["avatar_url"] ??`
- lib/features/dashboard/view/menu_drawer_screen.dart (line 39): `final avatar = user?.userMetadata?['avatar_url'] ?? user?.userMetadata?['picture'];`
- lib/features/notifications/viewmodel/notification_provider.dart (line 220): `final keys = ['avatar_url', 'avatarUrl', 'profile_image', 'photo_url', 'avatar', 'avatar_path', 'image_url'];`
- lib/features/notifications/viewmodel/notification_provider.dart (line 230): `requesterAvatar ??= notif.data?['requesterAvatar'] ?? notif.data?['avatar_url']?.toString();`
- lib/features/notifications/viewmodel/notification_provider.dart (line 238): `'avatar_url': requesterAvatar,`
- lib/features/profile/view/profile_screen.dart (line 70): `final avatar = profile?['avatar_url']?.toString() ??`
- lib/features/profile/view/profile_screen.dart (line 71): `user?.userMetadata?['avatar_url']?.toString() ??`
- lib/features/profile/view/profile_screen.dart (line 100): `final avatar = profile['avatar_url']?.toString() ??`
- lib/features/profile/view/profile_screen.dart (line 101): `user?.userMetadata?['avatar_url']?.toString() ??`

## login
**Text:** login
**Occurrences:**
- lib/core/utils/locale_keys.g.dart (line 3): `static const login = 'login';`

## dart_convert
**Text:** dart:convert
**Occurrences:**
- lib/shared/services/local_notification_service.dart (line 3): `import 'dart:convert';`
- lib/shared/services/sahha_service.dart (line 2): `import 'dart:convert';`

## android_notification_permission_request_
**Text:** Android notification permission request failed: $e
**Occurrences:**
- lib/shared/services/local_notification_service.dart (line 33): `if (kDebugMode) debugPrint('Android notification permission request failed: $e');`

## ios_notification_permission_request_fail
**Text:** iOS notification permission request failed: $e
**Occurrences:**
- lib/shared/services/local_notification_service.dart (line 42): `if (kDebugMode) debugPrint('iOS notification permission request failed: $e');`

## afiawellness_channel
**Text:** afiawellness_channel
**Occurrences:**
- lib/shared/services/local_notification_service.dart (line 54): `'afiawellness_channel',`

## general
**Text:** General
**Occurrences:**
- lib/shared/services/local_notification_service.dart (line 55): `'General',`

## general_notifications
**Text:** General notifications
**Occurrences:**
- lib/shared/services/local_notification_service.dart (line 56): `channelDescription: 'General notifications',`

## sampleprofile_0b8832b4_0088_4596_9347_7e
**Text:** SampleProfile-0b8832b4-0088-4596-9347-7eb1f057e05a
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 17): `'SampleProfile-0b8832b4-0088-4596-9347-7eb1f057e05a';`

## user_not_authenticated
**Text:** User not authenticated
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 31): `if (user == null) throw Exception('User not authenticated');`

## uri_encodequerycomponent_key_uri_encodeq
**Text:** ${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(v.toString())}
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 42): `parts.add('${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(v.toString())}');`

## uri_encodequerycomponent_key_uri_encodeq_1
**Text:** ${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(value.toString())}
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 45): `parts.add('${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(value.toString())}');`

## parts_join
**Text:** ?${parts.join(
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 48): `return parts.isNotEmpty ? '?${parts.join('&')}' : '';`

## sahha_get_uri
**Text:** Sahha GET â†’ $uri
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 60): `if (kDebugMode) debugPrint('Sahha GET â†’ $uri');`

## authorization
**Text:** Authorization
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 63): `'Authorization': authorizationHeader,`
- lib/shared/services/sahha_service.dart (line 424): `'Authorization': authorizationHeader,`
- lib/shared/services/sahha_service.dart (line 440): `'Authorization': authorizationHeader,`

## content_type
**Text:** Content-Type
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 64): `'Content-Type': 'application/json',`
- lib/shared/services/sahha_service.dart (line 425): `'Content-Type': 'application/json',`
- lib/shared/services/sahha_service.dart (line 441): `'Content-Type': 'application/json',`

## sahha_res_statuscode_path
**Text:** Sahha ${res.statusCode} â† $path
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 68): `debugPrint('Sahha ${res.statusCode} â† $path');`

## body_preview_preview
**Text:** Body preview: $preview
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 70): `debugPrint('Body preview: $preview');`

## raw
**Text:** raw
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 79): `parsedForStorage = {'raw': res.body};`
- lib/shared/services/sahha_service.dart (line 110): `return {'raw': res.body};`

## sahha_responses
**Text:** sahha_responses
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 82): `await SupabaseService.client.from('sahha_responses').insert({`
- lib/shared/services/sahha_service.dart (line 117): `'sahha_responses',`
- lib/shared/services/sahha_service.dart (line 455): `'sahha_responses', 'sahha_score', 'sahha_biomarkers',`

## endpoint
**Text:** endpoint
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 84): `'endpoint': path,`

## params
**Text:** params
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 85): `'params': query,`

## response
**Text:** response
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 86): `'response': parsedForStorage,`

## fetched_at
**Text:** fetched_at
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 87): `'fetched_at': DateTime.now().toUtc().toIso8601String(),`
- lib/shared/services/sahha_service.dart (line 306): `'fetched_at': DateTime.now().toUtc().toIso8601String(),`
- lib/shared/services/sahha_service.dart (line 345): `'fetched_at': fetchedAt,`
- lib/shared/services/sahha_service.dart (line 379): `'fetched_at': fetchedAt,`
- lib/shared/services/sahha_service.dart (line 396): `'fetched_at': DateTime.now().toUtc().toIso8601String(),`
- lib/shared/services/sahha_service.dart (line 411): `'fetched_at': DateTime.now().toUtc().toIso8601String(),`
- lib/features/dashboard/viewmodel/home_provider.dart (line 126): `.order('fetched_at', ascending: false)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 243): `.order('fetched_at', ascending: false)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 256): `.order('fetched_at', ascending: false)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 274): `.order('fetched_at', ascending: true)`

## raw_response_saved_to_sahha_responses
**Text:**   raw response saved to sahha_responses âœ“
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 89): `if (kDebugMode) debugPrint('  raw response saved to sahha_responses âœ“');`

## failed_to_save_raw_response_e
**Text:**   Failed to save raw response: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 91): `if (kDebugMode) debugPrint('  Failed to save raw response: $e');`

## sahha_401_token_expired_or_wrong_account
**Text:** Sahha 401: Token expired or wrong account.
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 96): `throw Exception('Sahha 401: Token expired or wrong account.');`

## sahha_api_res_statuscode_res_body
**Text:** Sahha API ${res.statusCode}: ${res.body}
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 99): `throw Exception('Sahha API ${res.statusCode}: ${res.body}');`

## decoded_length_items
**Text:**   â†’ ${decoded.length} items
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 105): `if (decoded is List) debugPrint('  â†’ ${decoded.length} items');`

## keys_decoded_keys_tolist
**Text:**   â†’ keys: ${decoded.keys.toList()}
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 106): `else if (decoded is Map) debugPrint('  â†’ keys: ${decoded.keys.toList()}');`

## sahha_score
**Text:** sahha_score
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 118): `'sahha_score',`
- lib/shared/services/sahha_service.dart (line 311): `await SupabaseService.client.from('sahha_score').insert(rows);`
- lib/shared/services/sahha_service.dart (line 455): `'sahha_responses', 'sahha_score', 'sahha_biomarkers',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 123): `.from('sahha_score')`
- lib/features/dashboard/viewmodel/home_provider.dart (line 239): `.from('sahha_score')`
- lib/features/dashboard/viewmodel/home_provider.dart (line 253): `.from('sahha_score')`
- lib/features/dashboard/viewmodel/home_provider.dart (line 271): `.from('sahha_score')`

## sahha_biomarkers
**Text:** sahha_biomarkers
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 119): `'sahha_biomarkers',`
- lib/shared/services/sahha_service.dart (line 350): `await SupabaseService.client.from('sahha_biomarkers').insert(rows);`
- lib/shared/services/sahha_service.dart (line 455): `'sahha_responses', 'sahha_score', 'sahha_biomarkers',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 135): `.from('sahha_biomarkers')`
- lib/features/dashboard/viewmodel/home_provider.dart (line 293): `.from('sahha_biomarkers')`

## sahha_archetypes
**Text:** sahha_archetypes
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 120): `'sahha_archetypes',`
- lib/shared/services/sahha_service.dart (line 382): `await SupabaseService.client.from('sahha_archetypes').insert(rows);`

## sahha_insight_trend
**Text:** sahha_insight_trend
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 121): `'sahha_insight_trend',`
- lib/shared/services/sahha_service.dart (line 389): `await SupabaseService.client.from('sahha_insight_trend').insert({`
- lib/shared/services/sahha_service.dart (line 456): `'sahha_insight_trend', 'sahha_insight_comparison',`

## sahha_insight_comparison
**Text:** sahha_insight_comparison
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 122): `'sahha_insight_comparison',`
- lib/shared/services/sahha_service.dart (line 404): `await SupabaseService.client.from('sahha_insight_comparison').insert({`
- lib/shared/services/sahha_service.dart (line 456): `'sahha_insight_trend', 'sahha_insight_comparison',`

## sahha_fetch_logs
**Text:** sahha_fetch_logs
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 123): `'sahha_fetch_logs',`
- lib/shared/services/sahha_service.dart (line 262): `await SupabaseService.client.from('sahha_fetch_logs').insert({`

## table_missing_table
**Text:** Table missing: $table
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 130): `if (kDebugMode) debugPrint('Table missing: $table');`

## completed
**Text:** completed
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 146): `var status = 'completed';`

## fetchandsaveall_start
**Text:** fetchAndSaveAll START
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 151): `debugPrint('fetchAndSaveAll START');`

## sahhaid_sahhaid
**Text:**   sahhaId : $sahhaId
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 152): `debugPrint('  sahhaId : $sahhaId');`

## userid_userid
**Text:**   userId  : $userId
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 153): `debugPrint('  userId  : $userId');`

## range_startdate_enddate
**Text:**   range   : $startDate â†’ $endDate
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 154): `debugPrint('  range   : $startDate â†’ $endDate');`

## startdatetime
**Text:** startDateTime
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 162): `'startDateTime': startDate,`
- lib/shared/services/sahha_service.dart (line 176): `'startDateTime': startDate,`
- lib/shared/services/sahha_service.dart (line 210): `'startDateTime': startDate,`
- lib/shared/services/sahha_service.dart (line 225): `'startDateTime': startDate,`
- lib/shared/services/sahha_service.dart (line 240): `'startDateTime': startDate,`

## enddatetime
**Text:** endDateTime
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 163): `'endDateTime': endDate,`
- lib/shared/services/sahha_service.dart (line 177): `'endDateTime': endDate,`
- lib/shared/services/sahha_service.dart (line 211): `'endDateTime': endDate,`
- lib/shared/services/sahha_service.dart (line 226): `'endDateTime': endDate,`
- lib/shared/services/sahha_service.dart (line 241): `'endDateTime': endDate,`

## types
**Text:** types
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 164): `'types': ['activity', AppStrings.sleep.tr(), 'wellbeing', 'mental_wellbeing', 'readiness'],`
- lib/shared/services/sahha_service.dart (line 179): `'types': [`

## activity
**Text:** activity
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 164): `'types': ['activity', AppStrings.sleep.tr(), 'wellbeing', 'mental_wellbeing', 'readiness'],`
- lib/shared/services/sahha_service.dart (line 178): `'categories': ['activity', 'body', 'engagement', AppStrings.sleep.tr(), 'vitals'],`
- lib/shared/services/sahha_service.dart (line 213): `AppStrings.name.tr(): 'activity',`
- lib/shared/services/sahha_service.dart (line 216): `await _insertInsightTrend(userId, body, startDate, endDate, 'score', 'activity');`
- lib/shared/services/sahha_service.dart (line 228): `AppStrings.name.tr(): 'activity',`
- lib/shared/services/sahha_service.dart (line 231): `await _insertInsightComparison(userId, body, startDate, endDate, 'score', 'activity');`
- lib/features/dashboard/viewmodel/home_provider.dart (line 233): `'activity',`

## wellbeing
**Text:** wellbeing
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 164): `'types': ['activity', AppStrings.sleep.tr(), 'wellbeing', 'mental_wellbeing', 'readiness'],`
- lib/features/dashboard/viewmodel/home_provider.dart (line 229): `'wellbeing',`

## mental_wellbeing
**Text:** mental_wellbeing
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 164): `'types': ['activity', AppStrings.sleep.tr(), 'wellbeing', 'mental_wellbeing', 'readiness'],`
- lib/features/dashboard/viewmodel/home_provider.dart (line 231): `'mental_wellbeing',`

## readiness
**Text:** readiness
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 164): `'types': ['activity', AppStrings.sleep.tr(), 'wellbeing', 'mental_wellbeing', 'readiness'],`
- lib/features/dashboard/viewmodel/home_provider.dart (line 230): `'readiness',`

## score_done
**Text:** âœ“ Score done
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 168): `if (kDebugMode) debugPrint('âœ“ Score done');`

## score_e
**Text:** âœ— Score: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 170): `if (kDebugMode) debugPrint('âœ— Score: $e');`

## categories
**Text:** categories
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 178): `'categories': ['activity', 'body', 'engagement', AppStrings.sleep.tr(), 'vitals'],`

## body
**Text:** body
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 178): `'categories': ['activity', 'body', 'engagement', AppStrings.sleep.tr(), 'vitals'],`

## engagement
**Text:** engagement
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 178): `'categories': ['activity', 'body', 'engagement', AppStrings.sleep.tr(), 'vitals'],`

## vitals
**Text:** vitals
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 178): `'categories': ['activity', 'body', 'engagement', AppStrings.sleep.tr(), 'vitals'],`

## floors_climbed
**Text:** floors_climbed
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 180): `AppStrings.steps.tr(), 'floors_climbed', 'active_hours', 'active_duration',`

## active_hours
**Text:** active_hours
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 180): `AppStrings.steps.tr(), 'floors_climbed', 'active_hours', 'active_duration',`

## active_duration
**Text:** active_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 180): `AppStrings.steps.tr(), 'floors_climbed', 'active_hours', 'active_duration',`

## activity_low_intensity_duration
**Text:** activity_low_intensity_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 181): `'activity_low_intensity_duration', 'activity_medium_intensity_duration',`

## activity_medium_intensity_duration
**Text:** activity_medium_intensity_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 181): `'activity_low_intensity_duration', 'activity_medium_intensity_duration',`

## activity_high_intensity_duration
**Text:** activity_high_intensity_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 182): `'activity_high_intensity_duration', 'activity_sedentary_duration',`

## activity_sedentary_duration
**Text:** activity_sedentary_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 182): `'activity_high_intensity_duration', 'activity_sedentary_duration',`

## active_energy_burned
**Text:** active_energy_burned
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 183): `'active_energy_burned', 'total_energy_burned',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 341): `updateMetric(AppStrings.calories.tr(), ['active_energy_burned', 'total_energy_burned']);`

## total_energy_burned
**Text:** total_energy_burned
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 183): `'active_energy_burned', 'total_energy_burned',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 341): `updateMetric(AppStrings.calories.tr(), ['active_energy_burned', 'total_energy_burned']);`

## height
**Text:** height
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 184): `'height', AppStrings.weight.tr(), 'body_mass_index', 'body_fat', 'fat_mass',`

## body_mass_index
**Text:** body_mass_index
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 184): `'height', AppStrings.weight.tr(), 'body_mass_index', 'body_fat', 'fat_mass',`

## body_fat
**Text:** body_fat
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 184): `'height', AppStrings.weight.tr(), 'body_mass_index', 'body_fat', 'fat_mass',`

## fat_mass
**Text:** fat_mass
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 184): `'height', AppStrings.weight.tr(), 'body_mass_index', 'body_fat', 'fat_mass',`

## lean_mass
**Text:** lean_mass
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 185): `'lean_mass', 'waist_circumference', 'resting_energy_burned',`

## waist_circumference
**Text:** waist_circumference
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 185): `'lean_mass', 'waist_circumference', 'resting_energy_burned',`

## resting_energy_burned
**Text:** resting_energy_burned
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 185): `'lean_mass', 'waist_circumference', 'resting_energy_burned',`

## app_sessions
**Text:** app_sessions
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 186): `'app_sessions', 'app_session_duration', 'app_session_average_duration',`

## app_session_duration
**Text:** app_session_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 186): `'app_sessions', 'app_session_duration', 'app_session_average_duration',`

## app_session_average_duration
**Text:** app_session_average_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 186): `'app_sessions', 'app_session_duration', 'app_session_average_duration',`

## sleep_start_time
**Text:** sleep_start_time
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 187): `'sleep_start_time', 'sleep_end_time', 'sleep_duration', 'sleep_debt',`

## sleep_end_time
**Text:** sleep_end_time
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 187): `'sleep_start_time', 'sleep_end_time', 'sleep_duration', 'sleep_debt',`

## sleep_duration
**Text:** sleep_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 187): `'sleep_start_time', 'sleep_end_time', 'sleep_duration', 'sleep_debt',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 339): `updateMetric(AppStrings.sleep.tr(), ['sleep_duration', 'sleep_in_bed_duration']);`

## sleep_debt
**Text:** sleep_debt
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 187): `'sleep_start_time', 'sleep_end_time', 'sleep_duration', 'sleep_debt',`

## sleep_interruptions
**Text:** sleep_interruptions
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 188): `'sleep_interruptions', 'sleep_in_bed_duration', 'sleep_awake_duration',`

## sleep_in_bed_duration
**Text:** sleep_in_bed_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 188): `'sleep_interruptions', 'sleep_in_bed_duration', 'sleep_awake_duration',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 339): `updateMetric(AppStrings.sleep.tr(), ['sleep_duration', 'sleep_in_bed_duration']);`

## sleep_awake_duration
**Text:** sleep_awake_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 188): `'sleep_interruptions', 'sleep_in_bed_duration', 'sleep_awake_duration',`

## sleep_light_duration
**Text:** sleep_light_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 189): `'sleep_light_duration', 'sleep_rem_duration', 'sleep_deep_duration',`

## sleep_rem_duration
**Text:** sleep_rem_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 189): `'sleep_light_duration', 'sleep_rem_duration', 'sleep_deep_duration',`

## sleep_deep_duration
**Text:** sleep_deep_duration
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 189): `'sleep_light_duration', 'sleep_rem_duration', 'sleep_deep_duration',`

## sleep_regularity
**Text:** sleep_regularity
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 190): `'sleep_regularity', 'sleep_latency', 'sleep_efficiency',`

## sleep_latency
**Text:** sleep_latency
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 190): `'sleep_regularity', 'sleep_latency', 'sleep_efficiency',`

## sleep_efficiency
**Text:** sleep_efficiency
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 190): `'sleep_regularity', 'sleep_latency', 'sleep_efficiency',`

## heart_rate_resting
**Text:** heart_rate_resting
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 191): `'heart_rate_resting', 'heart_rate_sleep',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 340): `updateMetric('Heart Rate', ['heart_rate_resting', 'heart_rate_sleep']);`

## heart_rate_sleep
**Text:** heart_rate_sleep
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 191): `'heart_rate_resting', 'heart_rate_sleep',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 340): `updateMetric('Heart Rate', ['heart_rate_resting', 'heart_rate_sleep']);`

## heart_rate_variability_sdnn
**Text:** heart_rate_variability_sdnn
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 192): `'heart_rate_variability_sdnn', 'heart_rate_variability_rmssd',`

## heart_rate_variability_rmssd
**Text:** heart_rate_variability_rmssd
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 192): `'heart_rate_variability_sdnn', 'heart_rate_variability_rmssd',`

## respiratory_rate
**Text:** respiratory_rate
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 193): `'respiratory_rate', 'respiratory_rate_sleep',`

## respiratory_rate_sleep
**Text:** respiratory_rate_sleep
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 193): `'respiratory_rate', 'respiratory_rate_sleep',`

## oxygen_saturation
**Text:** oxygen_saturation
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 194): `'oxygen_saturation', 'oxygen_saturation_sleep',`

## oxygen_saturation_sleep
**Text:** oxygen_saturation_sleep
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 194): `'oxygen_saturation', 'oxygen_saturation_sleep',`

## vo2_max
**Text:** vo2_max
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 195): `'vo2_max', 'blood_glucose',`

## blood_glucose
**Text:** blood_glucose
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 195): `'vo2_max', 'blood_glucose',`

## blood_pressure_systolic
**Text:** blood_pressure_systolic
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 196): `'blood_pressure_systolic', 'blood_pressure_diastolic',`

## blood_pressure_diastolic
**Text:** blood_pressure_diastolic
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 196): `'blood_pressure_systolic', 'blood_pressure_diastolic',`

## body_temperature_basal
**Text:** body_temperature_basal
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 197): `'body_temperature_basal', 'skin_temperature_sleep',`

## skin_temperature_sleep
**Text:** skin_temperature_sleep
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 197): `'body_temperature_basal', 'skin_temperature_sleep',`

## biomarkers_done
**Text:** âœ“ Biomarkers done
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 202): `if (kDebugMode) debugPrint('âœ“ Biomarkers done');`

## biomarkers_e
**Text:** âœ— Biomarkers: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 204): `if (kDebugMode) debugPrint('âœ— Biomarkers: $e');`

## category
**Text:** category
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 212): `'category': 'score',`
- lib/shared/services/sahha_service.dart (line 227): `'category': 'score',`
- lib/shared/services/sahha_service.dart (line 340): `'category': (item['category'] ?? item['categoryType'])?.toString(),`
- lib/shared/services/sahha_service.dart (line 340): `'category': (item['category'] ?? item['categoryType'])?.toString(),`
- lib/shared/services/sahha_service.dart (line 391): `'category': category,`
- lib/shared/services/sahha_service.dart (line 406): `'category': category,`

## score
**Text:** score
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 212): `'category': 'score',`
- lib/shared/services/sahha_service.dart (line 216): `await _insertInsightTrend(userId, body, startDate, endDate, 'score', 'activity');`
- lib/shared/services/sahha_service.dart (line 227): `'category': 'score',`
- lib/shared/services/sahha_service.dart (line 231): `await _insertInsightComparison(userId, body, startDate, endDate, 'score', 'activity');`
- lib/shared/services/sahha_service.dart (line 297): `final value = item['value'] ?? item['score'];`
- lib/shared/services/sahha_service.dart (line 369): `final rawScore = item['score'] ?? item['archetype_score'];`

## insight_trend_done
**Text:** âœ“ Insight trend done
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 217): `if (kDebugMode) debugPrint('âœ“ Insight trend done');`

## trend_e
**Text:** âœ— Trend: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 219): `if (kDebugMode) debugPrint('âœ— Trend: $e');`

## insight_comparison_done
**Text:** âœ“ Insight comparison done
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 232): `if (kDebugMode) debugPrint('âœ“ Insight comparison done');`

## comparison_e
**Text:** âœ— Comparison: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 234): `if (kDebugMode) debugPrint('âœ— Comparison: $e');`

## overall_wellness
**Text:** overall_wellness
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 242): `AppStrings.name.tr(): 'overall_wellness',`

## periodicity
**Text:** periodicity
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 243): `'periodicity': 'weekly',`
- lib/shared/services/sahha_service.dart (line 374): `'periodicity': (item['periodicity'] ?? item['periodicityType'])?.toString(),`
- lib/shared/services/sahha_service.dart (line 374): `'periodicity': (item['periodicity'] ?? item['periodicityType'])?.toString(),`

## weekly
**Text:** weekly
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 243): `'periodicity': 'weekly',`

## archetypes_done
**Text:** âœ“ Archetypes done
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 247): `if (kDebugMode) debugPrint('âœ“ Archetypes done');`

## archetypes_e
**Text:** âœ— Archetypes: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 249): `if (kDebugMode) debugPrint('âœ— Archetypes: $e');`

## fetchandsaveall_complete
**Text:** fetchAndSaveAll COMPLETE âœ“
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 254): `if (kDebugMode) debugPrint('fetchAndSaveAll COMPLETE âœ“');`

## start_time
**Text:** start_time
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 264): `'start_time': startTime.toIso8601String(),`

## end_time
**Text:** end_time
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 265): `'end_time': DateTime.now().toUtc().toIso8601String(),`

## status
**Text:** status
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 266): `'status': status,`
- lib/features/dashboard/model/family_member.dart (line 127): `final raw = json['status'] ?? json['health_status'] ?? json['healthStatus'];`
- lib/features/dashboard/model/family_member.dart (line 155): `'status': status.toString().split('.').last,`

## details
**Text:** details
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 267): `'details': details,`
- lib/shared/services/sahha_service.dart (line 344): `'details': item['details'],`
- lib/shared/services/sahha_service.dart (line 344): `'details': item['details'],`
- lib/shared/services/sahha_service.dart (line 378): `'details': item['details'],`
- lib/shared/services/sahha_service.dart (line 378): `'details': item['details'],`

## failed_to_log_fetch_e
**Text:** Failed to log fetch: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 270): `if (kDebugMode) debugPrint('Failed to log fetch: $e');`

## score_empty_response_nothing_to_insert
**Text:**   Score: empty response, nothing to insert
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 291): `if (kDebugMode) debugPrint('  Score: empty response, nothing to insert');`

## type
**Text:** type
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 296): `final scoreType = (item['type'] ?? item[AppStrings.name.tr()] ?? item['scoreType'])?.toString();`
- lib/shared/services/sahha_service.dart (line 330): `(item['type'] ?? item['biomarkerType'] ?? item['metric'] ?? item[AppStrings.name.tr()])`
- lib/shared/services/sahha_service.dart (line 373): `AppStrings.name.tr(): (item[AppStrings.name.tr()] ?? item['type'] ?? 'unknown').toString(),`

## scoretype
**Text:** scoreType
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 296): `final scoreType = (item['type'] ?? item[AppStrings.name.tr()] ?? item['scoreType'])?.toString();`

## value
**Text:** value
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 297): `final value = item['value'] ?? item['score'];`
- lib/shared/services/sahha_service.dart (line 332): `final rawVal = item['value'] ?? item['amount'];`
- lib/shared/services/sahha_service.dart (line 342): `'value': value,`
- lib/features/dashboard/model/activity_metric.dart (line 31): `value: json['value'] ?? '--',`
- lib/features/dashboard/model/activity_metric.dart (line 40): `'value': value,`
- lib/features/dashboard/viewmodel/home_provider.dart (line 310): `if (row == null || row['value'] == null) continue;`
- lib/features/dashboard/viewmodel/home_provider.dart (line 311): `final value = (row['value'] as num).toDouble();`

## start_datetime
**Text:** start_datetime
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 300): `'start_datetime': startDt?.toIso8601String(),`
- lib/shared/services/sahha_service.dart (line 393): `'start_datetime': DateTime.tryParse(startDate)?.toIso8601String(),`
- lib/shared/services/sahha_service.dart (line 408): `'start_datetime': DateTime.tryParse(startDate)?.toIso8601String(),`

## end_datetime
**Text:** end_datetime
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 301): `'end_datetime': endDt?.toIso8601String(),`
- lib/shared/services/sahha_service.dart (line 394): `'end_datetime': DateTime.tryParse(endDate)?.toIso8601String(),`
- lib/shared/services/sahha_service.dart (line 409): `'end_datetime': DateTime.tryParse(endDate)?.toIso8601String(),`

## score_type
**Text:** score_type
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 302): `'score_type': scoreType ?? 'unknown',`
- lib/features/dashboard/viewmodel/home_provider.dart (line 242): `.eq('score_type', t)`

## unknown
**Text:** unknown
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 302): `'score_type': scoreType ?? 'unknown',`
- lib/shared/services/sahha_service.dart (line 331): `?.toString() ?? 'unknown';`
- lib/shared/services/sahha_service.dart (line 373): `AppStrings.name.tr(): (item[AppStrings.name.tr()] ?? item['type'] ?? 'unknown').toString(),`

## score_value
**Text:** score_value
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 303): `'score_value': value is num ? value : num.tryParse(value?.toString() ?? ''),`
- lib/features/dashboard/viewmodel/home_provider.dart (line 246): `if (row != null && row['score_value'] != null) {`
- lib/features/dashboard/viewmodel/home_provider.dart (line 260): `if (scoreRow != null && scoreRow['score_value'] != null) {`
- lib/features/dashboard/viewmodel/home_provider.dart (line 261): `_healthScore = (scoreRow['score_value'] as num).toDouble();`
- lib/features/dashboard/viewmodel/home_provider.dart (line 279): `final v = row['score_value'];`

## components
**Text:** components
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 304): `'components': (item['components'] is Map || item['components'] is List)`
- lib/shared/services/sahha_service.dart (line 304): `'components': (item['components'] is Map || item['components'] is List)`
- lib/shared/services/sahha_service.dart (line 304): `'components': (item['components'] is Map || item['components'] is List)`
- lib/shared/services/sahha_service.dart (line 305): `? item['components'] : null,`

## r_score_type_r_score_value
**Text:** ${r['score_type']}=${r['score_value']}
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 310): `if (kDebugMode) debugPrint('  Inserting ${rows.length} score rows: ${rows.map((r) => "${r['score_type']}=${r['score_value']}").join(', ')}');`

## inserting_rows_length_score_rows_rows_ma
**Text:**   Inserting ${rows.length} score rows: ${rows.map((r) => "${r[
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 310): `if (kDebugMode) debugPrint('  Inserting ${rows.length} score rows: ${rows.map((r) => "${r['score_type']}=${r['score_value']}").join(', ')}');`

## r
**Text:** ]}=${r[
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 310): `if (kDebugMode) debugPrint('  Inserting ${rows.length} score rows: ${rows.map((r) => "${r['score_type']}=${r['score_value']}").join(', ')}');`

## join
**Text:** ]}").join(
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 310): `if (kDebugMode) debugPrint('  Inserting ${rows.length} score rows: ${rows.map((r) => "${r['score_type']}=${r['score_value']}").join(', ')}');`

## biomarkers_empty_response_nothing_to_ins
**Text:**   Biomarkers: empty response, nothing to insert
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 323): `if (kDebugMode) debugPrint('  Biomarkers: empty response, nothing to insert');`

## biomarkertype
**Text:** biomarkerType
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 330): `(item['type'] ?? item['biomarkerType'] ?? item['metric'] ?? item[AppStrings.name.tr()])`

## metric
**Text:** metric
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 330): `(item['type'] ?? item['biomarkerType'] ?? item['metric'] ?? item[AppStrings.name.tr()])`

## amount
**Text:** amount
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 332): `final rawVal = item['value'] ?? item['amount'];`

## observedat
**Text:** observedAt
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 335): `(item['observedAt'] ?? item['observed_at'] ?? '').toString(),`

## observed_at
**Text:** observed_at
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 335): `(item['observedAt'] ?? item['observed_at'] ?? '').toString(),`
- lib/shared/services/sahha_service.dart (line 341): `'observed_at': observedAt?.toIso8601String(),`
- lib/features/dashboard/viewmodel/home_provider.dart (line 138): `.order('observed_at', ascending: false)`
- lib/features/dashboard/viewmodel/home_provider.dart (line 296): `.order('observed_at', ascending: false)`

## biomarker_type
**Text:** biomarker_type
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 339): `'biomarker_type': biomarkerType,`
- lib/features/dashboard/viewmodel/home_provider.dart (line 302): `final type = r['biomarker_type']?.toString();`

## categorytype
**Text:** categoryType
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 340): `'category': (item['category'] ?? item['categoryType'])?.toString(),`

## unit
**Text:** unit
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 343): `'unit': item['unit']?.toString(),`
- lib/shared/services/sahha_service.dart (line 343): `'unit': item['unit']?.toString(),`
- lib/features/dashboard/model/activity_metric.dart (line 32): `unit: json['unit'] ?? '',`
- lib/features/dashboard/model/activity_metric.dart (line 41): `'unit': unit,`

## inserting_rows_length_biomarker_rows
**Text:**   Inserting ${rows.length} biomarker rows
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 349): `if (kDebugMode) debugPrint('  Inserting ${rows.length} biomarker rows');`

## archetypes_empty_response
**Text:**   Archetypes: empty response
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 361): `if (kDebugMode) debugPrint('  Archetypes: empty response');`

## periodstart
**Text:** periodStart
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 367): `final periodStart = DateTime.tryParse((item['periodStart'] ?? item['period_start'] ?? '').toString());`

## period_start
**Text:** period_start
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 367): `final periodStart = DateTime.tryParse((item['periodStart'] ?? item['period_start'] ?? '').toString());`
- lib/shared/services/sahha_service.dart (line 375): `'period_start': periodStart?.toIso8601String(),`

## periodend
**Text:** periodEnd
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 368): `final periodEnd = DateTime.tryParse((item['periodEnd'] ?? item['period_end'] ?? '').toString());`

## period_end
**Text:** period_end
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 368): `final periodEnd = DateTime.tryParse((item['periodEnd'] ?? item['period_end'] ?? '').toString());`
- lib/shared/services/sahha_service.dart (line 376): `'period_end': periodEnd?.toIso8601String(),`

## archetype_score
**Text:** archetype_score
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 369): `final rawScore = item['score'] ?? item['archetype_score'];`
- lib/shared/services/sahha_service.dart (line 377): `'archetype_score': score,`

## periodicitytype
**Text:** periodicityType
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 374): `'periodicity': (item['periodicity'] ?? item['periodicityType'])?.toString(),`

## data
**Text:** data
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 395): `'data': body,`
- lib/shared/services/sahha_service.dart (line 410): `'data': body,`

## types_activity_types_sleep_types_wellbei
**Text:** &types=activity&types=sleep&types=wellbeing&types=mental_wellbeing&types=readiness
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 420): `'&types=activity&types=sleep&types=wellbeing&types=mental_wellbeing&types=readiness',`
- lib/shared/services/sahha_service.dart (line 437): `'&types=activity&types=sleep&types=wellbeing&types=mental_wellbeing&types=readiness',`

## testing_sahha_api_uri
**Text:** Testing Sahha API: $uri
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 422): `debugPrint('Testing Sahha API: $uri');`

## test_res_statuscode_res_body
**Text:** Test ${res.statusCode}: ${res.body}
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 427): `debugPrint('Test ${res.statusCode}: ${res.body}');`

## test_error_e
**Text:** Test error: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 429): `debugPrint('Test error: $e');`
- lib/shared/services/sahha_service.dart (line 446): `return 'Test error: $e';`

## res_body_substring_0_500
**Text:** ${res.body.substring(0, 500)}...
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 443): `final preview = res.body.length > 500 ? '${res.body.substring(0, 500)}...' : res.body;`

## t_res_is_list_res_length_0
**Text:** $t: ${res is List ? res.length : 0}
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 460): `parts.add('$t: ${res is List ? res.length : 0}');`

## t_error
**Text:** $t: error
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 461): `} catch (e) { parts.add('$t: error'); }`

## counts_error_e
**Text:** Counts error: $e
**Occurrences:**
- lib/shared/services/sahha_service.dart (line 465): `return 'Counts error: $e';`

## session_refresh_service_already_running
**Text:** Session refresh service already running
**Occurrences:**
- lib/shared/services/session_refresh_service.dart (line 12): `if (kDebugMode) debugPrint('Session refresh service already running');`

## starting_session_refresh_service
**Text:** Starting session refresh service
**Occurrences:**
- lib/shared/services/session_refresh_service.dart (line 16): `if (kDebugMode) debugPrint('Starting session refresh service');`

## no_active_session_to_refresh
**Text:** No active session to refresh
**Occurrences:**
- lib/shared/services/session_refresh_service.dart (line 21): `if (kDebugMode) debugPrint('No active session to refresh');`

## auto_refreshing_session
**Text:** Auto-refreshing session...
**Occurrences:**
- lib/shared/services/session_refresh_service.dart (line 26): `if (kDebugMode) debugPrint('Auto-refreshing session...');`

## session_auto_refreshed
**Text:** âœ… Session auto-refreshed
**Occurrences:**
- lib/shared/services/session_refresh_service.dart (line 28): `if (kDebugMode) debugPrint('âœ… Session auto-refreshed');`

## session_refresh_failed_e
**Text:** Session refresh failed: $e
**Occurrences:**
- lib/shared/services/session_refresh_service.dart (line 30): `if (kDebugMode) debugPrint('Session refresh failed: $e');`
- lib/features/auth/viewmodel/auth_provider.dart (line 477): `if (kDebugMode) debugPrint('Session refresh failed: $e');`

## session_refresh_service_stopped
**Text:** Session refresh service stopped
**Occurrences:**
- lib/shared/services/session_refresh_service.dart (line 38): `if (kDebugMode) debugPrint('Session refresh service stopped');`

## dart_math
**Text:** dart:math
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 1): `import 'dart:math';`
- lib/features/auth/viewmodel/auth_provider.dart (line 1): `import 'dart:math';`
- lib/features/auth/viewmodel/biometric_provider.dart (line 1): `import 'dart:math';`
- lib/features/dashboard/view/widgets/exercise_preview.dart (line 1): `import 'dart:math' as math;`
- lib/features/dashboard/view/widgets/health_score_card.dart (line 2): `import 'dart:math' as math;`

## sb_publishable_tlyod4uodmikyxea36r_jq_c4
**Text:** sb_publishable_tlyOD4UODMIkYXEa36r_jQ_C4421E7i
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 25): `anonKey: 'sb_publishable_tlyOD4UODMIkYXEa36r_jQ_C4421E7i',`

## auth_event_data_event_user_data_session_
**Text:** Auth event: ${data.event}, user=${data.session?.user.email}
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 36): `debugPrint('Auth event: ${data.event}, user=${data.session?.user.email}');`

## uri_base_origin_approutes_logincallback
**Text:** ${Uri.base.origin}${AppRoutes.loginCallback}
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 59): `return '${Uri.base.origin}${AppRoutes.loginCallback}';`

## failed_to_fetch_profile_e
**Text:** Failed to fetch profile: $e
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 83): `if (kDebugMode) debugPrint('Failed to fetch profile: $e');`

## avatars
**Text:** avatars
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 113): `bucket = 'avatars';`

## getpublicurlforpath_error_e
**Text:** getPublicUrlForPath error: $e
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 122): `if (kDebugMode) debugPrint('getPublicUrlForPath error: $e');`

## biometric_enabled
**Text:** biometric_enabled
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 149): `if (biometricEnabled != null) row['biometric_enabled'] = biometricEnabled;`
- lib/features/auth/viewmodel/biometric_provider.dart (line 8): `static const _keyEnabled      = 'biometric_enabled';`
- lib/features/settings/viewmodel/account_settings_provider.dart (line 46): `_twoFactorEnabled = (profile['biometric_enabled'] == true);`

## biometric_device_id
**Text:** biometric_device_id
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 150): `if (biometricDeviceId != null) row['biometric_device_id'] = biometricDeviceId;`
- lib/features/auth/viewmodel/biometric_provider.dart (line 12): `static const _keyDeviceId     = 'biometric_device_id';`

## terms_agreed
**Text:** terms_agreed
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 151): `if (termsAgreed != null) row['terms_agreed'] = termsAgreed;`

## terms_agreed_at
**Text:** terms_agreed_at
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 152): `if (termsAgreedAt != null) row['terms_agreed_at'] = termsAgreedAt;`

## failed_to_upsert_profile_e
**Text:** Failed to upsert profile: $e
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 157): `if (kDebugMode) debugPrint('Failed to upsert profile: $e');`
- lib/features/auth/viewmodel/auth_provider.dart (line 445): `if (kDebugMode) debugPrint('Failed to upsert profile: $e');`

## ensureafiaid_starting_for_user_u_id
**Text:** ensureAfiaId: starting for user ${u.id}
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 184): `if (kDebugMode) debugPrint('ensureAfiaId: starting for user ${u.id}');`

## afia_n
**Text:** AFIA-$n
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 193): `return 'AFIA-$n';`
- lib/features/auth/viewmodel/auth_provider.dart (line 391): `return 'AFIA-$n';`

## ensureafiaid_trying_candidate_candidate
**Text:** ensureAfiaId: trying candidate $candidate
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 199): `if (kDebugMode) debugPrint('ensureAfiaId: trying candidate $candidate');`

## ensureafiaid_assigning_candidate_to_u_id
**Text:** ensureAfiaId: assigning $candidate to ${u.id}
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 208): `if (kDebugMode) debugPrint('ensureAfiaId: assigning $candidate to ${u.id}');`

## ensureafiaid_assigned_updated_profile_up
**Text:** ensureAfiaId: assigned, updated profile: $updated
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 211): `if (kDebugMode) debugPrint('ensureAfiaId: assigned, updated profile: $updated');`

## afia_id_ensure_attempt_failed_e
**Text:** Afia ID ensure attempt failed: $e
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 215): `if (kDebugMode) debugPrint('Afia ID ensure attempt failed: $e');`

## ensureafiaid_profiles_afia_id_column_mis
**Text:** ensureAfiaId: profiles.afia_id column missing â€” saving local Afia ID
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 219): `if (kDebugMode) debugPrint('ensureAfiaId: profiles.afia_id column missing â€” saving local Afia ID');`

## local_afia_u_id
**Text:** local_afia_${u.id}
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 221): `await prefs.setString('local_afia_${u.id}', candidate);`

## local_afia_id
**Text:** local_afia_id
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 222): `return {'local_afia_id': candidate};`
- lib/features/dashboard/view/menu_drawer_screen.dart (line 55): `final localAfia = profile?['local_afia_id']?.toString();`

## ensureafiaid_failed_to_save_local_afia_i
**Text:** ensureAfiaId: failed to save local Afia ID: $inner
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 225): `if (kDebugMode) debugPrint('ensureAfiaId: failed to save local Afia ID: $inner');`

## ensureafiaid_error_e
**Text:** ensureAfiaId error: $e
**Occurrences:**
- lib/shared/services/supabase_service.dart (line 231): `if (kDebugMode) debugPrint('ensureAfiaId error: $e');`

## no_worries_enter_your_email_and_we_we_ll
**Text:** No worries! Enter your email and we we'll send you a reset link.
**Occurrences:**
- lib/core/utils/app_strings.dart (line 74): `static const String enterYourEmailToResetPassword = "No worries! Enter your email and we we'll send you a reset link.";`

## we_ve_sent_a_password_reset_link_to
**Text:** We've sent a password reset link to
**Occurrences:**
- lib/core/utils/app_strings.dart (line 94): `static const String verificationEmailSent ="We've sent a password reset link to";`

## inter
**Text:** Inter
**Occurrences:**
- lib/core/utils/app_text_styles.dart (line 6): `static const String fontFamily = 'Inter';`
- lib/main.dart (line 96): `theme: ThemeData(fontFamily: 'Inter', useMaterial3: true),`

## has_seen_language_screen
**Text:** has_seen_language_screen
**Occurrences:**
- lib/core/utils/language_screen_helper.dart (line 4): `static const String _key = 'has_seen_language_screen';`

## last_auth_route
**Text:** last_auth_route
**Occurrences:**
- lib/core/utils/last_auth_route_helper.dart (line 4): `static const _key = 'last_auth_route';`

## onboarding_done
**Text:** onboarding_done
**Occurrences:**
- lib/features/auth/services/onboarding_storage.dart (line 4): `static const _key = 'onboarding_done';`

## true
**Text:** true
**Occurrences:**
- lib/features/auth/services/onboarding_storage.dart (line 9): `return v == 'true';`
- lib/features/auth/services/onboarding_storage.dart (line 13): `await _storage.write(key: _key, value: 'true');`
- lib/features/auth/viewmodel/biometric_provider.dart (line 32): `_enabled              = v == 'true';`
- lib/features/auth/viewmodel/biometric_provider.dart (line 82): `await _storage.write(key: _keyEnabled, value: value ? 'true' : 'false');`

## authcallback_uri_uri
**Text:** ðŸ”— AuthCallback URI: $uri
**Occurrences:**
- lib/features/auth/view/auth_callback_screen.dart (line 39): `debugPrint('ðŸ”— AuthCallback URI: $uri');`

## getsessionfromurl_error_ignored_e
**Text:** ðŸ”— getSessionFromUrl error (ignored): $e
**Occurrences:**
- lib/features/auth/view/auth_callback_screen.dart (line 48): `debugPrint('ðŸ”— getSessionFromUrl error (ignored): $e');`

## no_session_from_url_attempting_signinpen
**Text:** ðŸ”— No session from URL â€” attempting signInPending
**Occurrences:**
- lib/features/auth/view/auth_callback_screen.dart (line 63): `if (kDebugMode) debugPrint('ðŸ”— No session from URL â€” attempting signInPending');`

## signinpending_failed_e
**Text:** ðŸ”— signInPending failed: $e
**Occurrences:**
- lib/features/auth/view/auth_callback_screen.dart (line 69): `if (kDebugMode) debugPrint('ðŸ”— signInPending failed: $e');`

## password_recovery_detected_update_passwo
**Text:** ðŸ”— Password recovery detected â†’ Update Password screen
**Occurrences:**
- lib/features/auth/view/auth_callback_screen.dart (line 76): `debugPrint('ðŸ”— Password recovery detected â†’ Update Password screen');`

## signin
**Text:** SIGNIN
**Occurrences:**
- lib/features/auth/view/auth_callback_screen.dart (line 84): `debugPrint('ðŸ”— User: ${user?.email}, navigating to ${user != null ? AppStrings.home.tr() : "SIGNIN"}');`

## user_user_email_navigating_to_user_null_
**Text:** ðŸ”— User: ${user?.email}, navigating to ${user != null ? AppStrings.home.tr() : "SIGNIN"}
**Occurrences:**
- lib/features/auth/view/auth_callback_screen.dart (line 84): `debugPrint('ðŸ”— User: ${user?.email}, navigating to ${user != null ? AppStrings.home.tr() : "SIGNIN"}');`

## authcallback_error_e
**Text:** ðŸ”— AuthCallback error: $e
**Occurrences:**
- lib/features/auth/view/auth_callback_screen.dart (line 90): `debugPrint('ðŸ”— AuthCallback error: $e');`

## appstrings_resendemail_tr_resendtimer_s
**Text:** ${AppStrings.resendEmail.tr()} ($_resendTimer s)
**Occurrences:**
- lib/features/auth/view/check_your_email_screen.dart (line 224): `: '${AppStrings.resendEmail.tr()} ($_resendTimer s)',`

## appstrings_didntreceiveemail_tr_appstrin
**Text:** ${AppStrings.didntReceiveEmail.tr()} ${AppStrings.resendEmail.tr()}
**Occurrences:**
- lib/features/auth/view/email_verification_screen.dart (line 107): `: '${AppStrings.didntReceiveEmail.tr()} ${AppStrings.resendEmail.tr()}',`

## no_email_found_to_resend_verification
**Text:** No email found to resend verification.
**Occurrences:**
- lib/features/auth/view/email_verification_screen.dart (line 165): `throw Exception('No email found to resend verification.');`

## emailverification_checkverification_curr
**Text:** EmailVerification _checkVerification -> currentUser: ${current?.email}, emailConfirmedAt: ${current?.emailConfirmedAt}
**Occurrences:**
- lib/features/auth/view/email_verification_screen.dart (line 204): `'EmailVerification _checkVerification -> currentUser: ${current?.email}, emailConfirmedAt: ${current?.emailConfirmedAt}',`

## attempting_signinpending
**Text:** Attempting signInPending...
**Occurrences:**
- lib/features/auth/view/email_verification_screen.dart (line 211): `debugPrint('Attempting signInPending...');`

## after_signinpending_currentuser_current_
**Text:** After signInPending -> currentUser: ${current?.email}, emailConfirmedAt: ${current?.emailConfirmedAt}
**Occurrences:**
- lib/features/auth/view/email_verification_screen.dart (line 217): `'After signInPending -> currentUser: ${current?.email}, emailConfirmedAt: ${current?.emailConfirmedAt}',`

## emailverification_checkverification_erro
**Text:** EmailVerification _checkVerification error: $e
**Occurrences:**
- lib/features/auth/view/email_verification_screen.dart (line 238): `debugPrint('EmailVerification _checkVerification error: $e');`

## approutes_checkyouremail_email_email
**Text:** ${AppRoutes.checkYourEmail}?email=$email
**Occurrences:**
- lib/features/auth/view/forgot_password_screen.dart (line 63): `context.push('${AppRoutes.checkYourEmail}?email=$email');`

## english_in_english
**Text:** english_in_english
**Occurrences:**
- lib/features/auth/view/language_selection_screen.dart (line 70): `subtitle: 'english_in_english'`

## arabic_in_english
**Text:** arabic_in_english
**Occurrences:**
- lib/features/auth/view/language_selection_screen.dart (line 109): `subtitle: 'arabic_in_english'.tr(),`

## return_after_loading
**Text:** return_after_loading
**Occurrences:**
- lib/features/auth/view/language_selection_screen.dart (line 163): `await prefs.setString('return_after_loading', AppStrings.accountSettings.tr());`
- lib/features/auth/view/loading_screen.dart (line 91): `final returnAfter = prefs.getString('return_after_loading');`
- lib/features/auth/view/loading_screen.dart (line 93): `await prefs.remove('return_after_loading');`

## please_select_language
**Text:** please_select_language
**Occurrences:**
- lib/features/auth/view/language_selection_screen.dart (line 174): `'please_select_language'.tr(),`

## first_time_user
**Text:** first_time_user
**Occurrences:**
- lib/features/auth/view/loading_screen.dart (line 101): `final isFirstTime = prefs.getBool('first_time_user') ?? true;`
- lib/features/auth/view/onboarding_screen.dart (line 37): `await prefs.setBool('first_time_user', false);`

## provider
**Text:** provider
**Occurrences:**
- lib/features/auth/view/loading_screen.dart (line 116): `final provider = user.appMetadata['provider']?.toString();`
- lib/features/auth/viewmodel/auth_callback_provider.dart (line 47): `final provider = user.appMetadata['provider']?.toString();`

## biometric_session_restored_home
**Text:** âœ… Biometric session restored â†’ home
**Occurrences:**
- lib/features/auth/view/signin_screen.dart (line 109): `if (kDebugMode) debugPrint('âœ… Biometric session restored â†’ home');`

## jwt_expired_re_auth_via_provider_name
**Text:** JWT expired, re-auth via ${provider.name}
**Occurrences:**
- lib/features/auth/view/signin_screen.dart (line 116): `if (kDebugMode) debugPrint('JWT expired, re-auth via ${provider.name}');`

## biometric_error_e
**Text:** Biometric error: $e
**Occurrences:**
- lib/features/auth/view/signin_screen.dart (line 130): `if (kDebugMode) debugPrint('Biometric error: $e');`

## appstrings_erroroccurred_tr_e_tostring
**Text:** ${AppStrings.errorOccurred.tr()}: ${e.toString()}
**Occurrences:**
- lib/features/auth/view/signin_screen.dart (line 131): `_showSnack('${AppStrings.errorOccurred.tr()}: ${e.toString()}', AppColors.error);`

## oauth_complete_home
**Text:** âœ… OAuth complete â†’ home
**Occurrences:**
- lib/features/auth/view/signin_screen.dart (line 165): `if (kDebugMode) debugPrint('âœ… OAuth complete â†’ home');`

## continue_with_biometrics
**Text:** Continue with Biometrics
**Occurrences:**
- lib/features/auth/view/signin_screen.dart (line 271): `'Continue with Biometrics',`

## sign_in_using_your_account
**Text:** Sign in using your account
**Occurrences:**
- lib/features/auth/view/signin_screen.dart (line 424): `'Sign in using your account',`

## first_registration_consent
**Text:** First Registration Consent
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 118): `'First Registration Consent',`

## privacy_notice_data_processing_consent
**Text:** Privacy Notice & Data Processing Consent
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 149): `_H1('Privacy Notice & Data Processing Consent'),`

## purpose_identity
**Text:** Purpose & Identity
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 151): `_H2('Purpose & Identity'),`

## types_of_personal_data
**Text:** Types of Personal Data
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 157): `_H2('Types of Personal Data'),`

## i_acknowledge_and_agree_that_afia_may_co
**Text:** I acknowledge and agree that Afia may collect and process my personal data, including but not limited to:
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 160): `'I acknowledge and agree that Afia may collect and process my personal data, including but not limited to:',`

## basic_identification_data_such_as_name_a
**Text:** Basic identification data (such as name and email).
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 164): `'Basic identification data (such as name and email).',`

## wellness_activity_sleep_and_physiologica
**Text:** Wellness, activity, sleep, and physiological data received from connected wearable devices.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 165): `'Wellness, activity, sleep, and physiological data received from connected wearable devices.',`

## application_usage_data
**Text:** Application usage data.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 166): `'Application usage data.',`

## processing_parties
**Text:** Processing & Parties
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 169): `_H2('Processing & Parties'),`

## i_understand_that
**Text:** I understand that:
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 171): `_P('I understand that:'),`

## afia_acts_as_the_data_controller
**Text:** Afia acts as the Data Controller.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 174): `'Afia acts as the Data Controller.',`

## data_is_processed_through_approved_techn
**Text:** Data is processed through approved technical systems and trusted service providers acting on behalf of Afia and strictly under its instructions.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 175): `'Data is processed through approved technical systems and trusted service providers acting on behalf of Afia and strictly under its instructions.',`

## data_processing_and_transfer_are_limited
**Text:** Data processing and transfer are limited to what is necessary to deliver Afia services.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 176): `'Data processing and transfer are limited to what is necessary to deliver Afia services.',`

## storage_location
**Text:** Storage & Location
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 179): `_H2('Storage & Location'),`

## purpose_limitation
**Text:** Purpose Limitation
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 185): `_H2('Purpose Limitation'),`

## my_data_is_used_strictly_for
**Text:** My data is used strictly for:
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 187): `_P('My data is used strictly for:'),`

## delivering_and_improving_afia_services
**Text:** Delivering and improving Afia services.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 190): `'Delivering and improving Afia services.',`

## analyzing_my_general_wellness_status_wit
**Text:** Analyzing my general wellness status within a non-diagnostic preventive scope.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 191): `'Analyzing my general wellness status within a non-diagnostic preventive scope.',`

## enhancing_user_experience_and_platform_d
**Text:** Enhancing user experience and platform development.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 192): `'Enhancing user experience and platform development.',`

## my_data_will_not_be_used_for_any_other_p
**Text:** My data will not be used for any other purposes.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 196): `'My data will not be used for any other purposes.',`

## data_subject_rights
**Text:** Data Subject Rights
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 199): `_H2('Data Subject Rights'),`

## i_acknowledge_my_rights_under_pdpl_inclu
**Text:** I acknowledge my rights under PDPL, including:
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 201): `_P('I acknowledge my rights under PDPL, including:'),`

## the_right_to_access_my_personal_data
**Text:** The right to access my personal data.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 204): `'The right to access my personal data.',`

## the_right_to_request_correction_or_updat
**Text:** The right to request correction or updating.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 205): `'The right to request correction or updating.',`

## the_right_to_request_deletion_or_destruc
**Text:** The right to request deletion or destruction when the legal purpose ceases.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 206): `'The right to request deletion or destruction when the legal purpose ceases.',`

## the_right_to_withdraw_my_consent_noting_
**Text:** The right to withdraw my consent, noting that this may affect access to Afia services.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 207): `'The right to withdraw my consent, noting that this may affect access to Afia services.',`

## compliance_marketing
**Text:** Compliance & Marketing
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 210): `_H2('Compliance & Marketing'),`

## afia_confirms_its_full_compliance_with_a
**Text:** Afia confirms its full compliance with all regulations issued by the National Data Management Office, including the Personal Data Protection Law.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 213): `'Afia confirms its full compliance with all regulations issued by the National Data Management Office, including the Personal Data Protection Law.',`

## afia_also_confirms_that_no_personal_or_c
**Text:** Afia also confirms that no personal or contact data will be used for marketing or promotional purposes.
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 217): `'Afia also confirms that no personal or contact data will be used for marketing or promotional purposes.',`

## agree
**Text:** Agree
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 249): `'Agree',`
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 86): `text: 'Agree',`

## i_consent_to_processing_my_personal_data
**Text:** I consent to processing my personal data
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 498): `'I consent to processing my personal data',`

## view_agreement
**Text:** View Agreement
**Occurrences:**
- lib/features/auth/view/signup_screen.dart (line 529): `'View Agreement',`

## appstrings_and_tr
**Text:**  ${AppStrings.and.tr()} 
**Occurrences:**
- lib/features/auth/view/widgets/terms_checkbox_widget.dart (line 46): `TextSpan(text: ' ${AppStrings.and.tr()} '),`

## pending_email
**Text:** pending_email
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 15): `static const String _pendingEmailKey      = 'pending_email';`

## pending_password
**Text:** pending_password
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 16): `static const String _pendingPasswordKey   = 'pending_password';`

## last_route
**Text:** last_route
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 17): `static const String _lastRouteKey         = 'last_route';`

## saved_refresh_token
**Text:** saved_refresh_token
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 18): `static const String _savedRefreshTokenKey = 'saved_refresh_token';`
- lib/features/auth/viewmodel/biometric_provider.dart (line 11): `static const _keySavedRefresh = 'saved_refresh_token';`

## saved_email
**Text:** saved_email
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 19): `static const String _savedEmailKey        = 'saved_email';`
- lib/features/auth/viewmodel/biometric_provider.dart (line 9): `static const _keySavedEmail   = 'saved_email';`

## saved_access_token
**Text:** saved_access_token
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 20): `static const String _savedAccessTokenKey  = 'saved_access_token';`
- lib/features/auth/viewmodel/biometric_provider.dart (line 10): `static const _keySavedAccess  = 'saved_access_token';`

## saved_auth_provider
**Text:** saved_auth_provider
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 21): `static const String _savedProviderKey     = 'saved_auth_provider';`

## auth_event_event_user_session_user_email
**Text:** Auth event: $event, user=${session?.user.email}
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 70): `debugPrint('Auth event: $event, user=${session?.user.email}');`

## accesstoken_length_session_accesstoken_l
**Text:**   accessToken length: ${session.accessToken.length}
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 72): `debugPrint('  accessToken length: ${session.accessToken.length}');`

## refreshtoken_length_session_refreshtoken
**Text:**   refreshToken length: ${session.refreshToken?.length ?? 
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 73): `debugPrint('  refreshToken length: ${session.refreshToken?.length ?? 'null'}');`

## apple
**Text:** apple
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 110): `if (p == 'apple')  return AuthProviderType.apple;`
- lib/features/auth/viewmodel/auth_provider.dart (line 116): `if (providers.contains('apple'))  return AuthProviderType.apple;`

## providers
**Text:** providers
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 113): `final providers = user.appMetadata['providers'] as List<dynamic>?;`

## saved_email_refreshtoken_length_rt_lengt
**Text:** âœ… Saved email refreshToken, length: ${rt.length}
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 144): `if (kDebugMode) debugPrint('âœ… Saved email refreshToken, length: ${rt.length}');`

## saved_oauth_accesstoken_provider_name_le
**Text:** âœ… Saved OAuth accessToken (${provider.name}), length: ${at.length}
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 149): `if (kDebugMode) debugPrint('âœ… Saved OAuth accessToken (${provider.name}), length: ${at.length}');`

## error_saving_session_tokens_e
**Text:** Error saving session tokens: $e
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 152): `if (kDebugMode) debugPrint('Error saving session tokens: $e');`

## getbiometrictoken_start
**Text:** === getBiometricToken START ===
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 166): `if (kDebugMode) debugPrint('=== getBiometricToken START ===');`

## current_session_at_len_at_length_rt_len_
**Text:** Current session: at.len=${at.length}, rt.len=${rt?.length}
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 173): `if (kDebugMode) debugPrint('Current session: at.len=${at.length}, rt.len=${rt?.length}');`

## using_real_refreshtoken_from_session
**Text:** âœ… Using real refreshToken from session
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 177): `if (kDebugMode) debugPrint('âœ… Using real refreshToken from session');`

## using_accesstoken_from_session_oauth
**Text:** âœ… Using accessToken from session (OAuth)
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 184): `if (kDebugMode) debugPrint('âœ… Using accessToken from session (OAuth)');`

## using_stored_token_length_stored_length
**Text:** âœ… Using stored token, length: ${stored.length}
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 192): `if (kDebugMode) debugPrint('âœ… Using stored token, length: ${stored.length}');`

## force_refresh_failed_e
**Text:** Force refresh failed: $e
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 213): `if (kDebugMode) debugPrint('Force refresh failed: $e');`

## getbiometrictoken_failed
**Text:** âŒ getBiometricToken failed
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 216): `if (kDebugMode) debugPrint('âŒ getBiometricToken failed');`

## restoresessionfrombiometric_start
**Text:** === restoreSessionFromBiometric START ===
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 230): `if (kDebugMode) debugPrint('=== restoreSessionFromBiometric START ===');`

## stored_email_email
**Text:** Stored email:    $email
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 238): `debugPrint('Stored email:    $email');`

## stored_provider_providerstring
**Text:** Stored provider: $providerString
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 239): `debugPrint('Stored provider: $providerString');`

## stored_rt_len_storedtoken_length
**Text:** Stored RT len:   ${storedToken?.length ?? 
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 240): `debugPrint('Stored RT len:   ${storedToken?.length ?? 'null'}');`

## stored_at_len_storedaccess_length
**Text:** Stored AT len:   ${storedAccess?.length ?? 
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 241): `debugPrint('Stored AT len:   ${storedAccess?.length ?? 'null'}');`

## no_valid_stored_token
**Text:** âŒ No valid stored token
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 245): `if (kDebugMode) debugPrint('âŒ No valid stored token');`

## session_still_alive_in_memory
**Text:** âœ… Session still alive in memory
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 261): `if (kDebugMode) debugPrint('âœ… Session still alive in memory');`

## email_user_restoring_with_refreshtoken
**Text:** Email user â†’ restoring with refreshToken
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 269): `if (kDebugMode) debugPrint('Email user â†’ restoring with refreshToken');`

## oauth_user_trying_setsession_with_jwt
**Text:** OAuth user â†’ trying setSession with JWTâ€¦
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 278): `if (kDebugMode) debugPrint('OAuth user â†’ trying setSession with JWTâ€¦');`

## restoresessionfrombiometric_error_e
**Text:** restoreSessionFromBiometric error: $e
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 285): `if (kDebugMode) debugPrint('restoreSessionFromBiometric error: $e');`

## restoring_with_refreshtoken
**Text:** Restoring with refreshTokenâ€¦
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 292): `if (kDebugMode) debugPrint('Restoring with refreshTokenâ€¦');`

## restored_session_for_user_email
**Text:** âœ… Restored session for ${user.email}
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 299): `if (kDebugMode) debugPrint('âœ… Restored session for ${user.email}');`

## refreshtoken_restore_failed_e
**Text:** refreshToken restore failed: $e
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 307): `if (kDebugMode) debugPrint('refreshToken restore failed: $e');`

## oauth_trying_setsession_with_jwt
**Text:** OAuth â†’ trying setSession with JWTâ€¦
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 316): `if (kDebugMode) debugPrint('OAuth â†’ trying setSession with JWTâ€¦');`

## restored_oauth_session_for_user_email
**Text:** âœ… Restored OAuth session for ${user.email}
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 329): `if (kDebugMode) debugPrint('âœ… Restored OAuth session for ${user.email}');`

## jwt_setsession_failed_likely_expired_e
**Text:** JWT setSession failed (likely expired): $e
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 337): `if (kDebugMode) debugPrint('JWT setSession failed (likely expired): $e');`

## jwt_expired_ui_should_trigger_fresh_oaut
**Text:** âš ï¸ JWT expired â†’ UI should trigger fresh OAuth
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 340): `if (kDebugMode) debugPrint('âš ï¸ JWT expired â†’ UI should trigger fresh OAuth');`

## picture
**Text:** picture
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 370): `user.userMetadata?['picture'],`
- lib/features/dashboard/view/widgets/top_bar.dart (line 93): `user?.userMetadata?["picture"];`
- lib/features/dashboard/view/menu_drawer_screen.dart (line 39): `final avatar = user?.userMetadata?['avatar_url'] ?? user?.userMetadata?['picture'];`
- lib/features/profile/view/profile_screen.dart (line 72): `user?.userMetadata?['picture']?.toString();`
- lib/features/profile/view/profile_screen.dart (line 102): `user?.userMetadata?['picture']?.toString();`

## failed_initial_upsert_profile_preserving
**Text:** Failed initial upsert profile (preserving existing ids): $e
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 423): `if (kDebugMode) debugPrint('Failed initial upsert profile (preserving existing ids): $e');`

## session_sync_failed_e
**Text:** Session sync failed: $e
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 463): `if (kDebugMode) debugPrint('Session sync failed: $e');`

## user_agreements
**Text:** user_agreements
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 516): `await SupabaseService.client.from('user_agreements').insert({`
- lib/features/dashboard/view/relatives_screen.dart (line 911): `.from('user_agreements')`
- lib/features/notifications/viewmodel/notification_provider.dart (line 189): `.from('user_agreements')`
- lib/features/notifications/viewmodel/notification_provider.dart (line 301): `.from('user_agreements')`

## agreement_type
**Text:** agreement_type
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 518): `'agreement_type': 'terms_and_conditions',`
- lib/features/dashboard/view/relatives_screen.dart (line 914): `'agreement_type':`

## terms_and_conditions
**Text:** terms_and_conditions
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 518): `'agreement_type': 'terms_and_conditions',`

## accepted
**Text:** accepted
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 519): `'accepted': true,`
- lib/features/dashboard/view/relatives_screen.dart (line 916): `'accepted': false,`
- lib/features/notifications/viewmodel/notification_provider.dart (line 190): `.update({'accepted': true, 'accepted_at': DateTime.now().toIso8601String()})`
- lib/features/notifications/viewmodel/notification_provider.dart (line 302): `.update({'accepted': false})`

## accepted_at
**Text:** accepted_at
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 520): `'accepted_at': DateTime.now().toIso8601String(),`
- lib/features/notifications/viewmodel/notification_provider.dart (line 190): `.update({'accepted': true, 'accepted_at': DateTime.now().toIso8601String()})`

## email_not_confirmed
**Text:** email not confirmed
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 564): `if (msg.contains('email not confirmed') || msg.contains('not confirmed')) {`

## not_confirmed
**Text:** not confirmed
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 564): `if (msg.contains('email not confirmed') || msg.contains('not confirmed')) {`

## invalid_login_credentials
**Text:** invalid login credentials
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 566): `} else if (msg.contains('invalid login credentials')) {`

## prompt
**Text:** prompt
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 614): `'prompt':      'select_account',`

## select_account
**Text:** select_account
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 614): `'prompt':      'select_account',`

## access_type
**Text:** access_type
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 615): `'access_type': 'offline',`

## offline
**Text:** offline
**Occurrences:**
- lib/features/auth/viewmodel/auth_provider.dart (line 615): `'access_type': 'offline',`

## biometricprovider_loaded_enabled_enabled
**Text:** BiometricProvider loaded: enabled=$_enabled, hasCredentials=$_hasStoredCredentials
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 36): `'BiometricProvider loaded: enabled=$_enabled, hasCredentials=$_hasStoredCredentials',`

## abcdefghijklmnopqrstuvwxyz0123456789
**Text:** abcdefghijklmnopqrstuvwxyz0123456789
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 50): `const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';`

## datetime_now_millisecondssinceepoch_rand
**Text:** ${DateTime.now().millisecondsSinceEpoch}-${_randomString(16)}
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 58): `final id = '${DateTime.now().millisecondsSinceEpoch}-${_randomString(16)}';`

## false
**Text:** false
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 82): `await _storage.write(key: _keyEnabled, value: value ? 'true' : 'false');`

## biometric_setenabled_called_but_user_is_
**Text:** BIOMETRIC: setEnabled called but user is null
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 86): `if (kDebugMode) debugPrint('BIOMETRIC: setEnabled called but user is null');`

## biometric_saved_to_db_enabled_value_devi
**Text:** BIOMETRIC: saved to DB enabled=$value deviceId=$deviceId
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 102): `debugPrint('BIOMETRIC: saved to DB enabled=$value deviceId=$deviceId');`

## biometric_failed_to_save_preference_to_d
**Text:** BIOMETRIC: Failed to save preference to DB: $e
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 105): `if (kDebugMode) debugPrint('BIOMETRIC: Failed to save preference to DB: $e');`

## saving_biometric_credentials
**Text:** === Saving biometric credentials ===
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 119): `debugPrint('=== Saving biometric credentials ===');`

## email_e
**Text:** Email: $e
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 120): `debugPrint('Email: $e');`

## refreshtoken_length_refreshtoken_length
**Text:** RefreshToken length: ${refreshToken?.length ?? 
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 121): `debugPrint('RefreshToken length: ${refreshToken?.length ?? 'null'}');`

## accesstoken_length_accesstoken_length
**Text:** AccessToken  length: ${accessToken?.length  ?? 
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 122): `debugPrint('AccessToken  length: ${accessToken?.length  ?? 'null'}');`

## using_real_refreshtoken
**Text:** Using real refreshToken
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 135): `if (kDebugMode) debugPrint('Using real refreshToken');`

## using_accesstoken_google_oauth
**Text:** Using accessToken (Google OAuth)
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 138): `if (kDebugMode) debugPrint('Using accessToken (Google OAuth)');`

## using_refreshtoken_as_fallback
**Text:** Using refreshToken as fallback
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 141): `if (kDebugMode) debugPrint('Using refreshToken as fallback');`

## no_valid_token_to_save
**Text:** âš ï¸ No valid token to save
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 145): `if (kDebugMode) debugPrint('âš ï¸ No valid token to save');`

## credentials_saved_token_length_tokentosa
**Text:** âœ… Credentials saved. Token length: ${tokenToSave.length}
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 159): `debugPrint('âœ… Credentials saved. Token length: ${tokenToSave.length}');`

## validating_stored_credentials
**Text:** Validating stored credentials:
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 205): `debugPrint('Validating stored credentials:');`

## email_email
**Text:**   - Email:    ${email ?? 
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 206): `debugPrint('  - Email:    ${email ?? 'null'}');`

## token_len_rt_length
**Text:**   - Token len: ${rt?.length ?? 
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 207): `debugPrint('  - Token len: ${rt?.length ?? 'null'}');`

## valid_isvalidtoken_rt
**Text:**   - Valid:    ${isValidToken(rt)}
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 208): `debugPrint('  - Valid:    ${isValidToken(rt)}');`

## hassavedcredentials_hasvalid_token_lengt
**Text:** hasSavedCredentials: $hasValid (token length: ${rt?.length ?? 
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 219): `'hasSavedCredentials: $hasValid (token length: ${rt?.length ?? 'null'})',`

## clearing_all_saved_credentials
**Text:** Clearing all saved credentials
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 226): `if (kDebugMode) debugPrint('Clearing all saved credentials');`

## storage_contents
**Text:** === Storage Contents ===
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 240): `debugPrint('=== Storage Contents ===');`

## email_e_1
**Text:** Email:              $e
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 241): `debugPrint('Email:              $e');`

## accesstoken_length_at_length
**Text:** AccessToken length: ${at?.length  ?? 
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 242): `debugPrint('AccessToken length: ${at?.length  ?? 'null'}');`

## refreshtoken_length_rt_length
**Text:** RefreshToken length:${rt?.length  ?? 
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 243): `debugPrint('RefreshToken length:${rt?.length  ?? 'null'}');`

## is_valid_isvalidtoken_rt
**Text:** Is Valid:           ${isValidToken(rt)}
**Occurrences:**
- lib/features/auth/viewmodel/biometric_provider.dart (line 244): `debugPrint('Is Valid:           ${isValidToken(rt)}');`

## selected_language
**Text:** selected_language
**Occurrences:**
- lib/features/auth/viewmodel/language_provider.dart (line 15): `_selectedLanguage = prefs.getString('selected_language') ?? 'en';`
- lib/features/auth/viewmodel/language_provider.dart (line 22): `await prefs.setString('selected_language', languageCode);`

## coming_soon
**Text:** Coming soon...
**Occurrences:**
- lib/features/dashboard/view/exercise_screen.dart (line 38): `'Coming soon...',`

## preview
**Text:** Preview
**Occurrences:**
- lib/features/dashboard/view/exercise_screen.dart (line 51): `barrierLabel: 'Preview',`

## tap_to_preview
**Text:** Tap to preview
**Occurrences:**
- lib/features/dashboard/view/exercise_screen.dart (line 66): `'Tap to preview',`

## dart_ui
**Text:** dart:ui
**Occurrences:**
- lib/features/dashboard/view/widgets/exercise_preview.dart (line 2): `import 'dart:ui';`
- lib/features/dashboard/view/relatives_screen.dart (line 1): `import 'dart:ui';`

## be_well
**Text:** Be Well
**Occurrences:**
- lib/features/dashboard/view/widgets/exercise_preview.dart (line 151): `"Be Well",`

## your_wellness_companion
**Text:** Your wellness companion
**Occurrences:**
- lib/features/dashboard/view/widgets/exercise_preview.dart (line 160): `"Your wellness companion",`

## coming_soon_1
**Text:** Coming Soon
**Occurrences:**
- lib/features/dashboard/view/widgets/exercise_preview.dart (line 169): `"Coming Soon",`
- lib/features/dashboard/view/widgets/coming_soon_floating_pill.dart (line 34): `'Coming Soon',`

## label
**Text:** label
**Occurrences:**
- lib/features/dashboard/model/activity_metric.dart (line 30): `label: json['label'] ?? '',`
- lib/features/dashboard/model/activity_metric.dart (line 39): `'label': label,`

## icontype
**Text:** iconType
**Occurrences:**
- lib/features/dashboard/model/activity_metric.dart (line 33): `iconType: json['iconType'] ?? '',`
- lib/features/dashboard/model/activity_metric.dart (line 42): `'iconType': iconType,`

## needs_attention
**Text:** needs_attention
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 14): `case 'needs_attention':`

## needs_attention_1
**Text:** needs attention
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 15): `case 'needs attention':`

## critical
**Text:** critical
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 18): `case 'critical':`
- lib/features/dashboard/view/relatives_screen.dart (line 158): `if (s == 'warning' || s == 'critical') return AppStrings.attention.tr();`

## needs_attention_2
**Text:** Needs Attention
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 30): `return 'Needs Attention';`

## critical_1
**Text:** Critical
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 32): `return 'Critical';`

## unknown_1
**Text:** Unknown
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 34): `return 'Unknown';`
- lib/features/dashboard/view/relatives_screen.dart (line 436): `final name = (member['member_name'] ?? 'Unknown').toString();`
- lib/features/profile/view/profile_screen.dart (line 158): `String memberSince = 'Unknown';`

## parts_0_0_parts_1_0
**Text:** ${parts[0][0]}${parts[1][0]}
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 53): `return '${parts[0][0]}${parts[1][0]}'.toUpperCase();`
- lib/features/dashboard/view/relatives_screen.dart (line 127): `if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();`

## father
**Text:** father
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 60): `case 'father':`

## father_1
**Text:** Father
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 61): `return 'Father';`
- lib/features/dashboard/view/relatives_screen.dart (line 746): `value: "Father",`
- lib/features/dashboard/view/relatives_screen.dart (line 747): `child: Text("Father"),`

## son
**Text:** son
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 68): `case 'son':`

## son_1
**Text:** Son
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 69): `return 'Son';`

## daughter
**Text:** daughter
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 70): `case 'daughter':`

## daughter_1
**Text:** Daughter
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 71): `return 'Daughter';`

## grandfather
**Text:** grandfather
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 72): `case 'grandfather':`

## grandpa
**Text:** Grandpa
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 73): `return 'Grandpa';`

## grandmother
**Text:** grandmother
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 74): `case 'grandmother':`

## grandma
**Text:** Grandma
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 75): `return 'Grandma';`

## member_name
**Text:** member_name
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 96): `final name = (json['member_name'] ?? json[AppStrings.fullName.tr()] ?? json['name'] ?? '').toString();`
- lib/features/dashboard/model/family_member.dart (line 149): `'member_name': name,`
- lib/features/dashboard/view/relatives_screen.dart (line 436): `final name = (member['member_name'] ?? 'Unknown').toString();`
- lib/features/dashboard/view/relatives_screen.dart (line 843): `'member_name': afia,`
- lib/features/dashboard/view/relatives_screen.dart (line 899): `_members[idx]['member_name'] = fullName;`
- lib/features/notifications/viewmodel/notification_provider.dart (line 236): `'member_name': requesterName ?? 'Relative',`
- lib/features/notifications/viewmodel/notification_provider.dart (line 249): `'member_name': requesterName ?? 'Relative',`

## name
**Text:** name
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 96): `final name = (json['member_name'] ?? json[AppStrings.fullName.tr()] ?? json['name'] ?? '').toString();`
- lib/features/dashboard/view/relatives_screen.dart (line 888): `final fullName = target[AppStrings.fullName.tr()] ?? target['name'] ?? target['display_name'] ?? afia;`
- lib/features/notifications/viewmodel/notification_provider.dart (line 214): `? (requesterProfile[AppStrings.fullName.tr()] ?? requesterProfile['name'] ?? requesterProfile['display_name'] ?? notif.data?['requesterName'])`

## avatarurl
**Text:** avatarUrl
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 102): `json['avatarUrl'] ??`
- lib/features/dashboard/view/relatives_screen.dart (line 100): `final av = m['avatar_url'] ?? m['avatarUrl'] ?? m['profile_image'] ?? m['photo_url'];`
- lib/features/dashboard/view/relatives_screen.dart (line 887): `final avatarUrl = target['avatar_url'] ?? target['avatarUrl'] ?? target['profile_image'] ?? target['photo_url'];`
- lib/features/dashboard/view/relatives_screen.dart (line 934): `requesterAvatar = myProfile?['avatar_url'] ?? myProfile?['avatarUrl'] ?? myProfile?['photo_url'] ?? myProfile?['profile_image'];`
- lib/features/notifications/viewmodel/notification_provider.dart (line 220): `final keys = ['avatar_url', 'avatarUrl', 'profile_image', 'photo_url', 'avatar', 'avatar_path', 'image_url'];`

## profile_image
**Text:** profile_image
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 103): `json['profile_image'] ??`
- lib/features/dashboard/view/relatives_screen.dart (line 100): `final av = m['avatar_url'] ?? m['avatarUrl'] ?? m['profile_image'] ?? m['photo_url'];`
- lib/features/dashboard/view/relatives_screen.dart (line 887): `final avatarUrl = target['avatar_url'] ?? target['avatarUrl'] ?? target['profile_image'] ?? target['photo_url'];`
- lib/features/dashboard/view/relatives_screen.dart (line 934): `requesterAvatar = myProfile?['avatar_url'] ?? myProfile?['avatarUrl'] ?? myProfile?['photo_url'] ?? myProfile?['profile_image'];`
- lib/features/notifications/viewmodel/notification_provider.dart (line 220): `final keys = ['avatar_url', 'avatarUrl', 'profile_image', 'photo_url', 'avatar', 'avatar_path', 'image_url'];`

## photo_url
**Text:** photo_url
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 104): `json['photo_url'])`
- lib/features/dashboard/view/relatives_screen.dart (line 100): `final av = m['avatar_url'] ?? m['avatarUrl'] ?? m['profile_image'] ?? m['photo_url'];`
- lib/features/dashboard/view/relatives_screen.dart (line 887): `final avatarUrl = target['avatar_url'] ?? target['avatarUrl'] ?? target['profile_image'] ?? target['photo_url'];`
- lib/features/dashboard/view/relatives_screen.dart (line 934): `requesterAvatar = myProfile?['avatar_url'] ?? myProfile?['avatarUrl'] ?? myProfile?['photo_url'] ?? myProfile?['profile_image'];`
- lib/features/notifications/viewmodel/notification_provider.dart (line 220): `final keys = ['avatar_url', 'avatarUrl', 'profile_image', 'photo_url', 'avatar', 'avatar_path', 'image_url'];`

## is_active
**Text:** is_active
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 107): `final isActive = (json['is_active'] ?? json['isActive'] ?? false) == true;`
- lib/features/dashboard/model/family_member.dart (line 152): `'is_active': isActive,`
- lib/features/dashboard/view/relatives_screen.dart (line 90): `.eq('is_active', true)`
- lib/features/dashboard/view/relatives_screen.dart (line 846): `'is_active': true,`
- lib/features/dashboard/viewmodel/home_provider.dart (line 162): `.eq('is_active', true)`
- lib/features/notifications/viewmodel/notification_provider.dart (line 240): `'is_active': true,`
- lib/features/notifications/viewmodel/notification_provider.dart (line 252): `'is_active': true,`

## isactive
**Text:** isActive
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 107): `final isActive = (json['is_active'] ?? json['isActive'] ?? false) == true;`

## last_active
**Text:** last_active
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 110): `(json['updated_at'] ?? json['last_active'] ?? json['lastActive'])?.toString();`
- lib/features/dashboard/model/family_member.dart (line 153): `'last_active': lastActive,`

## lastactive
**Text:** lastActive
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 110): `(json['updated_at'] ?? json['last_active'] ?? json['lastActive'])?.toString();`

## health_status
**Text:** health_status
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 127): `final raw = json['status'] ?? json['health_status'] ?? json['healthStatus'];`
- lib/features/dashboard/view/relatives_screen.dart (line 157): `final s = (member['health_status'] ?? AppStrings.stable.tr()).toString();`
- lib/features/dashboard/view/relatives_screen.dart (line 845): `'health_status': 'pending',`
- lib/features/notifications/viewmodel/notification_provider.dart (line 239): `'health_status': AppStrings.stable.tr(),`
- lib/features/notifications/viewmodel/notification_provider.dart (line 251): `'health_status': AppStrings.stable.tr(),`

## healthstatus
**Text:** healthStatus
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 127): `final raw = json['status'] ?? json['health_status'] ?? json['healthStatus'];`

## familymember_id_id_name_name_avatarurl_a
**Text:** FamilyMember(id=$id, name=$name, avatarUrl=$avatarUrl, status=$status)
**Occurrences:**
- lib/features/dashboard/model/family_member.dart (line 183): `return 'FamilyMember(id=$id, name=$name, avatarUrl=$avatarUrl, status=$status)';`

## sahha_db_tables_missing_provider_missing
**Text:** Sahha DB tables missing: ${provider.missingSahhaTables.join(
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 89): `'Sahha DB tables missing: ${provider.missingSahhaTables.join(', ')}. '`

## run_database_schema_sql_in_supabase_sql_
**Text:** Run database_schema.sql in Supabase SQL editor.
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 90): `'Run database_schema.sql in Supabase SQL editor.',`

## sql_copied_paste_into_supabase_sql_edito
**Text:** SQL copied â€” paste into Supabase SQL editor
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 118): `'SQL copied â€” paste into Supabase SQL editor',`

## copy_sql
**Text:** Copy SQL
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 125): `'Copy SQL',`

## missing_provider_missingsahhatables_join
**Text:** Missing: ${provider.missingSahhaTables.join(
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 133): `? 'Missing: ${provider.missingSahhaTables.join(', ')}'`

## all_sahha_tables_present
**Text:** All Sahha tables present âœ“
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 134): `: 'All Sahha tables present âœ“';`

## verify
**Text:** Verify
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 144): `'Verify',`

## dismiss
**Text:** Dismiss
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 152): `'Dismiss',`

## fetching_health_data
**Text:** Fetching health data...
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 195): `'Fetching health data...',`

## please_sign_in_first
**Text:** Please sign in first.
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 212): `const SnackBar(content: Text('Please sign in first.')),`
- lib/features/dashboard/view/menu_drawer_screen.dart (line 153): `_showSnack(context, 'Please sign in first.', AppColors.error);`

## dt_year_tostring_padleft_4
**Text:** ${dt.year.toString().padLeft(4, 
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 222): `'${dt.year.toString().padLeft(4, '0')}-'`

## dt_month_tostring_padleft_2
**Text:** ${dt.month.toString().padLeft(2, 
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 223): `'${dt.month.toString().padLeft(2, '0')}-'`

## dt_day_tostring_padleft_2
**Text:** ${dt.day.toString().padLeft(2, 
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 224): `'${dt.day.toString().padLeft(2, '0')}';`

## health_data_fetched_and_loaded
**Text:** Health data fetched and loaded âœ“
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 236): `content: Text('Health data fetched and loaded âœ“'),`

## failed_to_fetch_data_msg
**Text:** Failed to fetch data: $msg
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 243): `String userMsg = 'Failed to fetch data: $msg';`

## token_expired
**Text:** Token expired
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 245): `msg.contains('Token expired')) {`

## sahha_token_expired_update_sahhaservice_
**Text:** Sahha token expired. Update SahhaService.authorizationHeader.
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 247): `'Sahha token expired. Update SahhaService.authorizationHeader.';`

## missing_database_table
**Text:** Missing database table
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 248): `} else if (msg.contains('Missing database table')) {`

## sahha_tables_missing_run_database_schema
**Text:** Sahha tables missing â€” run database_schema.sql in Supabase.
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 250): `'Sahha tables missing â€” run database_schema.sql in Supabase.';`

## profile_tab
**Text:** profile_tab
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 301): `key: ValueKey('profile_tab'),`

## exercise_tab
**Text:** exercise_tab
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 305): `return const ExerciseScreen(key: ValueKey('exercise_tab'));`

## home_tab_provider_dataversion
**Text:** home_tab_${provider.dataVersion}
**Occurrences:**
- lib/features/dashboard/view/home_screen.dart (line 314): `key: ValueKey('home_tab_${provider.dataVersion}'),`

## family_members
**Text:** family_members
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 85): `.from('family_members')`
- lib/features/dashboard/view/relatives_screen.dart (line 1207): `.from('family_members')`
- lib/features/dashboard/viewmodel/home_provider.dart (line 159): `.from('family_members')`
- lib/features/notifications/viewmodel/notification_provider.dart (line 234): `final insertRes = await SupabaseService.client.from('family_members').insert({`
- lib/features/notifications/viewmodel/notification_provider.dart (line 247): `await SupabaseService.client.from('family_members').insert({`

## avatar_resolve_failed_e
**Text:** Avatar resolve failed: $e
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 106): `if (kDebugMode) debugPrint('Avatar resolve failed: $e');`

## load_error_e
**Text:** Load error: $e
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 113): `debugPrint('Load error: $e');`

## trimmed_substring_0_1
**Text:** ${trimmed.substring(0, 1)}..
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 135): `return '${trimmed.substring(0, 1)}..';`

## now
**Text:** now
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 144): `if (diff.inMinutes < 1) return "now";`

## diff_inminutes_m_ago
**Text:** ${diff.inMinutes}m ago
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 145): `if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";`

## diff_inhours_h_ago
**Text:** ${diff.inHours}h ago
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 146): `if (diff.inHours < 24) return "${diff.inHours}h ago";`

## diff_indays_d_ago
**Text:** ${diff.inDays}d ago
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 147): `return "${diff.inDays}d ago";`

## warning
**Text:** warning
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 158): `if (s == 'warning' || s == 'critical') return AppStrings.attention.tr();`

## need_attention
**Text:** NEED ATTENTION
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 211): `title: 'NEED ATTENTION',`

## no_relatives_linked_yet
**Text:** No relatives linked yet
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 278): `"No relatives linked yet",`

## link_new_relative
**Text:** Link new relative
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 287): `"Tap 'Link new relative' to connect\nwith family members",`
- lib/features/dashboard/view/relatives_screen.dart (line 414): `"Link new relative",`

## family
**Text:** Family
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 437): `final relationship = (member[AppStrings.relationship.tr()] ?? 'Family').toString();`

## relationship
**Text:**   ($relationship)
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 516): `text: "  ($relationship)",`

## disconnect
**Text:** Disconnect
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 563): `"Disconnect",`
- lib/features/dashboard/view/relatives_screen.dart (line 1227): `"Disconnect",`

## add_relative
**Text:** Add Relative
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 628): `"Add Relative",`

## afia_id
**Text:** Afia ID
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 654): `"Afia ID",`
- lib/features/profile/view/profile_screen.dart (line 135): `return 'Afia ID';`
- lib/features/profile/view/widgets/account_information_card.dart (line 70): `"Afia ID",`

## enter_afia_id_e_g_8829_102
**Text:** Enter Afia ID (e.g., 8829-102)
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 679): `hintText: "Enter Afia ID (e.g., 8829-102)",`

## ask_your_relative_for_their_unique_afia_
**Text:** Ask your relative for their unique Afia ID
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 697): `"Ask your relative for their unique Afia ID",`

## select_relationship
**Text:** Select relationship
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 733): `"Select relationship",`

## spouse
**Text:** Spouse
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 758): `value: "Spouse",`
- lib/features/dashboard/view/relatives_screen.dart (line 759): `child: Text("Spouse"),`

## child
**Text:** Child
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 762): `value: "Child",`
- lib/features/dashboard/view/relatives_screen.dart (line 763): `child: Text("Child"),`

## other
**Text:** Other
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 766): `value: "Other",`
- lib/features/dashboard/view/relatives_screen.dart (line 767): `child: Text("Other"),`
- lib/features/notifications/viewmodel/notification_provider.dart (line 184): `final relationship = notif.data?[AppStrings.relationship.tr()]?.toString() ?? 'Other';`

## note_your_relative_will_receive_a_notifi
**Text:** Note: Your relative will receive a notification to accept or decline your request to view their health data.
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 787): `"Note: Your relative will receive a notification to accept or decline your request to view their health data.",`

## send_request
**Text:** Send Request
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 825): `text: "Send Request",`

## temp_datetime_now_millisecondssinceepoch
**Text:** temp_${DateTime.now().millisecondsSinceEpoch}
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 839): `'temp_${DateTime.now().millisecondsSinceEpoch}';`

## pending
**Text:** pending
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 845): `'health_status': 'pending',`

## user_with_that_afia_id_not_found
**Text:** User with that Afia ID not found
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 879): `'User with that Afia ID not found',`

## display_name
**Text:** display_name
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 888): `final fullName = target[AppStrings.fullName.tr()] ?? target['name'] ?? target['display_name'] ?? afia;`
- lib/features/notifications/viewmodel/notification_provider.dart (line 214): `? (requesterProfile[AppStrings.fullName.tr()] ?? requesterProfile['name'] ?? requesterProfile['display_name'] ?? notif.data?['requesterName'])`

## failed_to_resolve_optimistic_avatar_e
**Text:** Failed to resolve optimistic avatar: $e
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 893): `if (kDebugMode) debugPrint('Failed to resolve optimistic avatar: $e');`

## someone
**Text:** Someone
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 928): `'Someone';`

## failed_to_resolve_requester_avatar_e
**Text:** Failed to resolve requester avatar: $e
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 938): `if (kDebugMode) debugPrint('Failed to resolve requester avatar: $e');`

## requestername_appstrings_wantstomonitorh
**Text:** $requesterName ${AppStrings.wantsToMonitorHealth}
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 960): `'$requesterName ${AppStrings.wantsToMonitorHealth}',`

## agreementid
**Text:** agreementId
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 967): `'agreementId':`
- lib/features/notifications/viewmodel/notification_provider.dart (line 173): `final idx = _notifications.indexWhere((n) => n.data?['agreementId'] == requestId || n.data?['requestId'] == requestId || n.id == requestId);`
- lib/features/notifications/viewmodel/notification_provider.dart (line 182): `final agreementId = notif.data?['agreementId']?.toString();`
- lib/features/notifications/viewmodel/notification_provider.dart (line 294): `final idx = _notifications.indexWhere((n) => n.data?['agreementId'] == requestId || n.data?['requestId'] == requestId || n.id == requestId);`
- lib/features/notifications/viewmodel/notification_provider.dart (line 297): `final agreementId = _notifications[idx].data?['agreementId']?.toString();`

## requestid
**Text:** requestId
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 971): `'requestId': notifId,`
- lib/features/notifications/viewmodel/notification_provider.dart (line 94): `'requestId': 'req_001',`
- lib/features/notifications/viewmodel/notification_provider.dart (line 148): `id: notification.data?['requestId'] ?? '',`
- lib/features/notifications/viewmodel/notification_provider.dart (line 173): `final idx = _notifications.indexWhere((n) => n.data?['agreementId'] == requestId || n.data?['requestId'] == requestId || n.id == requestId);`
- lib/features/notifications/viewmodel/notification_provider.dart (line 279): `payload: {'requestId': requestId?.toString() ?? notif.id},`
- lib/features/notifications/viewmodel/notification_provider.dart (line 294): `final idx = _notifications.indexWhere((n) => n.data?['agreementId'] == requestId || n.data?['requestId'] == requestId || n.id == requestId);`

## requesterid
**Text:** requesterId
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 972): `'requesterId': user.id,`
- lib/features/notifications/viewmodel/notification_provider.dart (line 183): `final requesterId = notif.data?['requesterId']?.toString();`

## requesteravatar
**Text:** requesterAvatar
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 973): `'requesterAvatar': requesterAvatar,`
- lib/features/notifications/viewmodel/notification_provider.dart (line 230): `requesterAvatar ??= notif.data?['requesterAvatar'] ?? notif.data?['avatar_url']?.toString();`

## requestername
**Text:** requesterName
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 974): `'requesterName': requesterName,`
- lib/features/notifications/viewmodel/notification_provider.dart (line 95): `'requesterName': 'Sarah',`
- lib/features/notifications/viewmodel/notification_provider.dart (line 149): `requesterName: notification.data?['requesterName'] ?? '',`
- lib/features/notifications/viewmodel/notification_provider.dart (line 214): `? (requesterProfile[AppStrings.fullName.tr()] ?? requesterProfile['name'] ?? requesterProfile['display_name'] ?? notif.data?['requesterName'])`
- lib/features/notifications/viewmodel/notification_provider.dart (line 215): `: notif.data?['requesterName'];`

## requesterafiaid
**Text:** requesterAfiaId
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 975): `'requesterAfiaId': requesterAfia,`
- lib/features/notifications/viewmodel/notification_provider.dart (line 96): `'requesterAfiaId': '8829-105',`
- lib/features/notifications/viewmodel/notification_provider.dart (line 150): `requesterAfiaId: notification.data?['requesterAfiaId'] ?? '',`

## request_sent
**Text:** Request sent
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 987): `content: Text('Request sent'),`

## request_failed_e
**Text:** Request failed: $e
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 993): `debugPrint('Request failed: $e');`

## failed_to_send_request_e
**Text:** Failed to send request: $e
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 1007): `'Failed to send request: $e',`

## disconnect_relative
**Text:** Disconnect Relative
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 1146): `"Disconnect Relative",`

## name_1
**Text:** $name
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 1155): `'Are you sure you want to disconnect "$name"? This action cannot be undone.',`

## are_you_sure_you_want_to_disconnect_name
**Text:** Are you sure you want to disconnect "$name"? This action cannot be undone.
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 1155): `'Are you sure you want to disconnect "$name"? This action cannot be undone.',`

## failed_to_disconnect_e
**Text:** Failed to disconnect: $e
**Occurrences:**
- lib/features/dashboard/view/relatives_screen.dart (line 1220): `content: Text('Failed to disconnect: $e'),`

## parts_main_suffixunit
**Text:** ${parts.main} $suffixUnit
**Occurrences:**
- lib/features/dashboard/view/widgets/activity_card.dart (line 151): `'${parts.main} $suffixUnit',`

## stablecount_appstrings_stable_tr
**Text:** $stableCount ${AppStrings.stable.tr()}
**Occurrences:**
- lib/features/dashboard/view/widgets/family_circle_section.dart (line 42): `LegendItem(color: AppColors.stableGreen, label: '$stableCount ${AppStrings.stable.tr()}'),`

## attentioncount_appstrings_attention_tr
**Text:** $attentionCount ${AppStrings.attention.tr()}
**Occurrences:**
- lib/features/dashboard/view/widgets/family_circle_section.dart (line 44): `LegendItem(color: AppColors.needsAttentionOrange, label: '$attentionCount ${AppStrings.attention.tr()}'),`

## provider_healthscore_toint
**Text:** ${provider.healthScore.toInt()}
**Occurrences:**
- lib/features/dashboard/view/widgets/health_score_card.dart (line 94): `text: '${provider.healthScore.toInt()}',`

## loading
**Text:** Loading...
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 47): `String _healthScoreLabel = 'Loading...';`

## wellnesschartdata_last_tostringasfixed_0
**Text:** ${_wellnessChartData.last.toStringAsFixed(0)}%
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 58): `return '${_wellnessChartData.last.toStringAsFixed(0)}%';`

## heart_rate
**Text:** Heart Rate
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 65): `ActivityMetric(label: 'Heart Rate', value: '--', unit: 'bpm', iconType: AppStrings.heartRate.tr()),`
- lib/features/dashboard/viewmodel/home_provider.dart (line 316): `if (label == 'Heart Rate') {`
- lib/features/dashboard/viewmodel/home_provider.dart (line 340): `updateMetric('Heart Rate', ['heart_rate_resting', 'heart_rate_sleep']);`

## bpm
**Text:** bpm
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 65): `ActivityMetric(label: 'Heart Rate', value: '--', unit: 'bpm', iconType: AppStrings.heartRate.tr()),`

## checksahhatables_error_e
**Text:** checkSahhaTables error: $e
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 99): `if (kDebugMode) debugPrint('checkSahhaTables error: $e');`

## debug_database_contents
**Text:** === DEBUG: Database Contents ===
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 120): `debugPrint('=== DEBUG: Database Contents ===');`

## id_user_id_score_type_score_value_fetche
**Text:** id, user_id, score_type, score_value, fetched_at, created_at
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 124): `.select('id, user_id, score_type, score_value, fetched_at, created_at')`

## scores_found_scores_is_list_scores_lengt
**Text:** Scores found: ${scores is List ? scores.length : 0}
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 129): `debugPrint('Scores found: ${scores is List ? scores.length : 0}');`

## latest_score_row_scores_first
**Text:** Latest score row: ${scores.first}
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 131): `debugPrint('Latest score row: ${scores.first}');`

## id_user_id_biomarker_type_value_unit_obs
**Text:** id, user_id, biomarker_type, value, unit, observed_at
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 136): `.select('id, user_id, biomarker_type, value, unit, observed_at')`

## biomarkers_found_biomarkers_is_list_biom
**Text:** Biomarkers found: ${biomarkers is List ? biomarkers.length : 0}
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 141): `debugPrint('Biomarkers found: ${biomarkers is List ? biomarkers.length : 0}');`

## latest_biomarker_biomarkers_first
**Text:** Latest biomarker: ${biomarkers.first}
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 143): `debugPrint('Latest biomarker: ${biomarkers.first}');`

## end_debug
**Text:** === END DEBUG ===
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 146): `debugPrint('=== END DEBUG ===');`

## debug_error_e
**Text:** Debug error: $e
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 148): `debugPrint('Debug error: $e');`

## avatar_resolve_failed_for_av_e
**Text:** Avatar resolve failed for $av: $e
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 189): `if (kDebugMode) debugPrint('Avatar resolve failed for $av: $e');`

## failed_to_load_family_members_e
**Text:** Failed to load family members: $e
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 198): `debugPrint('Failed to load family members: $e');`

## excellent
**Text:** Excellent
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 207): `_healthScoreLabel = 'Excellent';`

## fair
**Text:** Fair
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 211): `_healthScoreLabel = 'Fair';`

## poor
**Text:** Poor
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 213): `_healthScoreLabel = 'Poor';`

## no_data
**Text:** No Data
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 215): `_healthScoreLabel = 'No Data';`
- lib/features/dashboard/viewmodel/home_provider.dart (line 265): `_healthScoreLabel = 'No Data';`

## overall
**Text:** overall
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 228): `'overall',`

## score_value_score_type_fetched_at
**Text:** score_value, score_type, fetched_at
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 240): `.select('score_value, score_type, fetched_at')`
- lib/features/dashboard/viewmodel/home_provider.dart (line 254): `.select('score_value, score_type, fetched_at')`

## score_value_fetched_at
**Text:** score_value, fetched_at
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 272): `.select('score_value, fetched_at')`

## biomarker_type_value_observed_at
**Text:** biomarker_type, value, observed_at
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 294): `.select('biomarker_type, value, observed_at')`

## calories
**Text:** Calories
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 320): `} else if (label == AppStrings.steps.tr() || label == 'Calories') {`

## sahha_data_loaded_successfully
**Text:** Sahha data loaded successfully âœ“
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 345): `if (kDebugMode) debugPrint('Sahha data loaded successfully âœ“');`

## failed_to_load_sahha_data_e
**Text:** Failed to load Sahha data: $e
**Occurrences:**
- lib/features/dashboard/viewmodel/home_provider.dart (line 347): `if (kDebugMode) debugPrint('Failed to load Sahha data: $e');`

## user
**Text:** User
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 37): `'User';`

## user_email_com
**Text:** user@email.com
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 38): `final email  = user?.email ?? 'user@email.com';`

## drawer_profile_snap_state_snap_connectio
**Text:** Drawer profile snap: state=${snap.connectionState} afia=$afiaId error=${snap.error}
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 57): `if (kDebugMode) debugPrint('Drawer profile snap: state=${snap.connectionState} afia=$afiaId error=${snap.error}');`

## afia_id_localafia
**Text:** Afia ID: $localAfia
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 65): `? (localAfia != null ? 'Afia ID: $localAfia' : (snap.connectionState == ConnectionState.waiting ? 'Generating Afia IDâ€¦' : null))`

## generating_afia_id
**Text:** Generating Afia IDâ€¦
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 65): `? (localAfia != null ? 'Afia ID: $localAfia' : (snap.connectionState == ConnectionState.waiting ? 'Generating Afia IDâ€¦' : null))`

## my_afia_id_afiaid_localafia
**Text:** My Afia ID: ${afiaId ?? localAfia}
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 70): `share_plus.Share.share('My Afia ID: ${afiaId ?? localAfia}');`

## afia_id_copied_to_clipboard
**Text:** Afia ID copied to clipboard
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 78): `const SnackBar(content: Text('Afia ID copied to clipboard')),`

## authenticate_to_enable_biometric_login
**Text:** Authenticate to enable biometric login
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 200): `localizedReason: 'Authenticate to enable biometric login',`

## biometric_auth_ok_getting_token_from_ses
**Text:** Biometric auth OK â€“ getting token from sessionâ€¦
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 224): `if (kDebugMode) debugPrint('Biometric auth OK â€“ getting token from sessionâ€¦');`

## could_not_get_session_token_please_sign_
**Text:** Could not get session token. Please sign out and sign in again.
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 233): `'Could not get session token. Please sign out and sign in again.',`

## got_token_length_token_length
**Text:** âœ… Got token, length: ${token.length}
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 239): `if (kDebugMode) debugPrint('âœ… Got token, length: ${token.length}');`

## stored_credentials_valid_valid
**Text:** Stored credentials valid: $valid
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 258): `debugPrint('Stored credentials valid: $valid');`

## biometric_login_enabled_successfully
**Text:** Biometric login enabled successfully âœ…
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 275): `_showSnack(context, 'Biometric login enabled successfully âœ…', AppColors.success);`

## error_enabling_biometric_e
**Text:** Error enabling biometric: $e
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 277): `if (kDebugMode) debugPrint('Error enabling biometric: $e');`

## error_e_tostring
**Text:** Error: ${e.toString()}
**Occurrences:**
- lib/features/dashboard/view/menu_drawer_screen.dart (line 280): `_showSnack(context, 'Error: ${e.toString()}', AppColors.error);`

## biometric_login
**Text:** biometric_login
**Occurrences:**
- lib/features/dashboard/view/widgets/drawer_biometric_switch_row.dart (line 40): `'biometric_login'.tr(),`

## no_notifications
**Text:** No notifications
**Occurrences:**
- lib/features/notifications/view/notification_screen.dart (line 107): `'No notifications',`

## clear_all
**Text:** Clear All
**Occurrences:**
- lib/features/notifications/view/notification_screen.dart (line 167): `'Clear All',`

## tap_to_respond
**Text:** Tap to respond
**Occurrences:**
- lib/features/notifications/view/notification_screen.dart (line 327): `'Tap to respond',`

## appstrings_afiaid_tr_request_requesteraf
**Text:** ${AppStrings.afiaId.tr()} ${request.requesterAfiaId}
**Occurrences:**
- lib/features/notifications/view/widgets/health_sharing_request_dialog.dart (line 203): `'${AppStrings.afiaId.tr()} ${request.requesterAfiaId}',`

## notification_sound
**Text:** notification_sound
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 29): `await prefs.setBool('notification_sound', v);`
- lib/features/notifications/viewmodel/notification_provider.dart (line 47): `_playSound = prefs.getBool('notification_sound') ?? true;`
- lib/features/settings/viewmodel/account_settings_provider.dart (line 218): `SharedPreferences.getInstance().then((prefs) => prefs.setBool('notification_sound', v));`

## failed_to_load_notification_preferences_
**Text:** Failed to load notification preferences: $e
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 49): `if (kDebugMode) debugPrint('Failed to load notification preferences: $e');`

## local_notification_show_failed_e
**Text:** Local notification show failed: $e
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 70): `if (kDebugMode) debugPrint('Local notification show failed: $e');`

## sarah_appstrings_wantstomonitorhealth
**Text:** Sarah ${AppStrings.wantsToMonitorHealth}
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 89): `subtitle: 'Sarah ${AppStrings.wantsToMonitorHealth}',`

## req_001
**Text:** req_001
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 94): `'requestId': 'req_001',`

## sarah
**Text:** Sarah
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 95): `'requesterName': 'Sarah',`

## mother
**Text:** Mother
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 97): `AppStrings.relationship.tr(): 'Mother',`

## 2h_ago
**Text:** 2h ago
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 125): `timestamp: '2h ago',`

## 1d_ago
**Text:** 1d ago
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 135): `timestamp: '1d ago',`

## failed_to_fetch_requester_profile_e
**Text:** Failed to fetch requester profile: $e
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 210): `if (kDebugMode) debugPrint('Failed to fetch requester profile: $e');`

## avatar
**Text:** avatar
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 220): `final keys = ['avatar_url', 'avatarUrl', 'profile_image', 'photo_url', 'avatar', 'avatar_path', 'image_url'];`
- lib/features/profile/view/profile_screen.dart (line 108): `'avatar': (avatar != null && avatar.toString().trim().isNotEmpty),`
- lib/features/profile/view/profile_screen.dart (line 126): `case 'avatar':`
- lib/features/profile/view/profile_screen.dart (line 127): `return 'avatar';`

## avatar_path
**Text:** avatar_path
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 220): `final keys = ['avatar_url', 'avatarUrl', 'profile_image', 'photo_url', 'avatar', 'avatar_path', 'image_url'];`

## image_url
**Text:** image_url
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 220): `final keys = ['avatar_url', 'avatarUrl', 'profile_image', 'photo_url', 'avatar', 'avatar_path', 'image_url'];`

## relative
**Text:** Relative
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 236): `'member_name': requesterName ?? 'Relative',`
- lib/features/notifications/viewmodel/notification_provider.dart (line 249): `'member_name': requesterName ?? 'Relative',`

## inserted_family_members_row_insertres
**Text:** Inserted family_members row: $insertRes
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 242): `if (kDebugMode) debugPrint('Inserted family_members row: $insertRes');`

## failed_to_insert_family_members_e
**Text:** Failed to insert family_members: $e
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 244): `if (kDebugMode) debugPrint('Failed to insert family_members: $e');`

## fallback_insert_also_failed_e2
**Text:** Fallback insert also failed: $e2
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 255): `if (kDebugMode) debugPrint('Fallback insert also failed: $e2');`

## acceptsharingrequest_outer_error_outer
**Text:** acceptSharingRequest outer error: $outer
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 259): `if (kDebugMode) debugPrint('acceptSharingRequest outer error: $outer');`

## accepted_notif_id
**Text:** accepted_${notif.id}
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 276): `id: 'accepted_${notif.id}',`

## request_accepted
**Text:** Request accepted
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 277): `title: 'Request accepted',`

## notif_data
**Text:** ${notif.data?[
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 278): `body: '${notif.data?['requesterName'] ?? 'Request'} accepted',`

## accepted_1
**Text:** } accepted
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 278): `body: '${notif.data?['requesterName'] ?? 'Request'} accepted',`

## local_notification_accept_failed_e
**Text:** Local notification (accept) failed: $e
**Occurrences:**
- lib/features/notifications/viewmodel/notification_provider.dart (line 282): `if (kDebugMode) debugPrint('Local notification (accept) failed: $e');`

## your_current_active_plan_daily_wellness_
**Text:** Your current active plan. Daily wellness monitoring and basic insights.
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 36): `'Your current active plan. Daily wellness monitoring and basic insights.',`

## basic_health_monitoring
**Text:** Basic health monitoring
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 39): `'Basic health monitoring',`

## steps_calories_tracking
**Text:** Steps & calories tracking
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 40): `'Steps & calories tracking',`

## 1_connected_device
**Text:** 1 connected device
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 41): `'1 connected device',`

## 1_profile
**Text:** 1 profile
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 42): `'1 profile',`

## active_now
**Text:** Active Now
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 45): `buttonText: 'Active Now',`

## real_time_exercise_metrics_pro_coaching_
**Text:** Real-time exercise metrics, pro coaching, and performance analytics.
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 56): `'Real-time exercise metrics, pro coaching, and performance analytics.',`

## all_basic_features
**Text:** All Basic features
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 59): `'All Basic features',`

## advanced_workout_tracking
**Text:** Advanced workout tracking
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 60): `'Advanced workout tracking',`

## custom_training_plans
**Text:** Custom training plans
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 61): `'Custom training plans',`

## 3_connected_devices
**Text:** 3 connected devices
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 62): `'3 connected devices',`

## performance_analytics
**Text:** Performance analytics
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 63): `'Performance analytics',`

## complete_family_wellness_plan_shared_tra
**Text:** Complete family wellness plan. Shared tracking and secure data sharing.
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 77): `'Complete family wellness plan. Shared tracking and secure data sharing.',`

## all_sport_features
**Text:** All Sport features
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 80): `'All Sport features',`

## up_to_6_profiles
**Text:** Up to 6 profiles
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 81): `'Up to 6 profiles',`

## unlimited_devices
**Text:** Unlimited devices
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 82): `'Unlimited devices',`

## family_member_tracking
**Text:** Family member tracking
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 83): `'Family member tracking',`

## family_health_reports
**Text:** Family health reports
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 84): `'Family health reports',`

## consent_management
**Text:** Consent management
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 85): `'Consent management',`

## the_ultimate_experience_ai_insights_heal
**Text:** The ultimate experience. AI insights, health consultations, and priority support.
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 99): `'The ultimate experience. AI insights, health consultations, and priority support.',`

## all_family_features
**Text:** All Family features
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 102): `'All Family features',`

## ai_powered_analytics
**Text:** AI-powered analytics
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 103): `'AI-powered analytics',`

## health_consultations
**Text:** Health consultations
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 104): `'Health consultations',`

## personalized_nutrition
**Text:** Personalized nutrition
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 105): `'Personalized nutrition',`

## early_feature_access
**Text:** Early feature access
**Occurrences:**
- lib/features/dashboard/view/plans_screen.dart (line 107): `'Early feature access',`

## safe_secure
**Text:** Safe & Secure
**Occurrences:**
- lib/features/dashboard/view/widgets/afia_why_choose_card.dart (line 48): `title: 'Safe & Secure',`

## your_data_protected
**Text:** Your data protected
**Occurrences:**
- lib/features/dashboard/view/widgets/afia_why_choose_card.dart (line 49): `subtitle: 'Your data protected',`

## advanced_tracking
**Text:** Advanced Tracking
**Occurrences:**
- lib/features/dashboard/view/widgets/afia_why_choose_card.dart (line 57): `title: 'Advanced Tracking',`

## real_time_insights
**Text:** Real-time insights
**Occurrences:**
- lib/features/dashboard/view/widgets/afia_why_choose_card.dart (line 58): `subtitle: 'Real-time insights',`

## family_friendly
**Text:** Family Friendly
**Occurrences:**
- lib/features/dashboard/view/widgets/afia_why_choose_card.dart (line 70): `title: 'Family Friendly',`

## shared_plans
**Text:** Shared plans
**Occurrences:**
- lib/features/dashboard/view/widgets/afia_why_choose_card.dart (line 71): `subtitle: 'Shared plans',`

## premium_support
**Text:** Premium Support
**Occurrences:**
- lib/features/dashboard/view/widgets/afia_why_choose_card.dart (line 79): `title: 'Premium Support',`

## current_plan
**Text:** CURRENT PLAN
**Occurrences:**
- lib/features/dashboard/view/widgets/current_plan_badge.dart (line 28): `'CURRENT PLAN',`

## either_icon_or_svgasset_must_be_provided
**Text:** Either icon or svgAsset must be provided
**Occurrences:**
- lib/features/dashboard/view/widgets/round_icon_button.dart (line 17): `'Either icon or svgAsset must be provided',`

## mohammad_ahmad
**Text:** Mohammad Ahmad
**Occurrences:**
- lib/features/profile/view/profile_screen.dart (line 31): `final userName = user?.userMetadata?[AppStrings.fullName.tr()] ?? 'Mohammad Ahmad';`

## mohammad_example_com
**Text:** mohammad@example.com
**Occurrences:**
- lib/features/profile/view/profile_screen.dart (line 32): `final userEmail = user?.email ?? 'mohammad@example.com';`
- lib/features/profile/viewmodel/profile_provider.dart (line 6): `final String _userEmail = 'mohammad@example.com';`
- lib/features/settings/viewmodel/account_settings_provider.dart (line 10): `String _userEmail = 'mohammad@example.com';`

## profile_complete_great_job
**Text:** Profile complete â€” great job!
**Occurrences:**
- lib/features/profile/view/profile_screen.dart (line 141): `? 'Profile complete â€” great job!'`

## complete_missing_take_3_join
**Text:** Complete: ${missing.take(3).join(
**Occurrences:**
- lib/features/profile/view/profile_screen.dart (line 142): `: 'Complete: ${missing.take(3).join(', ')}${missing.length > 3 ? '...' : ''}';`

## missing_length_3
**Text:** )}${missing.length > 3 ? 
**Occurrences:**
- lib/features/profile/view/profile_screen.dart (line 142): `: 'Complete: ${missing.take(3).join(', ')}${missing.length > 3 ? '...' : ''}';`

## account_information
**Text:** ACCOUNT INFORMATION
**Occurrences:**
- lib/features/profile/view/widgets/account_information_card.dart (line 42): `"ACCOUNT INFORMATION",`

## member_since
**Text:** Member Since
**Occurrences:**
- lib/features/profile/view/widgets/account_information_card.dart (line 130): `_InfoTile(label: "Member Since", value: memberSince),`

## confirm_logout
**Text:** Confirm Logout
**Occurrences:**
- lib/features/profile/view/widgets/logout_confirm_dialog.dart (line 57): `'Confirm Logout',`

## are_you_sure_you_want_to_logout_from_you
**Text:** Are you sure you want to logout from your account?
**Occurrences:**
- lib/features/profile/view/widgets/logout_confirm_dialog.dart (line 66): `'Are you sure you want to logout from your account?',`

## complete_your_health_information_for_bet
**Text:** Complete your health information for better experience
**Occurrences:**
- lib/features/profile/view/widgets/profile_progress_card.dart (line 13): `this.subtitle = "Complete your health information for better experience",`

## profile_progress
**Text:** PROFILE PROGRESS
**Occurrences:**
- lib/features/profile/view/widgets/profile_progress_card.dart (line 42): `"PROFILE PROGRESS",`

## p_100_toint
**Text:** ${(p * 100).toInt()}%
**Occurrences:**
- lib/features/profile/view/widgets/profile_progress_card.dart (line 50): `"${(p * 100).toInt()}%",`

## mohammad
**Text:** Mohammad
**Occurrences:**
- lib/features/profile/viewmodel/profile_provider.dart (line 5): `final String _userName = 'Mohammad';`
- lib/features/settings/viewmodel/account_settings_provider.dart (line 9): `String _userName = 'Mohammad';`

## apple_watch_s8
**Text:** Apple Watch S8
**Occurrences:**
- lib/features/profile/viewmodel/profile_provider.dart (line 24): `name: 'Apple Watch S8',`

## connected_1_20_ago
**Text:** â€¢ Connected 1:20 ago
**Occurrences:**
- lib/features/profile/viewmodel/profile_provider.dart (line 25): `description: 'â€¢ Connected 1:20 ago',`

## 1_20_ago
**Text:** 1:20 ago
**Occurrences:**
- lib/features/profile/viewmodel/profile_provider.dart (line 27): `lastSyncTime: '1:20 ago',`

## profile_updated
**Text:** Profile updated
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 173): `if (ok && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profile updated'), backgroundColor: AppColors.primaryGreen));`

## profile_preferences
**Text:** PROFILE PREFERENCES
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 183): `SectionTitle(title: 'PROFILE PREFERENCES'),`

## enter_your_age
**Text:** Enter your age
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 193): `placeholder: 'Enter your age',`

## enter_your_weight
**Text:** Enter your weight
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 201): `placeholder: 'Enter your weight',`

## preferences_saved
**Text:** Preferences saved
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 214): `if (ok && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Preferences saved'), backgroundColor: AppColors.primaryGreen));`

## change_password
**Text:** CHANGE PASSWORD
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 224): `SectionTitle(title: 'CHANGE PASSWORD'),`

## security_preferences
**Text:** SECURITY & PREFERENCES
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 257): `SectionTitle(title: 'SECURITY & PREFERENCES'),`

## two_factor_auth
**Text:** Two-Factor Auth
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 267): `title: 'Two-Factor Auth',`

## extra_security_for_your_account
**Text:** Extra security for your account
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 268): `subtitle: 'Extra security for your account',`

## notification_sound_1
**Text:** Notification Sound
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 279): `title: 'Notification Sound',`

## play_sound_for_incoming_notifications
**Text:** Play sound for incoming notifications
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 280): `subtitle: 'Play sound for incoming notifications',`

## notif_sound_enabled
**Text:** notif_sound_enabled
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 297): `id: 'notif_sound_enabled',`

## notifications_enabled
**Text:** Notifications enabled
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 298): `title: 'Notifications enabled',`

## you_will_hear_sounds_for_new_notificatio
**Text:** You will hear sounds for new notifications
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 299): `body: 'You will hear sounds for new notifications',`

## urdu
**Text:** urdu
**Occurrences:**
- lib/features/settings/view/account_settings_screen.dart (line 317): `if (selected.toLowerCase() == 'urdu') {`

## urdu_1
**Text:** Urdu
**Occurrences:**
- lib/features/settings/view/language_selection_screen.dart (line 35): `value: 'Urdu',`

## failed_to_load_profile_e
**Text:** Failed to load profile: $e
**Occurrences:**
- lib/features/settings/viewmodel/account_settings_provider.dart (line 52): `if (kDebugMode) debugPrint('Failed to load profile: $e');`

## failed_to_save_personal_info_e
**Text:** Failed to save personal info: $e
**Occurrences:**
- lib/features/settings/viewmodel/account_settings_provider.dart (line 72): `if (kDebugMode) debugPrint('Failed to save personal info: $e');`

## failed_to_save_email_e
**Text:** Failed to save email: $e
**Occurrences:**
- lib/features/settings/viewmodel/account_settings_provider.dart (line 93): `if (kDebugMode) debugPrint('Failed to save email: $e');`

## failed_to_save_preferences_e
**Text:** Failed to save preferences: $e
**Occurrences:**
- lib/features/settings/viewmodel/account_settings_provider.dart (line 123): `if (kDebugMode) debugPrint('Failed to save preferences: $e');`

## failed_to_update_password_e
**Text:** Failed to update password: $e
**Occurrences:**
- lib/features/settings/viewmodel/account_settings_provider.dart (line 141): `if (kDebugMode) debugPrint('Failed to update password: $e');`

## failed_to_change_password_e
**Text:** Failed to change password: $e
**Occurrences:**
- lib/features/settings/viewmodel/account_settings_provider.dart (line 164): `if (kDebugMode) debugPrint('Failed to change password: $e');`

## failed_to_delete_account_e
**Text:** Failed to delete account: $e
**Occurrences:**
- lib/features/settings/viewmodel/account_settings_provider.dart (line 181): `if (kDebugMode) debugPrint('Failed to delete account: $e');`

## your_devices
**Text:** Your Devices
**Occurrences:**
- lib/features/dashboard/wearables_screen.dart (line 42): `'Your Devices',`

## devicename
**Text:** deviceName
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 15): `'deviceName': 'Apple Watch Series 8',`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 22): `'deviceName': 'iPhone 14 Pro',`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 63): `deviceName: device['deviceName'],`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 75): `deviceName: removed['deviceName'],`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 15): `'deviceName': 'Apple Watch Series 8',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 22): `'deviceName': 'iPhone 14 Pro',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 37): `deviceName: device['deviceName'],`

## apple_watch_series_8
**Text:** Apple Watch Series 8
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 15): `'deviceName': 'Apple Watch Series 8',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 15): `'deviceName': 'Apple Watch Series 8',`

## devicetype
**Text:** deviceType
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 16): `'deviceType': 'Series 8',`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 23): `'deviceType': 'iPhone 14 Pro',`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 64): `deviceType: device['deviceType'],`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 76): `deviceType: removed['deviceType'],`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 16): `'deviceType': 'Series 8',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 23): `'deviceType': 'iPhone 14 Pro',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 38): `deviceType: device['deviceType'],`

## series_8
**Text:** Series 8
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 16): `'deviceType': 'Series 8',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 16): `'deviceType': 'Series 8',`

## battery
**Text:** battery
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 18): `'battery': 85,`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 25): `'battery': 92,`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 66): `battery: device['battery'],`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 78): `battery: removed['battery'],`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 18): `'battery': 85,`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 25): `'battery': 92,`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 40): `battery: device['battery'],`

## lastsync
**Text:** lastSync
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 19): `'lastSync': '2 mins ago',`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 26): `'lastSync': '5 mins ago',`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 67): `lastSync: device['lastSync'],`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 79): `lastSync: removed['lastSync'],`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 19): `'lastSync': '2 mins ago',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 26): `'lastSync': '5 mins ago',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 41): `lastSync: device['lastSync'],`

## 2_mins_ago
**Text:** 2 mins ago
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 19): `'lastSync': '2 mins ago',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 19): `'lastSync': '2 mins ago',`

## iphone_14_pro
**Text:** iPhone 14 Pro
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 22): `'deviceName': 'iPhone 14 Pro',`
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 23): `'deviceType': 'iPhone 14 Pro',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 22): `'deviceName': 'iPhone 14 Pro',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 23): `'deviceType': 'iPhone 14 Pro',`

## 5_mins_ago
**Text:** 5 mins ago
**Occurrences:**
- lib/features/dashboard/widgets/animated_wearable_list.dart (line 26): `'lastSync': '5 mins ago',`
- lib/features/dashboard/widgets/wearable_device_list.dart (line 26): `'lastSync': '5 mins ago',`

## device_connected_simulated
**Text:** Device connected (simulated)!
**Occurrences:**
- lib/features/dashboard/widgets/link_wearable_button.dart (line 45): `const SnackBar(content: Text('Device connected (simulated)!')),`

## link_new_wearable
**Text:** Link New Wearable
**Occurrences:**
- lib/features/dashboard/widgets/link_wearable_button.dart (line 57): `'Link New Wearable',`

## wearable_devices
**Text:** Wearable Devices
**Occurrences:**
- lib/features/dashboard/widgets/wearables_app_bar.dart (line 80): `'Wearable Devices',`

## scope_of_consent
**Text:** Scope of Consent
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 136): `_sectionTitle('Scope of Consent'),`

## i_acknowledge_and_consent_to_linking_my_
**Text:** I acknowledge and consent to linking my wearable devices to the Afia application and 
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 139): `'I acknowledge and consent to linking my wearable devices to the Afia application and '`

## transferring_the_generated_data_for_coll
**Text:** transferring the generated data for collection and processing within Afia services, 
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 140): `'transferring the generated data for collection and processing within Afia services, '`

## in_accordance_with_the_personal_data_pro
**Text:** in accordance with the Personal Data Protection Law (PDPL) and NDMO regulations.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 141): `'in accordance with the Personal Data Protection Law (PDPL) and NDMO regulations.',`

## controller_processor
**Text:** Controller & Processor
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 145): `_sectionTitle('Controller & Processor'),`

## afia_acts_as_the_data_controller_determi
**Text:** Afia acts as the Data Controller determining the purposes and means of processing.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 147): `_bullet('Afia acts as the Data Controller determining the purposes and means of processing.'),`

## data_transfer_is_conducted_through_a_dat
**Text:** Data transfer is conducted through a Data Processor acting solely on behalf of Afia.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 148): `_bullet('Data transfer is conducted through a Data Processor acting solely on behalf of Afia.'),`

## cross_border_data_transfer
**Text:** Cross-Border Data Transfer
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 151): `_sectionTitle('Cross-Border Data Transfer'),`

## in_compliance_with_pdpl_and_ndmo_approve
**Text:** In compliance with PDPL and NDMO-approved controls.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 153): `_bullet('In compliance with PDPL and NDMO-approved controls.'),`

## limited_strictly_to_the_minimum_necessar
**Text:** Limited strictly to the minimum necessary to deliver Afia services.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 154): `_bullet('Limited strictly to the minimum necessary to deliver Afia services.'),`

## without_compromising_data_sovereignty_or
**Text:** Without compromising data sovereignty or data subject rights.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 155): `_bullet('Without compromising data sovereignty or data subject rights.'),`

## processor_restrictions
**Text:** Processor Restrictions
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 158): `_sectionTitle('Processor Restrictions'),`

## is_not_permitted_to_retain_data_beyond_t
**Text:** Is not permitted to retain data beyond the legal purpose of transfer.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 160): `_bullet('Is not permitted to retain data beyond the legal purpose of transfer.'),`

## must_delete_the_data_immediately_after_c
**Text:** Must delete the data immediately after completing the required transfer.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 161): `_bullet('Must delete the data immediately after completing the required transfer.'),`

## is_prohibited_from_using_retaining_or_sh
**Text:** Is prohibited from using, retaining, or sharing the data for any other purpose.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 162): `_bullet('Is prohibited from using, retaining, or sharing the data for any other purpose.'),`

## legal_basis
**Text:** Legal Basis
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 165): `_sectionTitle('Legal Basis'),`

## this_consent_constitutes_explicit_author
**Text:** This consent constitutes explicit authorization under PDPL for data transfer and processing, 
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 168): `'This consent constitutes explicit authorization under PDPL for data transfer and processing, '`

## s_right_to_withdraw_consent_at_any_time
**Text:** s right to withdraw consent at any time.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 169): `'without prejudice to the data subject\'s right to withdraw consent at any time.',`

## explicit_consent
**Text:** Explicit Consent:
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 185): `'Explicit Consent:',`

## i_agree_to_connect_my_wearable_devices_a
**Text:** I agree to connect my wearable devices and transfer their data as described above.
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 194): `'I agree to connect my wearable devices and transfer their data as described above.',`

## searching_for_devices
**Text:** Searching for devices...
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 377): `'Searching for devices...',`

## simulate_connection
**Text:** Simulate Connection
**Occurrences:**
- lib/features/dashboard/widgets/wearables_consent_dialog.dart (line 409): `'Simulate Connection',`

## disconnected
**Text:** Disconnected
**Occurrences:**
- lib/features/dashboard/widgets/wearable_card.dart (line 114): `connected ? AppStrings.connected.tr() : 'Disconnected',`

## battery_1
**Text:** $battery%
**Occurrences:**
- lib/features/dashboard/widgets/wearable_card.dart (line 138): `'$battery%',`

## last_sync
**Text:** Last sync: 
**Occurrences:**
- lib/features/dashboard/widgets/wearable_card.dart (line 159): `'Last sync: ',`

## delete_device
**Text:** Delete Device
**Occurrences:**
- lib/features/dashboard/widgets/wearable_card.dart (line 193): `'Delete Device',`

## localnotificationservice_init_failed_e
**Text:** LocalNotificationService init failed: $e
**Occurrences:**
- lib/main.dart (line 34): `debugPrint('LocalNotificationService init failed: $e');`

## approuter
**Text:** AppRouter
**Occurrences:**
- lib/main.dart (line 90): `key: const ValueKey('AppRouter'),`

