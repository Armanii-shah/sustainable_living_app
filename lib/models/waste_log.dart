/// Waste Log Model
/// Represents a single day's waste tracking entry
class WasteLog {
  final int? id;                    // Database ID (null for new entries)
  final String userId;              // User who created this log
  final DateTime date;              // Date of the waste log
  final double plasticKg;           // Plastic waste in kg
  final double paperKg;             // Paper waste in kg
  final double glassKg;             // Glass waste in kg
  final double organicKg;           // Organic waste in kg
  final double totalKg;             // Total waste in kg
  final String? notes;              // Optional notes
  final DateTime createdAt;         // When this record was created

  WasteLog({
    this.id,
    required this.userId,
    required this.date,
    required this.plasticKg,
    required this.paperKg,
    required this.glassKg,
    required this.organicKg,
    required this.totalKg,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Calculate total waste from individual categories
  static double calculateTotal({
    required double plastic,
    required double paper,
    required double glass,
    required double organic,
  }) {
    return plastic + paper + glass + organic;
  }

  /// Convert JSON from Supabase to WasteLog object
  factory WasteLog.fromJson(Map<String, dynamic> json) {
    return WasteLog(
      id: json['id'] as int?,
      userId: json['user_id'] as String,
      date: DateTime.parse(json['date'] as String),
      plasticKg: (json['plastic_kg'] as num).toDouble(),
      paperKg: (json['paper_kg'] as num).toDouble(),
      glassKg: (json['glass_kg'] as num).toDouble(),
      organicKg: (json['organic_kg'] as num).toDouble(),
      totalKg: (json['total_kg'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert WasteLog object to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0], // Date only (YYYY-MM-DD)
      'plastic_kg': plasticKg,
      'paper_kg': paperKg,
      'glass_kg': glassKg,
      'organic_kg': organicKg,
      'total_kg': totalKg,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create a copy of WasteLog with updated fields
  WasteLog copyWith({
    int? id,
    String? userId,
    DateTime? date,
    double? plasticKg,
    double? paperKg,
    double? glassKg,
    double? organicKg,
    double? totalKg,
    String? notes,
    DateTime? createdAt,
  }) {
    return WasteLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      plasticKg: plasticKg ?? this.plasticKg,
      paperKg: paperKg ?? this.paperKg,
      glassKg: glassKg ?? this.glassKg,
      organicKg: organicKg ?? this.organicKg,
      totalKg: totalKg ?? this.totalKg,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}