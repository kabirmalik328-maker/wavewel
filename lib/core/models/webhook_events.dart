/// Sahha Webhook Event Models
/// Based on Sahha API documentation: https://docs.sahha.ai/docs/connect/webhooks/events
library;

class ScoreCreatedIntegrationEvent {
  final String id;
  final String profileId;
  final String accountId;
  final String externalId;
  final String type; // activity, sleep, readiness, wellbeing, mental_wellbeing
  final String state; // minimal, low, medium, high
  final double score; // 0.0 to 1.0
  final List<ScoreFactor> factors;
  final List<String> dataSources;
  final String scoreDateTime;
  final String createdAtUtc;
  final double version;

  ScoreCreatedIntegrationEvent({
    required this.id,
    required this.profileId,
    required this.accountId,
    required this.externalId,
    required this.type,
    required this.state,
    required this.score,
    required this.factors,
    required this.dataSources,
    required this.scoreDateTime,
    required this.createdAtUtc,
    required this.version,
  });

  factory ScoreCreatedIntegrationEvent.fromJson(Map<String, dynamic> json) {
    return ScoreCreatedIntegrationEvent(
      id: json['id'] as String,
      profileId: json['profileId'] as String,
      accountId: json['accountId'] as String,
      externalId: json['externalId'] as String,
      type: json['type'] as String,
      state: json['state'] as String,
      score: (json['score'] as num).toDouble(),
      factors: (json['factors'] as List<dynamic>)
          .map((e) => ScoreFactor.fromJson(e as Map<String, dynamic>))
          .toList(),
      dataSources: (json['dataSources'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      scoreDateTime: json['scoreDateTime'] as String,
      createdAtUtc: json['createdAtUtc'] as String,
      version: (json['version'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profileId': profileId,
      'accountId': accountId,
      'externalId': externalId,
      'type': type,
      'state': state,
      'score': score,
      'factors': factors.map((f) => f.toJson()).toList(),
      'dataSources': dataSources,
      'scoreDateTime': scoreDateTime,
      'createdAtUtc': createdAtUtc,
      'version': version,
    };
  }
}

class ScoreFactor {
  final String id;
  final String name;
  final double value;
  final double goal;
  final double score;
  final String state;
  final String unit;

  ScoreFactor({
    required this.id,
    required this.name,
    required this.value,
    required this.goal,
    required this.score,
    required this.state,
    required this.unit,
  });

  factory ScoreFactor.fromJson(Map<String, dynamic> json) {
    return ScoreFactor(
      id: json['id'] as String,
      name: json['name'] as String,
      value: (json['value'] as num).toDouble(),
      goal: (json['goal'] as num).toDouble(),
      score: (json['score'] as num).toDouble(),
      state: json['state'] as String,
      unit: json['unit'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'goal': goal,
      'score': score,
      'state': state,
      'unit': unit,
    };
  }
}

class BiomarkerCreatedIntegrationEvent {
  final String id;
  final String profileId;
  final String accountId;
  final String externalId;
  final String category; // activity, sleep, body, vitals, engagement
  final String type;
  final String periodicity; // daily, weekly, monthly, none
  final String aggregation; // total, average, maximum, minimum, none
  final String value;
  final String unit;
  final String valueType; // integer, float, boolean, string
  final String startDateTime;
  final String endDateTime;
  final String createdAtUtc;
  final double version;

  BiomarkerCreatedIntegrationEvent({
    required this.id,
    required this.profileId,
    required this.accountId,
    required this.externalId,
    required this.category,
    required this.type,
    required this.periodicity,
    required this.aggregation,
    required this.value,
    required this.unit,
    required this.valueType,
    required this.startDateTime,
    required this.endDateTime,
    required this.createdAtUtc,
    required this.version,
  });

  factory BiomarkerCreatedIntegrationEvent.fromJson(Map<String, dynamic> json) {
    return BiomarkerCreatedIntegrationEvent(
      id: json['id'] as String,
      profileId: json['profileId'] as String,
      accountId: json['accountId'] as String,
      externalId: json['externalId'] as String,
      category: json['category'] as String,
      type: json['type'] as String,
      periodicity: json['periodicity'] as String,
      aggregation: json['aggregation'] as String,
      value: json['value'] as String,
      unit: json['unit'] as String,
      valueType: json['valueType'] as String,
      startDateTime: json['startDateTime'] as String,
      endDateTime: json['endDateTime'] as String,
      createdAtUtc: json['createdAtUtc'] as String,
      version: (json['version'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profileId': profileId,
      'accountId': accountId,
      'externalId': externalId,
      'category': category,
      'type': type,
      'periodicity': periodicity,
      'aggregation': aggregation,
      'value': value,
      'unit': unit,
      'valueType': valueType,
      'startDateTime': startDateTime,
      'endDateTime': endDateTime,
      'createdAtUtc': createdAtUtc,
      'version': version,
    };
  }
}

class ArchetypeCreatedIntegrationEvent {
  final String id;
  final String profileId;
  final String accountId;
  final String externalId;
  final String name; // activity_level, chronotype, sleep_pattern
  final String value; // early_bird, night_owl, highly_active, etc.
  final String dataType;
  final String periodicity;
  final int ordinality;
  final String startDateTime;
  final String endDateTime;
  final String createdAtUtc;
  final double version;

  ArchetypeCreatedIntegrationEvent({
    required this.id,
    required this.profileId,
    required this.accountId,
    required this.externalId,
    required this.name,
    required this.value,
    required this.dataType,
    required this.periodicity,
    required this.ordinality,
    required this.startDateTime,
    required this.endDateTime,
    required this.createdAtUtc,
    required this.version,
  });

  factory ArchetypeCreatedIntegrationEvent.fromJson(Map<String, dynamic> json) {
    return ArchetypeCreatedIntegrationEvent(
      id: json['id'] as String,
      profileId: json['profileId'] as String,
      accountId: json['accountId'] as String,
      externalId: json['externalId'] as String,
      name: json['name'] as String,
      value: json['value'] as String,
      dataType: json['dataType'] as String,
      periodicity: json['periodicity'] as String,
      ordinality: json['ordinality'] as int,
      startDateTime: json['startDateTime'] as String,
      endDateTime: json['endDateTime'] as String,
      createdAtUtc: json['createdAtUtc'] as String,
      version: (json['version'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profileId': profileId,
      'accountId': accountId,
      'externalId': externalId,
      'name': name,
      'value': value,
      'dataType': dataType,
      'periodicity': periodicity,
      'ordinality': ordinality,
      'startDateTime': startDateTime,
      'endDateTime': endDateTime,
      'createdAtUtc': createdAtUtc,
      'version': version,
    };
  }
}

class DataLog {
  final String id;
  final String? parentId;
  final dynamic value;
  final String unit;
  final String source;
  final String recordingMethod;
  final String deviceType;
  final String startDateTime;
  final String endDateTime;
  final Map<String, dynamic> additionalProperties;

  DataLog({
    required this.id,
    this.parentId,
    required this.value,
    required this.unit,
    required this.source,
    required this.recordingMethod,
    required this.deviceType,
    required this.startDateTime,
    required this.endDateTime,
    required this.additionalProperties,
  });

  factory DataLog.fromJson(Map<String, dynamic> json) {
    return DataLog(
      id: json['id'] as String,
      parentId: json['parentId'] as String?,
      value: json['value'],
      unit: json['unit'] as String,
      source: json['source'] as String,
      recordingMethod: json['recordingMethod'] as String,
      deviceType: json['deviceType'] as String,
      startDateTime: json['startDateTime'] as String,
      endDateTime: json['endDateTime'] as String,
      additionalProperties: json['additionalProperties'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parentId': parentId,
      'value': value,
      'unit': unit,
      'source': source,
      'recordingMethod': recordingMethod,
      'deviceType': deviceType,
      'startDateTime': startDateTime,
      'endDateTime': endDateTime,
      'additionalProperties': additionalProperties,
    };
  }
}

class DataLogReceivedIntegrationEvent {
  final String logType; // activity, sleep, heart, body, energy, exercise, blood, oxygen, temperature, device
  final String dataType;
  final String profileId;
  final String accountId;
  final String externalId;
  final String receivedAtUtc;
  final List<DataLog> dataLogs;

  DataLogReceivedIntegrationEvent({
    required this.logType,
    required this.dataType,
    required this.profileId,
    required this.accountId,
    required this.externalId,
    required this.receivedAtUtc,
    required this.dataLogs,
  });

  factory DataLogReceivedIntegrationEvent.fromJson(Map<String, dynamic> json) {
    return DataLogReceivedIntegrationEvent(
      logType: json['logType'] as String,
      dataType: json['dataType'] as String,
      profileId: json['profileId'] as String,
      accountId: json['accountId'] as String,
      externalId: json['externalId'] as String,
      receivedAtUtc: json['receivedAtUtc'] as String,
      dataLogs: (json['dataLogs'] as List<dynamic>)
          .map((e) => DataLog.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'logType': logType,
      'dataType': dataType,
      'profileId': profileId,
      'accountId': accountId,
      'externalId': externalId,
      'receivedAtUtc': receivedAtUtc,
      'dataLogs': dataLogs.map((log) => log.toJson()).toList(),
    };
  }
}

/// Base webhook envelope containing event type and headers
class WebhookEvent {
  final String eventType;
  final String externalId;
  final String signature;
  final dynamic payload; // Can be any of the above event types

  WebhookEvent({
    required this.eventType,
    required this.externalId,
    required this.signature,
    required this.payload,
  });

  factory WebhookEvent.fromJson(Map<String, dynamic> json, String eventType, String externalId, String signature) {
    dynamic payload;
    
    switch (eventType) {
      case 'ScoreCreatedIntegrationEvent':
        payload = ScoreCreatedIntegrationEvent.fromJson(json);
        break;
      case 'BiomarkerCreatedIntegrationEvent':
        payload = BiomarkerCreatedIntegrationEvent.fromJson(json);
        break;
      case 'ArchetypeCreatedIntegrationEvent':
        payload = ArchetypeCreatedIntegrationEvent.fromJson(json);
        break;
      case 'DataLogReceivedIntegrationEvent':
        payload = DataLogReceivedIntegrationEvent.fromJson(json);
        break;
      default:
        payload = json;
    }

    return WebhookEvent(
      eventType: eventType,
      externalId: externalId,
      signature: signature,
      payload: payload,
    );
  }
}
