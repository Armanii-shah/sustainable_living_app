/// Product Model
/// Represents an eco-friendly product in the catalog
class Product {
  final int id;                     // Unique product ID
  final String name;                // Product name
  final String description;         // Detailed description
  final double price;               // Product price
  final String currency;            // Currency (USD, EUR, etc.)
  final String category;            // Category (Reusable, Food Storage, etc.)
  final String? imageUrl;           // Product image URL (optional)
  final double rating;              // Star rating (0-5)
  final String? certifications;     // Eco certifications (Organic, Fair Trade, etc.)
  final String? buyLink;            // Link to purchase
  final DateTime createdAt;         // When product was added

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.category,
    this.imageUrl,
    required this.rating,
    this.certifications,
    this.buyLink,
    required this.createdAt,
  });

  /// Convert JSON from Supabase to Product object
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String,
      category: json['category'] as String,
      imageUrl: json['image_url'] as String?,
      rating: (json['rating'] as num).toDouble(),
      certifications: json['certifications'] as String?,
      buyLink: json['buy_link'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert Product object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'currency': currency,
      'category': category,
      'image_url': imageUrl,
      'rating': rating,
      'certifications': certifications,
      'buy_link': buyLink,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Get certification badges as a list
  List<String> getCertificationsList() {
    if (certifications == null || certifications!.isEmpty) {
      return [];
    }
    return certifications!.split(',').map((e) => e.trim()).toList();
  }

  /// Format price with currency symbol
  String getFormattedPrice() {
    final symbol = _getCurrencySymbol(currency);
    return '$symbol${price.toStringAsFixed(2)}';
  }

  /// Get currency symbol
  String _getCurrencySymbol(String currency) {
    switch (currency.toUpperCase()) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      default:
        return currency;
    }
  }

  /// Get star rating as emoji
  String getStarRating() {
    final fullStars = rating.floor();
    final hasHalfStar = (rating - fullStars) >= 0.5;
    
    String stars = '⭐' * fullStars;
    if (hasHalfStar) stars += '½';
    
    return stars;
  }
}