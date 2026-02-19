/// FishDex - Supabase Service Layer
library;

import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/fishing_spot.dart';
import '../models/catch_entry.dart';

class SupabaseService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ============================================
  // AUTH
  // ============================================
  static User? get currentUser => _client.auth.currentUser;
  static String? get userId => currentUser?.id;

  static Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange;

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {'username': username ?? email.split('@').first},
    );
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ============================================
  // FISHING SPOTS
  // ============================================
  static Future<List<FishingSpot>> getAllSpots() async {
    final data = await _client
        .from('fishing_spots')
        .select()
        .eq('user_id', userId!)
        .order('created_at', ascending: false);

    return (data as List).map((e) => FishingSpot.fromJson(e)).toList();
  }

  static Future<List<FishingSpot>> getSpotsWithStats() async {
    final data = await _client
        .from('spot_stats')
        .select()
        .eq('user_id', userId!);

    return (data as List).map((e) => FishingSpot.fromStatsJson(e)).toList();
  }

  static Future<FishingSpot> createSpot({
    required String name,
    required double latitude,
    required double longitude,
    String? notes,
  }) async {
    // Ensure user is authenticated
    if (userId == null) {
      throw Exception(
        'User not authenticated. Please log in first before creating a fishing spot.',
      );
    }

    try {
      final data = await _client.from('fishing_spots').insert({
        'user_id': userId!,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'notes': notes,
      }).select().single();

      return FishingSpot.fromJson(data);
    } on PostgrestException catch (e) {
      if (e.code == '23503') {
        // Foreign key constraint violation - profile doesn't exist
        throw Exception(
          'Your user profile hasn\'t been created yet. Please try signing out and logging back in. '
          'If this persists, contact support.',
        );
      }
      throw Exception('Error creating spot: ${e.message}');
    } catch (e) {
      throw Exception('Error creating spot: $e');
    }
  }

  static Future<FishingSpot> updateSpot({
    required String spotId,
    String? name,
    String? notes,
  }) async {
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (name != null) updates['name'] = name;
    if (notes != null) updates['notes'] = notes;

    final data = await _client
        .from('fishing_spots')
        .update(updates)
        .eq('id', spotId)
        .select()
        .single();

    return FishingSpot.fromJson(data);
  }

  static Future<void> deleteSpot(String spotId) async {
    await _client.from('fishing_spots').delete().eq('id', spotId);
  }

  // ============================================
  // CATCHES
  // ============================================
  static Future<List<CatchEntry>> getCatchesForSpot(String spotId) async {
    final data = await _client
        .from('catches')
        .select()
        .eq('spot_id', spotId)
        .eq('user_id', userId!)
        .order('caught_at', ascending: false);

    return (data as List).map((e) => CatchEntry.fromJson(e)).toList();
  }

  static Future<List<CatchEntry>> getAllCatches() async {
    final data = await _client
        .from('catches')
        .select()
        .eq('user_id', userId!)
        .order('caught_at', ascending: false);

    return (data as List).map((e) => CatchEntry.fromJson(e)).toList();
  }

  static Future<CatchEntry> createCatch({
    required String spotId,
    required String species,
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
  }) async {
    final data = await _client.from('catches').insert({
      'user_id': userId!,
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
      'caught_at': (caughtAt ?? DateTime.now()).toIso8601String(),
    }).select().single();

    return CatchEntry.fromJson(data);
  }

  static Future<void> deleteCatch(String catchId) async {
    await _client.from('catches').delete().eq('id', catchId);
  }

  // ============================================
  // SEARCH & FILTER
  // ============================================
  static Future<List<CatchEntry>> searchCatches({
    String? species,
    String? lure,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    var query = _client
        .from('catches')
        .select()
        .eq('user_id', userId!);

    if (species != null && species.isNotEmpty) {
      query = query.ilike('species', '%$species%');
    }
    if (lure != null && lure.isNotEmpty) {
      query = query.ilike('lure', '%$lure%');
    }
    if (startDate != null) {
      query = query.gte('caught_at', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('caught_at', endDate.toIso8601String());
    }

    final data = await query.order('caught_at', ascending: false);
    return (data as List).map((e) => CatchEntry.fromJson(e)).toList();
  }

  static Future<List<FishingSpot>> searchSpots(String query) async {
    final data = await _client
        .from('fishing_spots')
        .select()
        .eq('user_id', userId!)
        .ilike('name', '%$query%')
        .order('name');

    return (data as List).map((e) => FishingSpot.fromJson(e)).toList();
  }

  // ============================================
  // PHOTO UPLOAD
  // ============================================
  static Future<String> uploadCatchPhoto(File imageFile) async {
    final fileExt = imageFile.path.split('.').last;
    final fileName = '${userId!}/${DateTime.now().millisecondsSinceEpoch}.$fileExt';

    await _client.storage
        .from('catch-photos')
        .upload(fileName, imageFile);

    final publicUrl = _client.storage
        .from('catch-photos')
        .getPublicUrl(fileName);

    return publicUrl;
  }

  // ============================================
  // DISTINCT SPECIES & LURES (for filters)
  // ============================================
  static Future<List<String>> getUsedSpecies() async {
    final data = await _client
        .from('catches')
        .select('species')
        .eq('user_id', userId!);

    final species = (data as List)
        .map((e) => e['species'] as String)
        .toSet()
        .toList();
    species.sort();
    return species;
  }

  static Future<List<String>> getUsedLures() async {
    final data = await _client
        .from('catches')
        .select('lure')
        .eq('user_id', userId!)
        .not('lure', 'is', null);

    final lures = (data as List)
        .map((e) => e['lure'] as String)
        .toSet()
        .toList();
    lures.sort();
    return lures;
  }
}
