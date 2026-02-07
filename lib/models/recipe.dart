/// Recipe Model
/// Represents a sustainable recipe
class Recipe {
  final int id;                     // Unique recipe ID
  final String title;               // Recipe name
  final String description;         // Short description
  final String dietType;            // Vegan, Vegetarian, etc.
  final int cookingTime;            // Time in minutes
  final String difficulty;          // Easy, Medium, Hard
  final int servings;               // Number of servings
  final double carbonKg;            // Carbon footprint in kg CO₂
  final String ingredients;         // Comma-separated ingredients
  final String instructions;        // Step-by-step instructions
  final String? imageUrl;           // Recipe image URL (optional)
  final double rating;              // Star rating (0-5)
  final String category;            // Main Course, Soup, Dessert, etc.
  final DateTime createdAt;         // When recipe was added

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.dietType,
    required this.cookingTime,
    required this.difficulty,
    required this.servings,
    required this.carbonKg,
    required this.ingredients,
    required this.instructions,
    this.imageUrl,
    required this.rating,
    required this.category,
    required this.createdAt,
  });

  /// Convert JSON from Supabase to Recipe object
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      dietType: json['diet_type'] as String,
      cookingTime: json['cooking_time'] as int,
      difficulty: json['difficulty'] as String,
      servings: json['servings'] as int,
      carbonKg: (json['carbon_kg'] as num).toDouble(),
      ingredients: json['ingredients'] as String,
      instructions: json['instructions'] as String,
      imageUrl: json['image_url'] as String?,
      rating: (json['rating'] as num).toDouble(),
      category: json['category'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert Recipe object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'diet_type': dietType,
      'cooking_time': cookingTime,
      'difficulty': difficulty,
      'servings': servings,
      'carbon_kg': carbonKg,
      'ingredients': ingredients,
      'instructions': instructions,
      'image_url': imageUrl,
      'rating': rating,
      'category': category,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Get ingredients as a list
  List<String> getIngredientsList() {
    return ingredients.split(',').map((e) => e.trim()).toList();
  }

  /// Get instructions as a list of steps
  List<String> getInstructionsList() {
    return instructions
        .split(RegExp(r'\d+\.'))
        .where((step) => step.trim().isNotEmpty)
        .map((step) => step.trim())
        .toList();
  }

  /// Get difficulty icon
  String getDifficultyIcon() {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return '⭐';
      case 'medium':
        return '⭐⭐';
      case 'hard':
        return '⭐⭐⭐';
      default:
        return '⭐';
    }
  }

  /// Get diet type icon
  String getDietTypeIcon() {
    switch (dietType.toLowerCase()) {
      case 'vegan':
        return '🌱';
      case 'vegetarian':
        return '🥕';
      case 'low-carbon':
        return '🌍';
      default:
        return '🍽️';
    }
  }

  /// Get formatted cooking time
  String getFormattedCookingTime() {
    if (cookingTime < 60) {
      return '$cookingTime min';
    } else {
      final hours = cookingTime ~/ 60;
      final minutes = cookingTime % 60;
      if (minutes == 0) {
        return '$hours ${hours == 1 ? 'hour' : 'hours'}';
      }
      return '$hours ${hours == 1 ? 'hour' : 'hours'} $minutes min';
    }
  }

  /// Get carbon impact label
  String getCarbonImpactLabel() {
    if (carbonKg < 0.5) {
      return 'Very Low';
    } else if (carbonKg < 1.0) {
      return 'Low';
    } else if (carbonKg < 2.0) {
      return 'Moderate';
    } else {
      return 'High';
    }
  }
}