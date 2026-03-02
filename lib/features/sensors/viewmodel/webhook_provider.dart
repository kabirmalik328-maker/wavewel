import 'package:flutter/foundation.dart';
import 'package:afiawellness/core/models/webhook_events.dart';
import 'package:afiawellness/core/services/sahha_webhook_service.dart';

/// Provider for managing Sahha webhook events
class WebhookProvider with ChangeNotifier {
  List<ScoreCreatedIntegrationEvent> _scoreEvents = [];
  List<BiomarkerCreatedIntegrationEvent> _biomarkerEvents = [];
  List<ArchetypeCreatedIntegrationEvent> _archetypeEvents = [];
  List<DataLogReceivedIntegrationEvent> _dataLogEvents = [];
  
  bool _loading = false;
  String? _error;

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
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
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
