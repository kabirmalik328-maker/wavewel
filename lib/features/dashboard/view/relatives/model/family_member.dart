import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';

enum HealthStatus {
  stable,
  needsAttention,
  pending,
  critical,
  declined,
  unknown;

  static HealthStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'stable':
      case 'accepted':
      case 'approved':
      case 'active':
        return HealthStatus.stable;

      case 'needs_attention':
      case 'needs attention':
      case 'attention':
      case 'warning':
        return HealthStatus.needsAttention;

      case 'pending':
        return HealthStatus.pending;

      case 'critical':
        return HealthStatus.critical;

      case 'declined':
      case 'rejected':
        return HealthStatus.declined;

      default:
        return HealthStatus.unknown;
    }
  }

  String get displayName {
    switch (this) {
      case HealthStatus.stable:
        return AppStrings.stable.tr();
      case HealthStatus.needsAttention:
        return AppStrings.attention.tr();
      case HealthStatus.pending:
        return AppStrings.pending.tr();
      case HealthStatus.critical:
        return AppStrings.critical.tr();
      case HealthStatus.declined:
        return AppStrings.declined.tr();
      case HealthStatus.unknown:
        return AppStrings.unknown.tr();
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
  final String? memberUserId;

  String get initial {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length > 1 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.trim()[0].toUpperCase();
  }

  String get relation {
    switch (relationship.toLowerCase()) {
      case 'father':
        return AppStrings.father.tr();
      case 'mother':
        return AppStrings.mother.tr();
      case 'brother':
        return AppStrings.brother.tr();
      case 'sister':
        return AppStrings.sister.tr();
      case 'son':
        return AppStrings.son.tr();
      case 'daughter':
        return AppStrings.daughter.tr();
      case 'grandfather':
        return AppStrings.grandfather.tr();
      case 'grandmother':
        return AppStrings.grandmother.tr();
      case 'spouse':
        return AppStrings.spouse.tr();
      case 'child':
        return AppStrings.child.tr();
      case 'other':
        return AppStrings.other.tr();
      default:
        return relationship;
    }
  }

  const FamilyMember({
    required this.id,
    required this.name,
    required this.relationship,
    this.avatarUrl,
    this.isActive = false,
    this.lastActive,
    this.healthScore,
    this.status = HealthStatus.unknown,
    this.memberUserId,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();

    final name =
        (json['member_name'] ?? json['full_name'] ?? json['name'] ?? '')
            .toString();

    final relationship = (json['relationship'] ?? json['relation'] ?? '')
        .toString();

    final avatar =
        (json['member_avatar_url'] ??
                json['avatar_url'] ??
                json['avatarUrl'] ??
                json['profile_image'] ??
                json['photo_url'])
            ?.toString();

    final isActive = (json['is_active'] ?? json['isActive'] ?? false) == true;

    final lastActive =
        (json['updated_at'] ?? json['last_active'] ?? json['lastActive'])
            ?.toString();

    final memberUserId = (json['member_user_id'] ?? json['relative_user_id'])
        ?.toString();

    double? healthScore;
    final hs = json['health_score'] ?? json['healthScore'];
    if (hs != null) {
      if (hs is num) {
        healthScore = hs.toDouble();
      } else if (hs is String) {
        healthScore = double.tryParse(hs);
      }
    }

    HealthStatus status;
    final rawStatus =
        json['status'] ?? json['health_status'] ?? json['healthStatus'];

    if (rawStatus != null) {
      status = HealthStatus.fromString(rawStatus.toString());
    } else if (healthScore != null) {
      status = healthScore >= 70
          ? HealthStatus.stable
          : HealthStatus.needsAttention;
    } else {
      status = HealthStatus.unknown;
    }

    final cleanedAvatar = (avatar != null && avatar.trim().isNotEmpty)
        ? avatar.trim()
        : null;

    return FamilyMember(
      id: id,
      name: name,
      relationship: relationship,
      avatarUrl: cleanedAvatar,
      isActive: isActive,
      lastActive: lastActive,
      healthScore: healthScore,
      status: status,
      memberUserId: memberUserId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'member_name': name,
      'relationship': relationship,
      'avatar_url': avatarUrl,
      'member_avatar_url': avatarUrl,
      'is_active': isActive,
      'last_active': lastActive,
      'health_score': healthScore,
      'status': status.toString().split('.').last,
      'health_status': status.toString().split('.').last,
      'member_user_id': memberUserId,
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
    String? memberUserId,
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
      memberUserId: memberUserId ?? this.memberUserId,
    );
  }

  @override
  String toString() {
    return 'FamilyMember(id=$id, name=$name, avatarUrl=$avatarUrl, status=$status, memberUserId=$memberUserId)';
  }
}
