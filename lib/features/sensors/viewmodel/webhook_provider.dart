import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:convert';

import 'package:afiawellness/core/models/webhook_events.dart';
import 'package:afiawellness/core/services/sahha_webhook_service.dart';
import 'package:afiawellness/core/services/supabase_service.dart';

/// Provider for managing Sahha webhook events
class WebhookProvider with ChangeNotifier {
  List<ScoreCreatedIntegrationEvent> _scoreEvents = [];
  List<BiomarkerCreatedIntegrationEvent> _biomarkerEvents = [];
  List<ArchetypeCreatedIntegrationEvent> _archetypeEvents = [];
  List<DataLogReceivedIntegrationEvent> _dataLogEvents = [];
  
  bool _loading = false;
  String? _error;
  StreamSubscription<dynamic>? _realtimeSub;

  List<ScoreCreatedIntegrationEvent> get scoreEvents => _scoreEvents;
  List<BiomarkerCreatedIntegrationEvent> get biomarkerEvents => _biomarkerEvents;
  List<ArchetypeCreatedIntegrationEvent> get archetypeEvents => _archetypeEvents;
  List<DataLogReceivedIntegrationEvent> get dataLogEvents => _dataLogEvents;
  
  bool get loading => _loading;
  String? get error => _error;

  /// Fetch all webhook events for a user
  Future<void> fetchWebhookEvents(String externalId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final scores = await SahhaWebhookService.fetchScoreEvents(externalId);
      final biomarkers = await SahhaWebhookService.fetchBiomarkerEvents(externalId);
      final archetypes = await SahhaWebhookService.fetchArchetypeEvents(externalId);
      final dataLogs = await SahhaWebhookService.fetchDataLogEvents(externalId);

      _scoreEvents = scores;
      _biomarkerEvents = biomarkers;
      _archetypeEvents = archetypes;
      _dataLogEvents = dataLogs;

      // Start realtime subscription for incoming webhook rows for this externalId
      startRealtimeSubscription(externalId);
      
      if (kDebugMode) {
        debugPrint('Fetched ${scores.length} score events');
        debugPrint('Fetched ${biomarkers.length} biomarker events');
        debugPrint('Fetched ${archetypes.length} archetype events');
        debugPrint('Fetched ${dataLogs.length} data log events');
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) debugPrint('Error fetching webhook events: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Fetch only score events
  Future<void> fetchScoreEvents(String externalId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _scoreEvents = await SahhaWebhookService.fetchScoreEvents(externalId);
      // ensure subscription active
      startRealtimeSubscription(externalId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Fetch only biomarker events
  Future<void> fetchBiomarkerEvents(String externalId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _biomarkerEvents = await SahhaWebhookService.fetchBiomarkerEvents(externalId);
      startRealtimeSubscription(externalId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Fetch only archetype events
  Future<void> fetchArchetypeEvents(String externalId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _archetypeEvents = await SahhaWebhookService.fetchArchetypeEvents(externalId);
      startRealtimeSubscription(externalId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Start a Supabase realtime subscription to `sahha_webhooks` for this externalId.
  void startRealtimeSubscription(String externalId) {
    try {
      _realtimeSub?.cancel();
    } catch (_) {}

    try {
      _realtimeSub = SupabaseService.client
          .from('sahha_webhooks')
          .stream(primaryKey: ['id'])
          .eq('external_id', externalId)
          .listen(
        (payload) async {
          try {
            // Payload may be a List or Map depending on realtime message
            Map<String, dynamic>? row;
            if (payload is List && payload.isNotEmpty) {
              row = Map<String, dynamic>.from(payload.first as Map);
            } else if (payload is Map) {
              row = Map<String, dynamic>.from(payload as Map);
            }
            if (row == null) return;

            final eventType = row['event_type']?.toString() ?? '';
            final signature = row['signature']?.toString() ?? '';
            final rawPayload = row['payload'];
            String rawBodyString;
            Map<String, dynamic> parsedPayload;
            if (rawPayload is String) {
              rawBodyString = rawPayload;
              parsedPayload = jsonDecode(rawPayload) as Map<String, dynamic>;
            } else if (rawPayload is Map) {
              parsedPayload = Map<String, dynamic>.from(rawPayload as Map);
              rawBodyString = jsonEncode(parsedPayload);
            } else {
              rawBodyString = rawPayload?.toString() ?? '{}';
              try {
                parsedPayload = jsonDecode(rawBodyString) as Map<String, dynamic>;
              } catch (_) {
                parsedPayload = {};
              }
            }

            final we = SahhaWebhookService.parseWebhookEvent(
              eventType: eventType,
              externalId: row['external_id']?.toString() ?? externalId,
              signature: signature,
              rawBody: rawBodyString,
            );

            if (we == null) return;

            // Append to the correct list and notify listeners
            if (we.eventType == 'ScoreCreatedIntegrationEvent' && we.payload is ScoreCreatedIntegrationEvent) {
              _scoreEvents.insert(0, we.payload as ScoreCreatedIntegrationEvent);
            } else if (we.eventType == 'BiomarkerCreatedIntegrationEvent' && we.payload is BiomarkerCreatedIntegrationEvent) {
              _biomarkerEvents.insert(0, we.payload as BiomarkerCreatedIntegrationEvent);
            } else if (we.eventType == 'ArchetypeCreatedIntegrationEvent' && we.payload is ArchetypeCreatedIntegrationEvent) {
              _archetypeEvents.insert(0, we.payload as ArchetypeCreatedIntegrationEvent);
            } else if (we.eventType == 'DataLogReceivedIntegrationEvent' && we.payload is DataLogReceivedIntegrationEvent) {
              _dataLogEvents.insert(0, we.payload as DataLogReceivedIntegrationEvent);
            }

            notifyListeners();

            // Optionally mark the DB row as processed so it won't be re-queried
            try {
              final id = row['id']?.toString();
              if (id != null && id.isNotEmpty) {
                await SahhaWebhookService.markEventAsProcessed(id);
              }
            } catch (e) {
              if (kDebugMode) debugPrint('Failed to mark webhook row processed: $e');
            }
          } catch (e) {
            if (kDebugMode) debugPrint('Realtime webhook handler error: $e');
          }
        },
        onError: (error) {
          // Silently handle realtime errors to avoid red error messages
          if (kDebugMode) debugPrint('Realtime subscription error (non-critical): $error');
          // Don't set _error or notify listeners for realtime errors
          // The app will still work with polling/manual refresh
        },
        cancelOnError: false, // Keep subscription alive even if errors occur
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to start realtime webhook subscription: $e');
      // Don't set _error state - realtime is optional, app works without it
    }
  }

  void stopRealtimeSubscription() {
    try {
      _realtimeSub?.cancel();
      _realtimeSub = null;
    } catch (_) {}
  }

  /// Clear all events
  void clearEvents() {
    _scoreEvents = [];
    _biomarkerEvents = [];
    _archetypeEvents = [];
    _dataLogEvents = [];
    _error = null;
    notifyListeners();
  }
}
