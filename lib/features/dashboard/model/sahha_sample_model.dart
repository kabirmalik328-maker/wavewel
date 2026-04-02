class SahhaSample {
  final String id;
  final String type;
  final double value;
  final String unit;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final String source;

  SahhaSample({
    required this.id,
    required this.type,
    required this.value,
    required this.unit,
    required this.startDateTime,
    required this.endDateTime,
    required this.source,
  });

  factory SahhaSample.fromJson(Map<String, dynamic> json) {
    DateTime parseDt(dynamic v) {
      if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
      final raw = v.toString();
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

    return SahhaSample(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      value: (json['value'] is num)
          ? (json['value'] as num).toDouble()
          : double.tryParse(json['value']?.toString() ?? '') ?? 0.0,
      unit: json['unit']?.toString() ?? '',
      startDateTime: parseDt(json['startDateTime']),
      endDateTime: parseDt(json['endDateTime']),
      source: json['source']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'value': value,
    'unit': unit,
    'startDateTime': startDateTime.toIso8601String(),
    'endDateTime': endDateTime.toIso8601String(),
    'source': source,
  };
}
