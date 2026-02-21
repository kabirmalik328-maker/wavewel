import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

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
        return AppStrings.stable.tr();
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
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length > 1 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
  }

  String get relation {
    switch (relationship.toLowerCase()) {
      case 'father':
        return 'Father';
      case 'mother':
        return AppStrings.mother.tr();
      case 'brother':
        return AppStrings.brother.tr();
      case 'sister':
        return AppStrings.sister.tr();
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

  const FamilyMember({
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
    final id = (json['id'] ?? '').toString();

    
    final name = (json['member_name'] ?? json[AppStrings.fullName.tr()] ?? json['name'] ?? '').toString();

    final relationship = (json[AppStrings.relationship.tr()] ?? '').toString();

    
    final avatar = (json['avatar_url'] ??
            json['avatarUrl'] ??
            json['profile_image'] ??
            json['photo_url'])
        ?.toString();

    final isActive = (json['is_active'] ?? json['isActive'] ?? false) == true;

    final lastActive =
        (json['updated_at'] ?? json['last_active'] ?? json['lastActive'])?.toString();

    double? healthScore;
    final hs = json[AppStrings.healthScore.tr()];
    if (hs != null) {
      if (hs is num) {
        healthScore = hs.toDouble();
      } else if (hs is String) {
        healthScore = double.tryParse(hs);
      }
    }

    
    HealthStatus status;
    if (healthScore != null) {
      status = healthScore >= 70 ? HealthStatus.stable : HealthStatus.needsAttention;
    } else {
      final raw = json['status'] ?? json['health_status'] ?? json['healthStatus'];
      status = HealthStatus.fromString(raw?.toString());
    }

    final cleanedAvatar =
        (avatar != null && avatar.trim().isNotEmpty) ? avatar.trim() : null;

    return FamilyMember(
      id: id,
      name: name,
      relationship: relationship,
      avatarUrl: cleanedAvatar,
      isActive: isActive,
      lastActive: lastActive,
      healthScore: healthScore,
      status: status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'member_name': name,
      AppStrings.relationship.tr(): relationship,
      'avatar_url': avatarUrl,
      'is_active': isActive,
      'last_active': lastActive,
      AppStrings.healthScore.tr(): healthScore,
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

  @override
  String toString() {
    return 'FamilyMember(id=$id, name=$name, avatarUrl=$avatarUrl, status=$status)';
  }
}