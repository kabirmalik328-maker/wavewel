import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:afiawellness/core/models/webhook_events.dart';
import 'package:afiawellness/core/services/supabase_service.dart';

/// Service for handling Sahha webhooks
/// 
/// This service provides functionality to:
/// 1. Verify webhook signatures
/// 2. Parse webhook events
/// 3. Store webhook data in Supabase
/// 4. Poll for new webhook events
class SahhaWebhookService {
  static const String _webhookTable = 'sahha_webhooks';
  
  /// Verify webhook signature using HMAC-SHA256
  /// 
  /// @param rawBody - The raw JSON body as string
  /// @param signature - The X-Signature header value  
  /// @param secretKey - Your webhook secret key from Sahha dashboard
  /// @returns true if signature is valid
  static bool verifySignature({
    required String rawBody,
    required String signature,
    required String secretKey,
  }) {
    try {
      final hmac = Hmac(sha256, utf8.encode(secretKey));
      final digest = hmac.convert(utf8.encode(rawBody));
      final computed = digest.toString().toLowerCase();
      final provided = signature.toLowerCase();
      
      if (kDebugMode) {
        debugPrint('Signature verification:');
        debugPrint('  Computed: $computed');
        debugPrint('  Provided: $provided');
      }
      
      return computed == provided;
    } catch (e) {
      if (kDebugMode) debugPrint('Error verifying signature: $e');
      return false;
    }
  }

  /// Parse webhook event from headers and body
  static WebhookEvent? parseWebhookEvent({
    required String eventType,
    required String externalId,
    required String signature,
    required String rawBody,
  }) {
    try {
      final json = jsonDecode(rawBody) as Map<String, dynamic>;
      return WebhookEvent.fromJson(json, eventType, externalId, signature);
    } catch (e) {
      if (kDebugMode) debugPrint('Error parsing webhook event: $e');
      return null;
    }
  }

  /// Store webhook event in Supabase for processing
  static Future<bool> storeWebhookEvent(WebhookEvent event) async {
    try {
      final supabase = SupabaseService.client;

      await supabase.from(_webhookTable).insert({
        'event_type': event.eventType,
        'external_id': event.externalId,
        'signature': event.signature,
        'payload': jsonEncode(event.payload is Map ? event.payload : 
                   (event.payload as dynamic).toJson()),
        'processed': false,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });

      if (kDebugMode) debugPrint('Webhook event stored successfully');
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Error storing webhook event: $e');
      return false;
    }
  }

  /// Fetch unprocessed webhook events from Supabase
  static Future<List<WebhookEvent>> fetchUnprocessedEvents({
    String? externalId,
    int limit = 50,
  }) async {
    try {
      final supabase = SupabaseService.client;

      var query = supabase
          .from(_webhookTable)
          .select()
          .eq('processed', false);

      if (externalId != null) {
        query = query.eq('external_id', externalId);
      }

      final response = await query;
      
      return (response as List<dynamic>).map((row) {
        final payload = jsonDecode(row['payload'] as String);
        return WebhookEvent.fromJson(
          payload,
          row['event_type'] as String,
          row['external_id'] as String,
          row['signature'] as String,
        );
      }).toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching unprocessed events: $e');
      return [];
    }
  }

  /// Mark webhook event as processed
  static Future<bool> markEventAsProcessed(String eventId) async {
    try {
      final supabase = SupabaseService.client;

      await supabase
          .from(_webhookTable)
          .update({'processed': true, 'processed_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', eventId);

      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Error marking event as processed: $e');
      return false;
    }
  }

  /// Fetch score events for a user
  static Future<List<ScoreCreatedIntegrationEvent>> fetchScoreEvents(String externalId) async {
    try {
      final events = await fetchUnprocessedEvents(externalId: externalId);
      return events
          .where((e) => e.eventType == 'ScoreCreatedIntegrationEvent')
          .map((e) => e.payload as ScoreCreatedIntegrationEvent)
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching score events: $e');
      return [];
    }
  }

  /// Fetch biomarker events for a user
  static Future<List<BiomarkerCreatedIntegrationEvent>> fetchBiomarkerEvents(String externalId) async {
    try {
      final events = await fetchUnprocessedEvents(externalId: externalId);
      return events
          .where((e) => e.eventType == 'BiomarkerCreatedIntegrationEvent')
          .map((e) => e.payload as BiomarkerCreatedIntegrationEvent)
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching biomarker events: $e');
      return [];
    }
  }

  /// Fetch archetype events for a user
  static Future<List<ArchetypeCreatedIntegrationEvent>> fetchArchetypeEvents(String externalId) async {
    try {
      final events = await fetchUnprocessedEvents(externalId: externalId);
      return events
          .where((e) => e.eventType == 'ArchetypeCreatedIntegrationEvent')
          .map((e) => e.payload as ArchetypeCreatedIntegrationEvent)
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching archetype events: $e');
      return [];
    }
  }

  /// Fetch data log events for a user
  static Future<List<DataLogReceivedIntegrationEvent>> fetchDataLogEvents(String externalId) async {
    try {
      final events = await fetchUnprocessedEvents(externalId: externalId);
      return events
          .where((e) => e.eventType == 'DataLogReceivedIntegrationEvent')
          .map((e) => e.payload as DataLogReceivedIntegrationEvent)
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching data log events: $e');
      return [];
    }
  }
}
