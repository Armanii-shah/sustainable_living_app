import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/eco_travel.dart';

/// Eco-Travel Service
/// Handles all database operations for eco-friendly travel options
class EcoTravelService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==================== READ OPERATIONS ====================
  
  /// Get all eco-travel options
  Future<List<EcoTravel>> getAllOptions() async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select()
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => EcoTravel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load eco-travel options: $e');
    }
  }

  /// Get options by type
  Future<List<EcoTravel>> getOptionsByType(String type) async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select()
          .eq('type', type)
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => EcoTravel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load options by type: $e');
    }
  }

  /// Get options by country
  Future<List<EcoTravel>> getOptionsByCountry(String country) async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select()
          .eq('country', country)
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => EcoTravel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load options by country: $e');
    }
  }

  /// Search options by name or location
  Future<List<EcoTravel>> searchOptions(String query) async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select()
          .or('name.ilike.%$query%,location.ilike.%$query%,country.ilike.%$query%')
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => EcoTravel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search options: $e');
    }
  }

  /// Get single option by ID
  Future<EcoTravel> getOptionById(int id) async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select()
          .eq('id', id)
          .single();

      return EcoTravel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load eco-travel option: $e');
    }
  }

  /// Get all unique types
  Future<List<String>> getTypes() async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select('type')
          .order('type');

      // Extract unique types
      final types = (response as List)
          .map((item) => item['type'] as String)
          .toSet()
          .toList();

      return types;
    } catch (e) {
      throw Exception('Failed to load types: $e');
    }
  }

  /// Get all unique countries
  Future<List<String>> getCountries() async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select('country')
          .order('country');

      // Extract unique countries
      final countries = (response as List)
          .map((item) => item['country'] as String)
          .toSet()
          .toList();

      return countries;
    } catch (e) {
      throw Exception('Failed to load countries: $e');
    }
  }

  /// Get options by carbon impact
  Future<List<EcoTravel>> getOptionsByCarbonImpact(String impact) async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select()
          .eq('carbon_impact', impact)
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => EcoTravel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load options by carbon impact: $e');
    }
  }

  /// Get top rated options
  Future<List<EcoTravel>> getTopRatedOptions({int limit = 5}) async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select()
          .gte('rating', 4.5)
          .order('rating', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => EcoTravel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load top rated options: $e');
    }
  }

  /// Get low carbon options
  Future<List<EcoTravel>> getLowCarbonOptions() async {
    try {
      final response = await _supabase
          .from('eco_travel')
          .select()
          .inFilter('carbon_impact', ['Very Low', 'Low'])
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => EcoTravel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load low carbon options: $e');
    }
  }

  // ==================== STATISTICS ====================
  
  /// Get total option count
  Future<int> getTotalCount() async {
    try {
      final options = await getAllOptions();
      return options.length;
    } catch (e) {
      throw Exception('Failed to get option count: $e');
    }
  }
}
