import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/models/service_model.dart';

class ServicesRepository {
  final SupabaseClient _supabaseClient;

  ServicesRepository(this._supabaseClient);

  Future<List<ServiceModel>> getFeaturedServices() async {
    final response = await _supabaseClient
        .from('services')
        .select()
        .eq('is_featured', true)
        .order('created_at', ascending: true);

    return (response as List<dynamic>)
        .map((json) => ServiceModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<ServiceModel>> getAllServices() async {
    final response = await _supabaseClient
        .from('services')
        .select()
        .order('created_at', ascending: true);

    return (response as List<dynamic>)
        .map((json) => ServiceModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
