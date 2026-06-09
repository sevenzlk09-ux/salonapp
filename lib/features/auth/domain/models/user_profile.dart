/// UserProfile — Represents additional user profile metadata stored in the public.profiles table
class UserProfile {
  final String id;
  final DateTime? updatedAt;
  final String fullName;
  final String phoneNumber;
  final String? avatarUrl;

  const UserProfile({
    required this.id,
    this.updatedAt,
    required this.fullName,
    required this.phoneNumber,
    this.avatarUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
      fullName: json['full_name'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'updated_at': updatedAt?.toIso8601String(),
      'full_name': fullName,
      'phone_number': phoneNumber,
      'avatar_url': avatarUrl,
    };
  }
}
