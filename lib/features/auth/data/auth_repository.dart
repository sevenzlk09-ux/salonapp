import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/models/user_profile.dart';

class AuthRepository {
  final SupabaseClient _supabaseClient;

  AuthRepository(this._supabaseClient);

  /// Get the currently active Supabase User (if any)
  User? get currentUser => _supabaseClient.auth.currentUser;

  /// Stream of authentication state changes
  Stream<AuthState> get authStateChanges => _supabaseClient.auth.onAuthStateChange;

  /// Sign Up a new user with email and password, saving metadata for the profiles trigger
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
  }) async {
    return await _supabaseClient.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'phone_number': phoneNumber,
      },
    );
  }

  /// Sign In an existing user with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabaseClient.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign Out the current user
  Future<void> signOut() async {
    await _supabaseClient.auth.signOut();
  }

  /// Fetch additional profile data from the public.profiles table
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final response = await _supabaseClient
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) return null;
      return UserProfile.fromJson(response);
    } catch (e) {
      // Return null on failure (e.g. if profile doesn't exist yet)
      return null;
    }
  }
}
