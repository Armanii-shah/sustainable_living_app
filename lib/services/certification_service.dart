import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/certification.dart';

/// Certification Service
/// Handles all database operations for green certifications
class CertificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==================== READ OPERATIONS ====================

  /// Get all certifications
  Future<List<Certification>> getAllCertifications() async {
    try {
      final response = await _supabase
          .from('certifications')
          .select()
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Certification.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load certifications: $e');
    }
  }

  /// Get certifications by category
  Future<List<Certification>> getCertificationsByCategory(
      String category) async {
    try {
      final response = await _supabase
          .from('certifications')
          .select()
          .eq('category', category)
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Certification.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load certifications by category: $e');
    }
  }

  /// Search certifications by name or description
  Future<List<Certification>> searchCertifications(String query) async {
    try {
      final response = await _supabase
          .from('certifications')
          .select()
          .or('name.ilike.%$query%,short_description.ilike.%$query%')
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Certification.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search certifications: $e');
    }
  }

  /// Get single certification by ID
  Future<Certification> getCertificationById(int id) async {
    try {
      final response = await _supabase
          .from('certifications')
          .select()
          .eq('id', id)
          .single();

      return Certification.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load certification: $e');
    }
  }

  /// Get all unique categories
  Future<List<String>> getCategories() async {
    try {
      final response = await _supabase
          .from('certifications')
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

  /// Get top rated certifications
  Future<List<Certification>> getTopRatedCertifications({
    int limit = 5,
  }) async {
    try {
      final response = await _supabase
          .from('certifications')
          .select()
          .gte('rating', 4.5)
          .order('rating', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => Certification.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load top rated certifications: $e');
    }
  }

  /// Get certifications for specific product type
  Future<List<Certification>> getCertificationsForProduct(
      String productType) async {
    try {
      final response = await _supabase
          .from('certifications')
          .select()
          .ilike('common_products', '%$productType%')
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Certification.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load certifications for product: $e');
    }
  }

  // ==================== STATISTICS ====================

  /// Get total certification count
  Future<int> getTotalCertificationCount() async {
    try {
      final certifications = await getAllCertifications();
      return certifications.length;
    } catch (e) {
      throw Exception('Failed to get certification count: $e');
    }
  }

  /// Get average rating
  Future<double> getAverageRating() async {
    try {
      final certifications = await getAllCertifications();

      if (certifications.isEmpty) return 0.0;

      final totalRating = certifications.fold<double>(
        0.0,
        (sum, cert) => sum + cert.rating,
      );

      return totalRating / certifications.length;
    } catch (e) {
      throw Exception('Failed to calculate average rating: $e');
    }
  }
}


// ```

// ---

// ## ✅ Files Created:
// ```
// lib/
// ├── models/
// │   ├── article.dart ✅
// │   ├── waste_log.dart ✅
// │   ├── carbon_log.dart ✅
// │   ├── product.dart ✅
// │   ├── recipe.dart ✅
// │   └── certification.dart ✅ (NEW)
// ├── services/
// │   ├── auth_service.dart ✅
// │   ├── article_service.dart ✅
// │   ├── waste_service.dart ✅
// │   ├── carbon_service.dart ✅
// │   ├── product_service.dart ✅
// │   ├── recipe_service.dart ✅
// │   └── certification_service.dart ✅ (NEW)