import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/services_repository.dart';
import '../../domain/models/service_model.dart';

// Provider for the repository
final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository(Supabase.instance.client);
});

// FutureProvider to fetch featured services
final featuredServicesProvider = FutureProvider<List<ServiceModel>>((ref) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return repository.getFeaturedServices();
});

// FutureProvider to fetch all services
final allServicesProvider = FutureProvider<List<ServiceModel>>((ref) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return repository.getAllServices();
});
