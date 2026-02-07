import 'package:flutter/material.dart';

/// Eco-Travel Model
/// Represents a sustainable travel option (accommodation, transport, destination)
class EcoTravel {
  final int id;                     // Unique ID
  final String name;                // Name of place/service
  final String description;         // Detailed description
  final String location;            // City/region
  final String country;             // Country
  final String type;                // Hotel, Eco-Lodge, Transportation, etc.
  final String carbonImpact;        // Very Low, Low, Moderate
  final String? certifications;     // Green certifications
  final String priceRange;          // $, $$, $$$
  final String? imageUrl;           // Image URL (optional)
  final double rating;              // Star rating (0-5)
  final String? website;            // Booking/info website
  final DateTime createdAt;         // When added

  EcoTravel({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.country,
    required this.type,
    required this.carbonImpact,
    this.certifications,
    required this.priceRange,
    this.imageUrl,
    required this.rating,
    this.website,
    required this.createdAt,
  });

  /// Convert JSON from Supabase to EcoTravel object
  factory EcoTravel.fromJson(Map<String, dynamic> json) {
    return EcoTravel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      location: json['location'] as String,
      country: json['country'] as String,
      type: json['type'] as String,
      carbonImpact: json['carbon_impact'] as String,
      certifications: json['certifications'] as String?,
      priceRange: json['price_range'] as String,
      imageUrl: json['image_url'] as String?,
      rating: (json['rating'] as num).toDouble(),
      website: json['website'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert EcoTravel object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location,
      'country': country,
      'type': type,
      'carbon_impact': carbonImpact,
      'certifications': certifications,
      'price_range': priceRange,
      'image_url': imageUrl,
      'rating': rating,
      'website': website,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Get certifications as a list
  List<String> getCertificationsList() {
    if (certifications == null || certifications!.isEmpty) {
      return [];
    }
    return certifications!.split(',').map((e) => e.trim()).toList();
  }

  /// Get full location string
  String getFullLocation() {
    return '$location, $country';
  }

  /// Get carbon impact color
  Color getCarbonImpactColor() {
    switch (carbonImpact.toLowerCase()) {
      case 'very low':
        return Colors.green;
      case 'low':
        return Colors.lightGreen;
      case 'moderate':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Get carbon impact message
  String getCarbonImpactMessage() {
    switch (carbonImpact.toLowerCase()) {
      case 'very low':
        return 'Excellent choice! Minimal environmental footprint.';
      case 'low':
        return 'Great option with low environmental impact.';
      case 'moderate':
        return 'Moderate impact — consider carbon offsets.';
      case 'high':
        return 'Higher impact — look for ways to offset emissions.';
      default:
        return 'Environmental impact information unavailable.';
    }
  }

  /// Get type color
  Color getTypeColor() {
    switch (type.toLowerCase()) {
      case 'hotel':
        return Colors.blue;
      case 'eco-lodge':
        return Colors.green;
      case 'hostel':
        return Colors.orange;
      case 'transportation':
        return Colors.purple;
      case 'safari lodge':
        return Colors.brown;
      default:
        return Colors.teal;
    }
  }

  /// Get type icon
  IconData getTypeIcon() {
    switch (type.toLowerCase()) {
      case 'hotel':
        return Icons.hotel;
      case 'eco-lodge':
        return Icons.landscape;
      case 'hostel':
        return Icons.house;
      case 'transportation':
        return Icons.train;
      case 'safari lodge':
        return Icons.park;
      default:
        return Icons.flight_takeoff;
    }
  }

  String getCarbonImpactIcon() {
    switch (carbonImpact.toLowerCase()) {
      case 'very low':
        return '🌱';
      case 'low':
        return '🍃';
      case 'moderate':
        return '🌿';
      case 'high':
        return '⚠️';
      default:
        return '🌍';
    }
  }
}