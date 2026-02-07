/// Carbon Log Model
/// Represents a single day's carbon footprint entry
class CarbonLog {
  final int? id;                    // Database ID (null for new entries)
  final String userId;              // User who created this log
  final DateTime date;              // Date of the carbon log
  final double transportKg;         // Transport emissions in kg CO2
  final double energyKg;            // Energy emissions in kg CO2
  final double foodKg;              // Food emissions in kg CO2
  final double totalKg;             // Total emissions in kg CO2
  final String? notes;              // Optional notes
  final DateTime createdAt;         // When this record was created

  CarbonLog({
    this.id,
    required this.userId,
    required this.date,
    required this.transportKg,
    required this.energyKg,
    required this.foodKg,
    required this.totalKg,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Calculate total carbon from individual categories
  static double calculateTotal({
    required double transport,
    required double energy,
    required double food,
  }) {
    return transport + energy + food;
  }

  /// Convert JSON from Supabase to CarbonLog object
  factory CarbonLog.fromJson(Map<String, dynamic> json) {
    return CarbonLog(
      id: json['id'] as int?,
      userId: json['user_id'] as String,
      date: DateTime.parse(json['date'] as String),
      transportKg: (json['transport_kg'] as num).toDouble(),
      energyKg: (json['energy_kg'] as num).toDouble(),
      foodKg: (json['food_kg'] as num).toDouble(),
      totalKg: (json['total_kg'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert CarbonLog object to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'date': '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'transport_kg': transportKg,
      'energy_kg': energyKg,
      'food_kg': foodKg,
      'total_kg': totalKg,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create a copy of CarbonLog with updated fields
  CarbonLog copyWith({
    int? id,
    String? userId,
    DateTime? date,
    double? transportKg,
    double? energyKg,
    double? foodKg,
    double? totalKg,
    String? notes,
    DateTime? createdAt,
  }) {
    return CarbonLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      transportKg: transportKg ?? this.transportKg,
      energyKg: energyKg ?? this.energyKg,
      foodKg: foodKg ?? this.foodKg,
      totalKg: totalKg ?? this.totalKg,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}