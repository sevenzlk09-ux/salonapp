class ServiceModel {
  final String id;
  final String name;
  final int priceDollars;
  final int durationMinutes;
  final String imageUrl;
  final bool isFeatured;

  ServiceModel({
    required this.id,
    required this.name,
    required this.priceDollars,
    required this.durationMinutes,
    required this.imageUrl,
    required this.isFeatured,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      priceDollars: json['price_dollars'] as int,
      durationMinutes: json['duration_minutes'] as int,
      imageUrl: json['image_url'] as String,
      isFeatured: json['is_featured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price_dollars': priceDollars,
      'duration_minutes': durationMinutes,
      'image_url': imageUrl,
      'is_featured': isFeatured,
    };
  }
}
