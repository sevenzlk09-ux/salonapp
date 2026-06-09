import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/bookings_repository.dart';
import '../../domain/models/booking_model.dart';
import '../../domain/models/barber_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository(Supabase.instance.client);
});

final userBookingsProvider = FutureProvider.autoDispose<List<BookingModel>>((ref) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  ref.watch(authStateProvider); // watch for auth state changes
  final activeUser = Supabase.instance.client.auth.currentUser;
  if (activeUser == null) {
    return [];
  }
  return repository.getUserBookings(activeUser.id);
});

final barbersListProvider = FutureProvider.autoDispose<List<BarberModel>>((ref) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return repository.getBarbers();
});

