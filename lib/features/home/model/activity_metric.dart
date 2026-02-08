class ActivityMetric {
  final String label;
  final String value;
  final String? unit;
  final String? target;
  final String iconType;

  ActivityMetric({
    required this.label,
    required this.value,
    this.unit,
    this.target,
    required this.iconType,
  });
}
