import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:convert';
import 'package:afiawellness/features/dashboard/view/webhooks/model/webhook_events.dart';
import 'package:afiawellness/shared/services/sahha_webhook_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';

class WebhookProvider with ChangeNotifier {
  List<ScoreCreatedIntegrationEvent> _scoreEvents = [];
  List<BiomarkerCreatedIntegrationEvent> _biomarkerEvents = [];
  List<ArchetypeCreatedIntegrationEvent> _archetypeEvents = [];
  List<DataLogReceivedIntegrationEvent> _dataLogEvents = [];

  bool _loading = false;
  String? _error;
  StreamSubscription<dynamic>? _realtimeSub;
  bool _isDisposed = false;

  List<ScoreCreatedIntegrationEvent> get scoreEvents => _scoreEvents;
  List<BiomarkerCreatedIntegrationEvent> get biomarkerEvents =>
      _biomarkerEvents;
  List<ArchetypeCreatedIntegrationEvent> get archetypeEvents =>
      _archetypeEvents;
  List<DataLogReceivedIntegrationEvent> get dataLogEvents => _dataLogEvents;

  bool get loading => _loading;
  String? get error => _error;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  Future<void> fetchWebhookEvents(String externalId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final scores = await SahhaWebhookService.fetchScoreEvents(externalId);
      final biomarkers = await SahhaWebhookService.fetchBiomarkerEvents(
        externalId,
      );
      final archetypes = await SahhaWebhookService.fetchArchetypeEvents(
        externalId,
      );
      final dataLogs = await SahhaWebhookService.fetchDataLogEvents(externalId);

      _scoreEvents = scores;
      _biomarkerEvents = biomarkers;
      _archetypeEvents = archetypes;
      _dataLogEvents = dataLogs;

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

  Future<void> fetchScoreEvents(String externalId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _scoreEvents = await SahhaWebhookService.fetchScoreEvents(externalId);

      startRealtimeSubscription(externalId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchBiomarkerEvents(String externalId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _biomarkerEvents = await SahhaWebhookService.fetchBiomarkerEvents(
        externalId,
      );
      startRealtimeSubscription(externalId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchArchetypeEvents(String externalId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _archetypeEvents = await SahhaWebhookService.fetchArchetypeEvents(
        externalId,
      );
      startRealtimeSubscription(externalId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void startRealtimeSubscription(String externalId) {
    if (_isDisposed) return;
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
                Map<String, dynamic>? row;
                if (payload.isNotEmpty) {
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
                  parsedPayload =
                      jsonDecode(rawPayload) as Map<String, dynamic>;
                } else if (rawPayload is Map) {
                  parsedPayload = Map<String, dynamic>.from(rawPayload);
                  rawBodyString = jsonEncode(parsedPayload);
                } else {
                  rawBodyString = rawPayload?.toString() ?? '{}';
                  try {
                    parsedPayload =
                        jsonDecode(rawBodyString) as Map<String, dynamic>;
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

                if (we.eventType == 'ScoreCreatedIntegrationEvent' &&
                    we.payload is ScoreCreatedIntegrationEvent) {
                  _scoreEvents.insert(
                    0,
                    we.payload as ScoreCreatedIntegrationEvent,
                  );
                } else if (we.eventType == 'BiomarkerCreatedIntegrationEvent' &&
                    we.payload is BiomarkerCreatedIntegrationEvent) {
                  _biomarkerEvents.insert(
                    0,
                    we.payload as BiomarkerCreatedIntegrationEvent,
                  );
                } else if (we.eventType == 'ArchetypeCreatedIntegrationEvent' &&
                    we.payload is ArchetypeCreatedIntegrationEvent) {
                  _archetypeEvents.insert(
                    0,
                    we.payload as ArchetypeCreatedIntegrationEvent,
                  );
                } else if (we.eventType == 'DataLogReceivedIntegrationEvent' &&
                    we.payload is DataLogReceivedIntegrationEvent) {
                  _dataLogEvents.insert(
                    0,
                    we.payload as DataLogReceivedIntegrationEvent,
                  );
                }

                notifyListeners();

                try {
                  final id = row['id']?.toString();
                  if (id != null && id.isNotEmpty) {
                    await SahhaWebhookService.markEventAsProcessed(id);
                  }
                } catch (e) {
                  if (kDebugMode) {
                    debugPrint('Failed to mark webhook row processed: $e');
                  }
                }
              } catch (e) {
                if (kDebugMode) {
                  debugPrint('Realtime webhook handler error: $e');
                }
              }
            },
            onError: (error) {
              if (kDebugMode) {
                debugPrint(
                  'Realtime subscription error (non-critical): $error',
                );
              }
            },
            cancelOnError: false,
          );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to start realtime webhook subscription: $e');
      }
    }
  }

  void stopRealtimeSubscription() {
    try {
      _realtimeSub?.cancel();
      _realtimeSub = null;
    } catch (_) {}
  }

  void clearEvents() {
    _scoreEvents = [];
    _biomarkerEvents = [];
    _archetypeEvents = [];
    _dataLogEvents = [];
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    stopRealtimeSubscription();
    super.dispose();
  }
}
