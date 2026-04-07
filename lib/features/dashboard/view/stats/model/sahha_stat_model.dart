class SahhaStat {
  final String id;
  final String type;
  final double value;
  final String unit;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final List<String> sources;

  SahhaStat({
    required this.id,
    required this.type,
    required this.value,
    required this.unit,
    required this.startDateTime,
    required this.endDateTime,
    required this.sources,
  });

  factory SahhaStat.fromJson(Map<String, dynamic> json) {
    DateTime parseDt(dynamic v) {
      if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
      final raw = v.toString();
      // Handle strings like 2024-03-30T10:00:00Z[UTC] from Android ZonedDateTime serializer
      final cleaned = raw.replaceAll(RegExp(r"\[.*\]"), '');
      try {
        return DateTime.parse(cleaned);
      } catch (_) {
        try {
          return DateTime.fromMillisecondsSinceEpoch(int.parse(raw));
        } catch (_) {
          return DateTime.fromMillisecondsSinceEpoch(0);
        }
      }
    }

    List<String> parseSources(dynamic v) {
      if (v == null) return <String>[];
      if (v is List) return v.map((e) => e.toString()).toList();
      return [v.toString()];
    }

    return SahhaStat(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      value: (json['value'] is num)
          ? (json['value'] as num).toDouble()
          : double.tryParse(json['value']?.toString() ?? '') ?? 0.0,
      unit: json['unit']?.toString() ?? '',
      startDateTime: parseDt(json['startDateTime']),
      endDateTime: parseDt(json['endDateTime']),
      sources: parseSources(json['sources']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'value': value,
    'unit': unit,
    'startDateTime': startDateTime.toIso8601String(),
    'endDateTime': endDateTime.toIso8601String(),
    'sources': sources,
  };
}
