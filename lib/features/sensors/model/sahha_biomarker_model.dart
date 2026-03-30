class SahhaBiomarker {
  final String id;
  final String category;
  final String type;
  final String periodicity;
  final String aggregation;
  final String value;
  final String unit;
  final String valueType;
  final DateTime startDateTime;
  final DateTime endDateTime;

  SahhaBiomarker({
    required this.id,
    required this.category,
    required this.type,
    required this.periodicity,
    required this.aggregation,
    required this.value,
    required this.unit,
    required this.valueType,
    required this.startDateTime,
    required this.endDateTime,
  });

  factory SahhaBiomarker.fromJson(Map<String, dynamic> json) {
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

    return SahhaBiomarker(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      periodicity: json['periodicity']?.toString() ?? '',
      aggregation: json['aggregation']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      valueType: json['valueType']?.toString() ?? '',
      startDateTime: parseDt(json['startDateTime']),
      endDateTime: parseDt(json['endDateTime']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category,
    'type': type,
    'periodicity': periodicity,
    'aggregation': aggregation,
    'value': value,
    'unit': unit,
    'valueType': valueType,
    'startDateTime': startDateTime.toIso8601String(),
    'endDateTime': endDateTime.toIso8601String(),
  };
}
