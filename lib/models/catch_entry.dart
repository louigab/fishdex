/// FishDex Models - Catch Entry
library;

class CatchEntry {
  final String id;
  final String userId;
  final String spotId;
  final String species;
  final double? weightLbs;
  final double? lengthInches;
  final String? lure;
  final String? photoUrl;

  // Water conditions
  final String? waterClarity;
  final String? waterLevel;

  // Auto-weather
  final double? temperatureF;
  final double? windSpeedMph;
  final String? windDirection;
  final double? barometricPressure;
  final String? weatherCondition;

  final String? notes;
  final DateTime caughtAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  CatchEntry({
    required this.id,
    required this.userId,
    required this.spotId,
    required this.species,
    this.weightLbs,
    this.lengthInches,
    this.lure,
    this.photoUrl,
    this.waterClarity,
    this.waterLevel,
    this.temperatureF,
    this.windSpeedMph,
    this.windDirection,
    this.barometricPressure,
    this.weatherCondition,
    this.notes,
    required this.caughtAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CatchEntry.fromJson(Map<String, dynamic> json) {
    return CatchEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      spotId: json['spot_id'] as String,
      species: json['species'] as String,
      weightLbs: (json['weight_lbs'] as num?)?.toDouble(),
      lengthInches: (json['length_inches'] as num?)?.toDouble(),
      lure: json['lure'] as String?,
      photoUrl: json['photo_url'] as String?,
      waterClarity: json['water_clarity'] as String?,
      waterLevel: json['water_level'] as String?,
      temperatureF: (json['temperature_f'] as num?)?.toDouble(),
      windSpeedMph: (json['wind_speed_mph'] as num?)?.toDouble(),
      windDirection: json['wind_direction'] as String?,
      barometricPressure: (json['barometric_pressure'] as num?)?.toDouble(),
      weatherCondition: json['weather_condition'] as String?,
      notes: json['notes'] as String?,
      caughtAt: DateTime.parse(json['caught_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'spot_id': spotId,
      'species': species,
      'weight_lbs': weightLbs,
      'length_inches': lengthInches,
      'lure': lure,
      'photo_url': photoUrl,
      'water_clarity': waterClarity,
      'water_level': waterLevel,
      'temperature_f': temperatureF,
      'wind_speed_mph': windSpeedMph,
      'wind_direction': windDirection,
      'barometric_pressure': barometricPressure,
      'weather_condition': weatherCondition,
      'notes': notes,
      'caught_at': caughtAt.toIso8601String(),
    };
  }

  CatchEntry copyWith({
    String? id,
    String? userId,
    String? spotId,
    String? species,
    double? weightLbs,
    double? lengthInches,
    String? lure,
    String? photoUrl,
    String? waterClarity,
    String? waterLevel,
    double? temperatureF,
    double? windSpeedMph,
    String? windDirection,
    double? barometricPressure,
    String? weatherCondition,
    String? notes,
    DateTime? caughtAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CatchEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      spotId: spotId ?? this.spotId,
      species: species ?? this.species,
      weightLbs: weightLbs ?? this.weightLbs,
      lengthInches: lengthInches ?? this.lengthInches,
      lure: lure ?? this.lure,
      photoUrl: photoUrl ?? this.photoUrl,
      waterClarity: waterClarity ?? this.waterClarity,
      waterLevel: waterLevel ?? this.waterLevel,
      temperatureF: temperatureF ?? this.temperatureF,
      windSpeedMph: windSpeedMph ?? this.windSpeedMph,
      windDirection: windDirection ?? this.windDirection,
      barometricPressure: barometricPressure ?? this.barometricPressure,
      weatherCondition: weatherCondition ?? this.weatherCondition,
      notes: notes ?? this.notes,
      caughtAt: caughtAt ?? this.caughtAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
