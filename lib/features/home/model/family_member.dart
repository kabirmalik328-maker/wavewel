enum HealthStatus {
  stable,
  needsAttention,
  critical,
  unknown;

  static HealthStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'stable':
        return HealthStatus.stable;
      case 'needs_attention':
      case 'needs attention':
      case 'attention':
        return HealthStatus.needsAttention;
      case 'critical':
        return HealthStatus.critical;
      default:
        return HealthStatus.unknown;
    }
  }

  String get displayName {
    switch (this) {
      case HealthStatus.stable:
        return 'Stable';
      case HealthStatus.needsAttention:
        return 'Needs Attention';
      case HealthStatus.critical:
        return 'Critical';
      case HealthStatus.unknown:
        return 'Unknown';
    }
  }
}

class FamilyMember {
  final String id;
  final String name;
  final String relationship;
  final String? avatarUrl;
  final bool isActive;
  final String? lastActive;
  final double? healthScore;
  final HealthStatus status;

  String get initial {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  String get relation {
    switch (relationship.toLowerCase()) {
      case 'father':
        return 'Father';
      case 'mother':
        return 'Mother';
      case 'brother':
        return 'Brother';
      case 'sister':
        return 'Sister';
      case 'son':
        return 'Son';
      case 'daughter':
        return 'Daughter';
      case 'grandfather':
        return 'Grandpa';
      case 'grandmother':
        return 'Grandma';
      default:
        return relationship;
    }
  }

  FamilyMember({
    required this.id,
    required this.name,
    required this.relationship,
    this.avatarUrl,
    this.isActive = false,
    this.lastActive,
    this.healthScore,
    this.status = HealthStatus.unknown,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      relationship: json['relationship'] ?? '',
      avatarUrl: json['avatar_url'],
      isActive: json['is_active'] ?? false,
      lastActive: json['last_active'],
      healthScore: json['health_score'] != null 
          ? (json['health_score'] as num).toDouble() 
          : null,
      status: HealthStatus.fromString(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'relationship': relationship,
      'avatar_url': avatarUrl,
      'is_active': isActive,
      'last_active': lastActive,
      'health_score': healthScore,
      'status': status.toString().split('.').last,
    };
  }

  FamilyMember copyWith({
    String? id,
    String? name,
    String? relationship,
    String? avatarUrl,
    bool? isActive,
    String? lastActive,
    double? healthScore,
    HealthStatus? status,
  }) {
    return FamilyMember(
      id: id ?? this.id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isActive: isActive ?? this.isActive,
      lastActive: lastActive ?? this.lastActive,
      healthScore: healthScore ?? this.healthScore,
      status: status ?? this.status,
    );
  }
}