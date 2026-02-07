import 'package:flutter/material.dart';

/// Energy Tip Model
/// Represents an energy conservation tip to help users save money and reduce emissions
class EnergyTip {
  final int id;                      // Unique tip ID
  final String title;                // Tip title
  final String shortDescription;     // Brief summary
  final String fullDescription;      // Detailed explanation
  final String category;             // Lighting, Kitchen, Heating, Appliances
  final String difficulty;           // Easy, Medium, Hard
  final String impactLevel;          // Low, Medium, High
  final double annualSavings;        // Dollars saved per year
  final double carbonReduction;      // kg CO₂ saved per year
  final String implementationSteps;  // Step-by-step how-to
  final String iconEmoji;            // Visual icon (💡, 🍳, 🌡️, 🔌)
  final DateTime createdAt;          // When tip was added

  EnergyTip({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.fullDescription,
    required this.category,
    required this.difficulty,
    required this.impactLevel,
    required this.annualSavings,
    required this.carbonReduction,
    required this.implementationSteps,
    required this.iconEmoji,
    required this.createdAt,
  });

  /// Convert JSON from Supabase to EnergyTip object
  factory EnergyTip.fromJson(Map<String, dynamic> json) {
    return EnergyTip(
      id: json['id'] as int,
      title: json['title'] as String,
      shortDescription: json['short_description'] as String,
      fullDescription: json['full_description'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      impactLevel: json['impact_level'] as String,
      annualSavings: (json['annual_savings'] as num).toDouble(),
      carbonReduction: (json['carbon_reduction'] as num).toDouble(),
      implementationSteps: json['implementation_steps'] as String,
      iconEmoji: json['icon_emoji'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert EnergyTip object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'short_description': shortDescription,
      'full_description': fullDescription,
      'category': category,
      'difficulty': difficulty,
      'impact_level': impactLevel,
      'annual_savings': annualSavings,
      'carbon_reduction': carbonReduction,
      'implementation_steps': implementationSteps,
      'icon_emoji': iconEmoji,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Get implementation steps as a list
  List<String> getImplementationStepsList() {
    return implementationSteps
        .split(RegExp(r'\d+\.'))
        .where((step) => step.trim().isNotEmpty)
        .map((step) => step.trim())
        .toList();
  }

  /// Get category color
  Color getCategoryColor() {
    switch (category) {
      case 'Lighting':
        return Colors.amber;
      case 'Kitchen':
        return Colors.orange;
      case 'Heating & Cooling':
        return Colors.blue;
      case 'Appliances':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  /// Get difficulty color
  Color getDifficultyColor() {
    switch (difficulty) {
      case 'Easy':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'Hard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Get impact level color
  Color getImpactColor() {
    switch (impactLevel) {
      case 'High':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'Low':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  /// Get difficulty icon
  String getDifficultyIcon() {
    switch (difficulty) {
      case 'Easy':
        return '⭐';
      case 'Medium':
        return '⭐⭐';
      case 'Hard':
        return '⭐⭐⭐';
      default:
        return '⭐';
    }
  }

  /// Get formatted annual savings
  String getFormattedSavings() {
    return '\$${annualSavings.toStringAsFixed(0)}/year';
  }

  /// Get formatted carbon reduction
  String getFormattedCarbonReduction() {
    return '${carbonReduction.toStringAsFixed(0)} kg CO₂/year';
  }

  /// Get ROI message (Return on Investment)
  String getROIMessage() {
    if (annualSavings >= 150) {
      return 'High savings potential!';
    } else if (annualSavings >= 50) {
      return 'Good savings potential';
    } else {
      return 'Every bit helps!';
    }
  }

  /// Calculate payback period for given implementation cost
  String getPaybackPeriod(double implementationCost) {
    if (implementationCost == 0) {
      return 'Free - Immediate savings!';
    }
    final months = (implementationCost / annualSavings * 12).round();
    if (months <= 12) {
      return 'Pays for itself in $months months';
    } else {
      final years = (months / 12).round();
      return 'Pays for itself in $years ${years == 1 ? 'year' : 'years'}';
    }
  }
}