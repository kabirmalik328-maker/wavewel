/// Supabase Realtime Stream Service
/// Production-ready service for listening to real-time database updates
/// 
/// Features:
/// - Automatic connection management
/// - Error handling and reconnection
/// - Support for INSERT, UPDATE, DELETE events
/// - Type-safe stream handling
/// - Clean architecture approach
library;

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:afiawellness/core/services/supabase_service.dart';

/// Service for managing Supabase Realtime streams
class RealtimeStreamService {
  static RealtimeStreamService? _instance;
  
  RealtimeStreamService._();
  
  static RealtimeStreamService get instance {
    _instance ??= RealtimeStreamService._();
    return _instance!;
  }

  final Map<String, StreamSubscription> _subscriptions = {};
  final Map<String, StreamController> _controllers = {};

  /// Get stream for webhook_events table
  Stream<List<Map<String, dynamic>>> getWebhookEventsStream({
    String? externalId,
  }) {
    return _getTableStream(
      'webhook_events',
      filters: externalId != null ? {'external_id': externalId} : null,
    );
  }

  /// Get stream for family_members table
  Stream<List<Map<String, dynamic>>> getFamilyMembersStream(String userId) {
    return _getTableStream(
      'family_members',
      filters: {'user_id': userId, 'is_active': true},
    );
  }

  /// Get stream for notifications table
  Stream<List<Map<String, dynamic>>> getNotificationsStream(String userId) {
    return _getTableStream(
      'notifications',
      filters: {'recipient_id': userId},
    );
  }

  /// Generic method to get a stream for any table
  Stream<List<Map<String, dynamic>>> _getTableStream(
    String tableName, {
    Map<String, dynamic>? filters,
  }) {
    final streamKey = _generateStreamKey(tableName, filters);

    // Return existing stream if already created
    if (_controllers.containsKey(streamKey)) {
      return _controllers[streamKey]!.stream as Stream<List<Map<String, dynamic>>>;
    }

    // Create new stream controller
    final controller = StreamController<List<Map<String, dynamic>>>.broadcast(
      onCancel: () => _cleanupStream(streamKey),
    );
    _controllers[streamKey] = controller;

    _initializeStream(tableName, filters, controller, streamKey);

    return controller.stream;
  }

  void _initializeStream(
    String tableName,
    Map<String, dynamic>? filters,
    StreamController<List<Map<String, dynamic>>> controller,
    String streamKey,
  ) async {
    try {
      final supabase = SupabaseService.client;

      // Build initial query
      var query = supabase.from(tableName).select();

      // Apply filters
      if (filters != null) {
        filters.forEach((key, value) {
          query = query.eq(key, value);
        });
      }

      // Get initial data
      final initialData = await query;
      if (!controller.isClosed) {
        controller.add(List<Map<String, dynamic>>.from(initialData));
      }

      // Set up realtime subscription
      final streamQuery = supabase
          .from(tableName)
          .stream(primaryKey: ['id']);

      // Subscribe to changes
      final subscription = streamQuery.listen(
        (data) {
          if (!controller.isClosed) {
            // Apply filters on client side
            var filteredData = List<Map<String, dynamic>>.from(data);
            if (filters != null) {
              filteredData = filteredData.where((row) {
                return filters.entries.every((filter) {
                  return row[filter.key] == filter.value;
                });
              }).toList();
            }
            controller.add(filteredData);
          }
        },
        onError: (error) {
          if (kDebugMode) {
            debugPrint('Realtime stream error for $tableName: $error');
          }
          if (!controller.isClosed) {
            controller.addError(error);
          }
        },
      );

      _subscriptions[streamKey] = subscription;

      if (kDebugMode) {
        debugPrint('Realtime stream initialized for $tableName');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error initializing stream for $tableName: $e');
      }
      if (!controller.isClosed) {
        controller.addError(e);
      }
    }
  }

  String _generateStreamKey(String tableName, Map<String, dynamic>? filters) {
    if (filters == null || filters.isEmpty) {
      return tableName;
    }
    final filterStr = filters.entries
        .map((e) => '${e.key}:${e.value}')
        .join('_');
    return '${tableName}_$filterStr';
  }

  void _cleanupStream(String streamKey) {
    _subscriptions[streamKey]?.cancel();
    _subscriptions.remove(streamKey);
    _controllers[streamKey]?.close();
    _controllers.remove(streamKey);
    
    if (kDebugMode) {
      debugPrint('Cleaned up stream: $streamKey');
    }
  }

  /// Dispose all streams
  void disposeAll() {
    for (var subscription in _subscriptions.values) {
      subscription.cancel();
    }
    for (var controller in _controllers.values) {
      controller.close();
    }
    _subscriptions.clear();
    _controllers.clear();

    if (kDebugMode) {
      debugPrint('All realtime streams disposed');
    }
  }
}
