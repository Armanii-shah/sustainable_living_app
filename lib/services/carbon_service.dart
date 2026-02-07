import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/carbon_log.dart';

/// Carbon Service
/// Handles all database operations for carbon tracking
class CarbonService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get current user's ID
  String get _userId => _supabase.auth.currentUser!.id;

  // ==================== CREATE ====================
  
  /// Add a new carbon log entry
  Future<CarbonLog> addCarbonLog(CarbonLog carbonLog) async {
    try {
      final response = await _supabase
          .from('carbon_logs')
          .insert(carbonLog.toJson())
          .select()
          .single();

      return CarbonLog.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add carbon log: $e');
    }
  }

  // ==================== READ ====================
  
  /// Get all carbon logs for current user
  Future<List<CarbonLog>> getAllCarbonLogs() async {
    try {
      final response = await _supabase
          .from('carbon_logs')
          .select()
          .eq('user_id', _userId)
          .order('date', ascending: false);

      return (response as List)
          .map((json) => CarbonLog.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load carbon logs: $e');
    }
  }

  /// Get carbon logs for a specific date range
  Future<List<CarbonLog>> getCarbonLogsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabase
          .from('carbon_logs')
          .select()
          .eq('user_id', _userId)
          .gte('date', startDate.toIso8601String().split('T')[0])
          .lte('date', endDate.toIso8601String().split('T')[0])
          .order('date', ascending: false);

      return (response as List)
          .map((json) => CarbonLog.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load carbon logs: $e');
    }
  }

  /// Get carbon log for a specific date
  Future<CarbonLog?> getCarbonLogByDate(DateTime date) async {
    try {
      final response = await _supabase
          .from('carbon_logs')
          .select()
          .eq('user_id', _userId)
          .eq('date', '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}')
          .maybeSingle();

      if (response == null) return null;
      return CarbonLog.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load carbon log: $e');
    }
  }

  // ==================== UPDATE ====================
  
  /// Update an existing carbon log
  Future<CarbonLog> updateCarbonLog(CarbonLog carbonLog) async {
    try {
      final response = await _supabase
          .from('carbon_logs')
          .update(carbonLog.toJson())
          .eq('id', carbonLog.id!)
          .eq('user_id', _userId)
          .select()
          .single();

      return CarbonLog.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update carbon log: $e');
    }
  }

  // ==================== DELETE ====================
  
  /// Delete a carbon log
  Future<void> deleteCarbonLog(int id) async {
    try {
      await _supabase
          .from('carbon_logs')
          .delete()
          .eq('id', id)
          .eq('user_id', _userId);
    } catch (e) {
      throw Exception('Failed to delete carbon log: $e');
    }
  }

  // ==================== STATISTICS ====================
  
  /// Get total carbon for current week
  Future<double> getWeeklyTotal() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final logs = await getCarbonLogsByDateRange(
      startDate: startOfWeek,
      endDate: endOfWeek,
    );

    // Calculate total
    double total = 0.0;
    for (var log in logs) {
      total += log.totalKg;
    }
    return total;
  }

  /// Get total carbon for current month
  Future<double> getMonthlyTotal() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final logs = await getCarbonLogsByDateRange(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );

    // Calculate total
    double total = 0.0;
    for (var log in logs) {
      total += log.totalKg;
    }
    return total;
  }

  /// Get breakdown by category for current month
  Future<Map<String, double>> getMonthlyBreakdown() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final logs = await getCarbonLogsByDateRange(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );

    double transport = 0.0;
    double energy = 0.0;
    double food = 0.0;

    for (var log in logs) {
      transport += log.transportKg;
      energy += log.energyKg;
      food += log.foodKg;
    }

    return {
      'transport': transport,
      'energy': energy,
      'food': food,
    };
  }
}


// ```

// ---

// ## ✅ **Files Created:**
// ```
// lib/
// ├── models/
// │   ├── article.dart ✅
// │   ├── waste_log.dart ✅
// │   └── carbon_log.dart ✅ (NEW)
// ├── services/
// │   ├── auth_service.dart ✅
// │   ├── article_service.dart ✅
// │   ├── waste_service.dart ✅
// │   └── carbon_service.dart ✅ (NEW)