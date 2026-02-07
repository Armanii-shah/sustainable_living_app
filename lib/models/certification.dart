import 'package:flutter/material.dart';

/// Certification Model
/// Represents an eco-friendly certification or green label
class Certification {
  final int id;                      // Unique certification ID
  final String name;                 // Certification name
  final String shortDescription;     // Brief 1-line summary
  final String fullDescription;      // Detailed explanation
  final String category;             // Food, Energy, Business, etc.
  final String standards;            // Requirements that must be met
  final String commonProducts;       // Where you'll see this label
  final String iconEmoji;            // Visual icon (♻️, 🌿, ⭐, etc.)
  final String? logoUrl;             // Certification logo image (optional)
  final String? websiteUrl;          // Official website (optional)
  final double rating;               // Trustworthiness score (0-5)
  final DateTime createdAt;          // When certification was added

  Certification({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.fullDescription,
    required this.category,
    required this.standards,
    required this.commonProducts,
    required this.iconEmoji,
    this.logoUrl,
    this.websiteUrl,
    required this.rating,
    required this.createdAt,
  });

  /// Convert JSON from Supabase to Certification object
  factory Certification.fromJson(Map<String, dynamic> json) {
    return Certification(
      id: json['id'] as int,
      name: json['name'] as String,
      shortDescription: json['short_description'] as String,
      fullDescription: json['full_description'] as String,
      category: json['category'] as String,
      standards: json['standards'] as String,
      commonProducts: json['common_products'] as String,
      iconEmoji: json['icon_emoji'] as String,
      logoUrl: json['logo_url'] as String?,
      websiteUrl: json['website_url'] as String?,
      rating: (json['rating'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert Certification object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'short_description': shortDescription,
      'full_description': fullDescription,
      'category': category,
      'standards': standards,
      'common_products': commonProducts,
      'icon_emoji': iconEmoji,
      'logo_url': logoUrl,
      'website_url': websiteUrl,
      'rating': rating,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Get standards as a list
  List<String> getStandardsList() {
    return standards.split(',').map((e) => e.trim()).toList();
  }

  /// Get common products as a list
  List<String> getCommonProductsList() {
    return commonProducts.split(',').map((e) => e.trim()).toList();
  }

  /// Get category color
  Color getCategoryColor() {
    switch (category) {
      case 'Social & Environmental':
        return Colors.blue;
      case 'Food & Agriculture':
        return Colors.green;
      case 'Electronics & Appliances':
        return Colors.orange;
      case 'Environmental':
        return Colors.teal;
      case 'Business Standards':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  /// Get trust level based on rating
  String getTrustLevel() {
    if (rating >= 4.7) {
      return 'Highly Trusted';
    } else if (rating >= 4.0) {
      return 'Trusted';
    } else if (rating >= 3.0) {
      return 'Moderately Trusted';
    } else {
      return 'Limited Trust';
    }
  }
}