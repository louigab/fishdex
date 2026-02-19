/// FishDex Models - Fishing Spot
library;

import 'package:latlong2/latlong.dart';

class FishingSpot {
  final String id;
  final String userId;
  final String name;
  final double latitude;
  final double longitude;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Aggregated stats (from joins/views)
  final int totalCatches;
  final double? biggestWeight;
  final String? biggestSpecies;
  final String? bestLure;
  final DateTime? lastCatchDate;

  FishingSpot({
    required this.id,
    required this.userId,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.totalCatches = 0,
    this.biggestWeight,
    this.biggestSpecies,
    this.bestLure,
    this.lastCatchDate,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  factory FishingSpot.fromJson(Map<String, dynamic> json) {
    return FishingSpot(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String? ?? 'Unnamed Spot',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  factory FishingSpot.fromStatsJson(Map<String, dynamic> json) {
    return FishingSpot(
      id: json['spot_id'] as String? ?? json['id'] as String,
      userId: json['user_id'] as String,
      name: json['spot_name'] as String? ?? json['name'] as String? ?? 'Unnamed Spot',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      totalCatches: (json['total_catches'] as num?)?.toInt() ?? 0,
      biggestWeight: (json['biggest_weight'] as num?)?.toDouble(),
      biggestSpecies: json['biggest_species'] as String?,
      bestLure: json['best_lure'] as String?,
      lastCatchDate: json['last_catch_date'] != null
          ? DateTime.parse(json['last_catch_date'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'notes': notes,
    };
  }

  FishingSpot copyWith({
    String? id,
    String? userId,
    String? name,
    double? latitude,
    double? longitude,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? totalCatches,
    double? biggestWeight,
    String? biggestSpecies,
    String? bestLure,
    DateTime? lastCatchDate,
  }) {
    return FishingSpot(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      totalCatches: totalCatches ?? this.totalCatches,
      biggestWeight: biggestWeight ?? this.biggestWeight,
      biggestSpecies: biggestSpecies ?? this.biggestSpecies,
      bestLure: bestLure ?? this.bestLure,
      lastCatchDate: lastCatchDate ?? this.lastCatchDate,
    );
  }
}
