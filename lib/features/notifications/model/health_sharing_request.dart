class HealthSharingRequest {
  final String id;
  final String requesterName;
  final String requesterAfiaId;
  final String relationship;
  final List<String> permissions;
  final String privacyNote;
  final String? requesterAvatar;
  final String? requesterId;
  final String? agreementId;

  HealthSharingRequest({
    required this.id,
    required this.requesterName,
    required this.requesterAfiaId,
    required this.relationship,
    required this.permissions,
    required this.privacyNote,
    this.requesterAvatar,
    this.requesterId,
    this.agreementId,
  });
}
