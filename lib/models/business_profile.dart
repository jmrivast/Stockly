class BusinessProfile {
  const BusinessProfile({
    this.ownerName = '',
    this.businessName = '',
    this.avatarPath,
  });

  final String ownerName;
  final String businessName;
  final String? avatarPath;

  BusinessProfile copyWith({
    String? ownerName,
    String? businessName,
    String? avatarPath,
    bool removeAvatar = false,
  }) => BusinessProfile(
    ownerName: ownerName ?? this.ownerName,
    businessName: businessName ?? this.businessName,
    avatarPath: removeAvatar ? null : avatarPath ?? this.avatarPath,
  );

  Map<String, Object?> toJson() => {
    'ownerName': ownerName,
    'businessName': businessName,
    'avatarPath': avatarPath,
  };

  factory BusinessProfile.fromJson(Map<String, dynamic> json) =>
      BusinessProfile(
        ownerName: json['ownerName'] as String? ?? '',
        businessName: json['businessName'] as String? ?? '',
        avatarPath: json['avatarPath'] as String?,
      );
}
