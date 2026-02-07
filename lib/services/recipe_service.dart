import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/recipe.dart';

/// Recipe Service
/// Handles all database operations for sustainable recipes
class RecipeService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==================== READ OPERATIONS ====================
  
  /// Get all recipes
  Future<List<Recipe>> getAllRecipes() async {
    try {
      final response = await _supabase
          .from('recipes')
          .select()
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load recipes: $e');
    }
  }

  /// Get recipes by diet type
  Future<List<Recipe>> getRecipesByDietType(String dietType) async {
    try {
      final response = await _supabase
          .from('recipes')
          .select()
          .eq('diet_type', dietType)
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load recipes by diet type: $e');
    }
  }

  /// Get recipes by category
  Future<List<Recipe>> getRecipesByCategory(String category) async {
    try {
      final response = await _supabase
          .from('recipes')
          .select()
          .eq('category', category)
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load recipes by category: $e');
    }
  }

  /// Search recipes by title or ingredients
  Future<List<Recipe>> searchRecipes(String query) async {
    try {
      final response = await _supabase
          .from('recipes')
          .select()
          .or('title.ilike.%$query%,ingredients.ilike.%$query%')
          .order('rating', ascending: false);

      return (response as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search recipes: $e');
    }
  }

  /// Get single recipe by ID
  Future<Recipe> getRecipeById(int id) async {
    try {
      final response = await _supabase
          .from('recipes')
          .select()
          .eq('id', id)
          .single();

      return Recipe.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load recipe: $e');
    }
  }

  /// Get all unique diet types
  Future<List<String>> getDietTypes() async {
    try {
      final response = await _supabase
          .from('recipes')
          .select('diet_type')
          .order('diet_type');

      // Extract unique diet types
      final dietTypes = (response as List)
          .map((item) => item['diet_type'] as String)
          .toSet()
          .toList();

      return dietTypes;
    } catch (e) {
      throw Exception('Failed to load diet types: $e');
    }
  }

  /// Get all unique categories
  Future<List<String>> getCategories() async {
    try {
      final response = await _supabase
          .from('recipes')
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

  /// Get recipes by cooking time
  Future<List<Recipe>> getRecipesByTime({
    required int maxMinutes,
  }) async {
    try {
      final response = await _supabase
          .from('recipes')
          .select()
          .lte('cooking_time', maxMinutes)
          .order('cooking_time', ascending: true);

      return (response as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load recipes by time: $e');
    }
  }

  /// Get low-carbon recipes (carbon footprint < 1kg)
  Future<List<Recipe>> getLowCarbonRecipes() async {
    try {
      final response = await _supabase
          .from('recipes')
          .select()
          .lt('carbon_kg', 1.0)
          .order('carbon_kg', ascending: true);

      return (response as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load low-carbon recipes: $e');
    }
  }

  /// Get top rated recipes
  Future<List<Recipe>> getTopRatedRecipes({int limit = 5}) async {
    try {
      final response = await _supabase
          .from('recipes')
          .select()
          .gte('rating', 4.5)
          .order('rating', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => Recipe.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load top rated recipes: $e');
    }
  }

  // ==================== STATISTICS ====================
  
  /// Get total recipe count
  Future<int> getTotalRecipeCount() async {
    try {
      final recipes = await getAllRecipes();
      return recipes.length;
    } catch (e) {
      throw Exception('Failed to get recipe count: $e');
    }
  }

  /// Get average carbon footprint
  Future<double> getAverageCarbonFootprint() async {
    try {
      final recipes = await getAllRecipes();
      
      if (recipes.isEmpty) return 0.0;

      final totalCarbon = recipes.fold<double>(
        0.0,
        (sum, recipe) => sum + recipe.carbonKg,
      );

      return totalCarbon / recipes.length;
    } catch (e) {
      throw Exception('Failed to calculate average carbon footprint: $e');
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
// │   ├── product.dart ✅
// │   └── recipe.dart ✅ (NEW)
// ├── services/
// │   ├── auth_service.dart ✅
// │   ├── article_service.dart ✅
// │   ├── waste_service.dart ✅
// │   ├── carbon_service.dart ✅
// │   ├── product_service.dart ✅
// │   └── recipe_service.dart ✅ (NEW)