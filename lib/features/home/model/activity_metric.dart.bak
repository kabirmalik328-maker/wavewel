class ActivityMetric {
  final String label;
  final String value;
  final String unit;
  final String iconType;

  ActivityMetric({
    required this.label,
    required this.value,
    required this.unit,
    required this.iconType,
  });

  ActivityMetric copyWith({
    String? label,
    String? value,
    String? unit,
    String? iconType,
  }) {
    return ActivityMetric(
      label: label ?? this.label,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      iconType: iconType ?? this.iconType,
    );
  }

  factory ActivityMetric.fromJson(Map<String, dynamic> json) {
    return ActivityMetric(
      label: json['label'] ?? '',
      value: json['value'] ?? '--',
      unit: json['unit'] ?? '',
      iconType: json['iconType'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
      'unit': unit,
      'iconType': iconType,
    };
  }
}