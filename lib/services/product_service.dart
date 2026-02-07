import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

/// Product Service
/// Handles all database operations for eco-friendly products
class ProductService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==================== READ OPERATIONS ====================
  
  /// Get all products
  Future<List<Product>> getAllProducts() async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  /// Get products by category
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .eq('category', category)
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load products by category: $e');
    }
  }

  /// Search products by name or description
  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .or('name.ilike.%$query%,description.ilike.%$query%')
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }

  /// Get single product by ID
  Future<Product> getProductById(int id) async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .eq('id', id)
          .single();

      return Product.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }

  /// Get all unique categories
  Future<List<String>> getCategories() async {
    try {
      final response = await _supabase
          .from('products')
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

  /// Get top rated products
  Future<List<Product>> getTopRatedProducts({int limit = 5}) async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .gte('rating', 4.5)
          .order('rating', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load top rated products: $e');
    }
  }

  /// Get products by price range
  Future<List<Product>> getProductsByPriceRange({
    required double minPrice,
    required double maxPrice,
  }) async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .gte('price', minPrice)
          .lte('price', maxPrice)
          .order('price', ascending: true);

      return (response as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load products by price range: $e');
    }
  }

  // ==================== STATISTICS ====================
  

  /// Get total product count
Future<int> getTotalProductCount() async {
  try {
    final products = await getAllProducts();
    return products.length;
  } catch (e) {
    throw Exception('Failed to get product count: $e');
  }
}

  /// Get average rating
  Future<double> getAverageRating() async {
    try {
      final products = await getAllProducts();
      
      if (products.isEmpty) return 0.0;

      final totalRating = products.fold<double>(
        0.0,
        (sum, product) => sum + product.rating,
      );

      return totalRating / products.length;
    } catch (e) {
      throw Exception('Failed to calculate average rating: $e');
    }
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
// │   ├── carbon_log.dart ✅
// │   └── product.dart ✅ (NEW)
// ├── services/
// │   ├── auth_service.dart ✅
// │   ├── article_service.dart ✅
// │   ├── waste_service.dart ✅
// │   ├── carbon_service.dart ✅
// │   └── product_service.dart ✅ (NEW)