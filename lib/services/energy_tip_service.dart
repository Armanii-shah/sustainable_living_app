import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/energy_tip.dart';

/// Energy Tip Service
/// Handles all database operations for energy conservation tips
class EnergyTipService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==================== READ OPERATIONS ====================

  /// Get all energy tips
  Future<List<EnergyTip>> getAllTips() async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .order('annual_savings', ascending: false);

      return (response as List)
          .map((json) => EnergyTip.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load energy tips: $e');
    }
  }

  /// Get tips by category
  Future<List<EnergyTip>> getTipsByCategory(String category) async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .eq('category', category)
          .order('annual_savings', ascending: false);

      return (response as List)
          .map((json) => EnergyTip.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load tips by category: $e');
    }
  }

  /// Get tips by difficulty
  Future<List<EnergyTip>> getTipsByDifficulty(String difficulty) async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .eq('difficulty', difficulty)
          .order('annual_savings', ascending: false);

      return (response as List)
          .map((json) => EnergyTip.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load tips by difficulty: $e');
    }
  }

  /// Get tips by impact level
  Future<List<EnergyTip>> getTipsByImpact(String impactLevel) async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .eq('impact_level', impactLevel)
          .order('annual_savings', ascending: false);

      return (response as List)
          .map((json) => EnergyTip.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load tips by impact: $e');
    }
  }

  /// Search tips by title or description
  Future<List<EnergyTip>> searchTips(String query) async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .or('title.ilike.%$query%,short_description.ilike.%$query%')
          .order('annual_savings', ascending: false);

      return (response as List)
          .map((json) => EnergyTip.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search tips: $e');
    }
  }

  /// Get single tip by ID
  Future<EnergyTip> getTipById(int id) async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .eq('id', id)
          .single();

      return EnergyTip.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load tip: $e');
    }
  }

  /// Get all unique categories
  Future<List<String>> getCategories() async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select('category')
          .order('category');

      // Extract unique categories
      final categories = (response as List)
          .map((item) => item['category'] as String)
          .toSet()
          .toList();

      return categories;
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  /// Get high-savings tips (>$100/year)
  Future<List<EnergyTip>> getHighSavingsTips() async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .gte('annual_savings', 100)
          .order('annual_savings', ascending: false);

      return (response as List)
          .map((json) => EnergyTip.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load high savings tips: $e');
    }
  }

  /// Get easy tips (quick wins)
  Future<List<EnergyTip>> getEasyTips() async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .eq('difficulty', 'Easy')
          .order('annual_savings', ascending: false);

      return (response as List)
          .map((json) => EnergyTip.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load easy tips: $e');
    }
  }

  /// Get high impact tips
  Future<List<EnergyTip>> getHighImpactTips() async {
    try {
      final response = await _supabase
          .from('energy_tips')
          .select()
          .eq('impact_level', 'High')
          .order('annual_savings', ascending: false);

      return (response as List)
          .map((json) => EnergyTip.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load high impact tips: $e');
    }
  }

  // ==================== STATISTICS ====================

  /// Get total tip count
  Future<int> getTotalTipCount() async {
    try {
      final tips = await getAllTips();
      return tips.length;
    } catch (e) {
      throw Exception('Failed to get tip count: $e');
    }
  }

  /// Calculate total potential annual savings
  Future<double> getTotalPotentialSavings() async {
    try {
      final tips = await getAllTips();

      if (tips.isEmpty) return 0.0;

      return tips.fold<double>(
        0.0,
        (sum, tip) => sum + tip.annualSavings,
      );
    } catch (e) {
      throw Exception('Failed to calculate total savings: $e');
    }
  }

  /// Calculate total potential carbon reduction
  Future<double> getTotalCarbonReduction() async {
    try {
      final tips = await getAllTips();

      if (tips.isEmpty) return 0.0;

      return tips.fold<double>(
        0.0,
        (sum, tip) => sum + tip.carbonReduction,
      );
    } catch (e) {
      throw Exception('Failed to calculate carbon reduction: $e');
    }
  }

  /// Get average savings per tip
  Future<double> getAverageSavings() async {
    try {
      final tips = await getAllTips();

      if (tips.isEmpty) return 0.0;

      final totalSavings = tips.fold<double>(
        0.0,
        (sum, tip) => sum + tip.annualSavings,
      );

      return totalSavings / tips.length;
    } catch (e) {
      throw Exception('Failed to calculate average savings: $e');
    }
  }
}
