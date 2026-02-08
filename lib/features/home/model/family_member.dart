class FamilyMember {
  final String id;
  final String name;
  final String initial;
  final String relation;
  final HealthStatus status;

  FamilyMember({
    required this.id,
    required this.name,
    required this.initial,
    required this.relation,
    required this.status,
  });
}

enum HealthStatus {
  stable,
  needsAttention,
  critical,
}
