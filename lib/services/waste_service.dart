import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/waste_log.dart';

/// Waste Service
/// Handles all database operations for waste tracking
class WasteService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get current user's ID
  String get _userId => _supabase.auth.currentUser!.id;

  // ==================== CREATE ====================
  
  /// Add a new waste log entry
  Future<WasteLog> addWasteLog(WasteLog wasteLog) async {
    try {
      final response = await _supabase
          .from('waste_logs')
          .insert(wasteLog.toJson())
          .select()
          .single();

      return WasteLog.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add waste log: $e');
    }
  }

  // ==================== READ ====================
  
  /// Get all waste logs for current user
  Future<List<WasteLog>> getAllWasteLogs() async {
    try {
      final response = await _supabase
          .from('waste_logs')
          .select()
          .eq('user_id', _userId)
          .order('date', ascending: false);

      return (response as List)
          .map((json) => WasteLog.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load waste logs: $e');
    }
  }

  /// Get waste logs for a specific date range
  Future<List<WasteLog>> getWasteLogsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabase
          .from('waste_logs')
          .select()
          .eq('user_id', _userId)
          .gte('date', startDate.toIso8601String().split('T')[0])
          .lte('date', endDate.toIso8601String().split('T')[0])
          .order('date', ascending: false);

      return (response as List)
          .map((json) => WasteLog.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load waste logs: $e');
    }
  }

  /// Get waste log for a specific date
  Future<WasteLog?> getWasteLogByDate(DateTime date) async {
    try {
      final response = await _supabase
          .from('waste_logs')
          .select()
          .eq('user_id', _userId)
          .eq('date', date.toIso8601String().split('T')[0])
          .maybeSingle();

      if (response == null) return null;
      return WasteLog.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load waste log: $e');
    }
  }

  // ==================== UPDATE ====================
  
  /// Update an existing waste log
  Future<WasteLog> updateWasteLog(WasteLog wasteLog) async {
    try {
      final response = await _supabase
          .from('waste_logs')
          .update(wasteLog.toJson())
          .eq('id', wasteLog.id!)
          .eq('user_id', _userId)
          .select()
          .single();

      return WasteLog.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update waste log: $e');
    }
  }

  // ==================== DELETE ====================
  
  /// Delete a waste log
  Future<void> deleteWasteLog(int id) async {
    try {
      await _supabase
          .from('waste_logs')
          .delete()
          .eq('id', id)
          .eq('user_id', _userId);
    } catch (e) {
      throw Exception('Failed to delete waste log: $e');
    }
  }

  // ==================== STATISTICS ====================

  /// Get total waste for current week
  Future<double> getWeeklyTotal() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final logs = await getWasteLogsByDateRange(
      startDate: startOfWeek,
      endDate: endOfWeek,
    );

    // Calculate total by summing all totalKg values
    double total = 0.0;
    for (var log in logs) {
      total += log.totalKg;
    }
    return total;
  }

  /// Get total waste for current month
  Future<double> getMonthlyTotal() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final logs = await getWasteLogsByDateRange(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );

    // Calculate total by summing all totalKg values
    double total = 0.0;
    for (var log in logs) {
      total += log.totalKg;
    }
    return total;
  }
}