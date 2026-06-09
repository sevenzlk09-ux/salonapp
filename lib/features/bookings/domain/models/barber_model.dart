class BarberModel {
  final String id;
  final String name;
  final String specialization;
  final double rating;
  final String avatarUrl;

  BarberModel({
    required this.id,
    required this.name,
    required this.specialization,
    required this.rating,
    required this.avatarUrl,
  });

  factory BarberModel.fromJson(Map<String, dynamic> json) {
    return BarberModel(
      id: json['id'] as String,
      name: json['name'] as String,
      specialization: json['specialization'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      avatarUrl: json['avatar_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialization': specialization,
      'rating': rating,
      'avatar_url': avatarUrl,
    };
  }
}
