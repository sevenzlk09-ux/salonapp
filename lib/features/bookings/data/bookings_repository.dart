import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/models/booking_model.dart';
import '../domain/models/barber_model.dart';

class BookingsRepository {
  final SupabaseClient _supabaseClient;

  BookingsRepository(this._supabaseClient);

  Future<BookingModel> createBooking(BookingModel booking) async {
    final response = await _supabaseClient
        .from('bookings')
        .insert(booking.toJson())
        .select()
        .single();

    return BookingModel.fromJson(response);
  }

  Future<List<BarberModel>> getBarbers() async {
    final response = await _supabaseClient
        .from('barbers')
        .select()
        .order('name', ascending: true);

    return (response as List<dynamic>)
        .map((json) => BarberModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<BookingModel>> getUserBookings(String userId) async {
    final response = await _supabaseClient
        .from('bookings')
        .select('*, barbers(name)')
        .eq('user_id', userId)
        .order('booking_date', ascending: true)
        .order('booking_time', ascending: true);

    return (response as List<dynamic>)
        .map((json) => BookingModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> cancelBooking(String bookingId) async {
    await _supabaseClient
        .from('bookings')
        .delete()
        .eq('id', bookingId);
  }
}

