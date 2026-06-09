class BookingModel {
  final String? id;
  final String? userId;
  final String clientName;
  final String clientPhone;
  final String serviceName;
  final int servicePrice;
  final DateTime bookingDate;
  final String bookingTime;
  final String? notes;
  final DateTime? createdAt;
  final String? barberId;
  final String? barberName;

  BookingModel({
    this.id,
    this.userId,
    required this.clientName,
    required this.clientPhone,
    required this.serviceName,
    required this.servicePrice,
    required this.bookingDate,
    required this.bookingTime,
    this.notes,
    this.createdAt,
    this.barberId,
    this.barberName,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Extract barber name from joined relation response if present
    final barberData = json['barbers'] as Map<String, dynamic>?;
    final parsedBarberName = barberData?['name'] as String?;

    return BookingModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      clientName: json['client_name'] as String,
      clientPhone: json['client_phone'] as String,
      serviceName: json['service_name'] as String,
      servicePrice: json['service_price'] as int,
      bookingDate: DateTime.parse(json['booking_date'] as String),
      bookingTime: json['booking_time'] as String,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      barberId: json['barber_id'] as String?,
      barberName: parsedBarberName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'client_name': clientName,
      'client_phone': clientPhone,
      'service_name': serviceName,
      'service_price': servicePrice,
      'booking_date': bookingDate.toIso8601String().split('T')[0], // YYYY-MM-DD
      'booking_time': bookingTime,
      'notes': notes,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      'barber_id': barberId,
    };
  }
}

