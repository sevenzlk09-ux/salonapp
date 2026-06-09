import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/auth_repository.dart';
import '../../domain/models/user_profile.dart';

/// Provider for the AuthRepository instance
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(Supabase.instance.client);
});

/// StreamProvider that listens to the user authentication state changes
final authStateProvider = StreamProvider<User?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.authStateChanges.map((event) => event.session?.user);
});

/// FutureProvider to fetch the current user's profile details from the public.profiles database table
final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authStateAsync = ref.watch(authStateProvider);
  
  // Wait until we have a value (loading or loaded)
  final user = authStateAsync.valueOrNull;
  if (user == null) return null;

  final authRepo = ref.watch(authRepositoryProvider);
  return await authRepo.getUserProfile(user.id);
});
