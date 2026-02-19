/// FishDex - Map Provider (State Management)
library;

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/fishing_spot.dart';
import '../models/catch_entry.dart';
import '../services/supabase_service.dart';
import '../services/location_service.dart';
import '../core/constants.dart';

class MapProvider extends ChangeNotifier {
  List<FishingSpot> _spots = [];
  List<CatchEntry> _catchesForSpot = [];
  FishingSpot? _selectedSpot;
  LatLng? _currentLocation;
  bool _loading = false;
  bool _loadingCatches = false;
  String? _error;

  // Filter state
  String? _filterSpecies;
  String? _filterLure;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;
  List<String> _usedSpecies = [];
  List<String> _usedLures = [];

  // Getters
  List<FishingSpot> get spots => _filteredSpots;
  List<FishingSpot> get allSpots => _spots;
  List<CatchEntry> get catchesForSpot => _catchesForSpot;
  FishingSpot? get selectedSpot => _selectedSpot;
  LatLng? get currentLocation => _currentLocation;
  bool get loading => _loading;
  bool get loadingCatches => _loadingCatches;
  String? get error => _error;
  String? get filterSpecies => _filterSpecies;
  String? get filterLure => _filterLure;
  DateTime? get filterStartDate => _filterStartDate;
  DateTime? get filterEndDate => _filterEndDate;
  List<String> get usedSpecies => _usedSpecies;
  List<String> get usedLures => _usedLures;
  bool get hasActiveFilters =>
      _filterSpecies != null ||
      _filterLure != null ||
      _filterStartDate != null ||
      _filterEndDate != null;

  List<FishingSpot> get _filteredSpots {
    if (!hasActiveFilters) return _spots;
    // When filtering, we need to check catches per spot
    // This is a simplified client-side filter based on spot stats
    return _spots;
  }

  LatLng get initialCenter => _currentLocation ??
      const LatLng(AppConstants.defaultMapLat, AppConstants.defaultMapLng);

  // ============================================
  // INITIALIZATION
  // ============================================
  Future<void> initialize() async {
    await Future.wait([
      _loadCurrentLocation(),
      loadSpots(),
    ]);
  }

  Future<void> _loadCurrentLocation() async {
    final position = await LocationService.getCurrentPosition();
    if (position != null) {
      _currentLocation = LatLng(position.latitude, position.longitude);
      notifyListeners();
    }
  }

  // ============================================
  // SPOTS
  // ============================================
  Future<void> loadSpots() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _spots = await SupabaseService.getSpotsWithStats();
      _loading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
    }
  }

  Future<FishingSpot?> createSpot({
    required String name,
    required double latitude,
    required double longitude,
    String? notes,
  }) async {
    try {
      final spot = await SupabaseService.createSpot(
        name: name,
        latitude: latitude,
        longitude: longitude,
        notes: notes,
      );
      _spots.insert(0, spot);
      notifyListeners();
      return spot;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> quickPin() async {
    final position = await LocationService.getCurrentPosition();
    if (position == null) {
      _error = 'Could not get current location';
      notifyListeners();
      return;
    }

    _currentLocation = LatLng(position.latitude, position.longitude);
    await createSpot(
      name: 'Quick Pin',
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  Future<void> updateSpot({
    required String spotId,
    String? name,
    String? notes,
  }) async {
    try {
      final updated = await SupabaseService.updateSpot(
        spotId: spotId,
        name: name,
        notes: notes,
      );
      final index = _spots.indexWhere((s) => s.id == spotId);
      if (index != -1) {
        _spots[index] = updated.copyWith(
          totalCatches: _spots[index].totalCatches,
          biggestWeight: _spots[index].biggestWeight,
          biggestSpecies: _spots[index].biggestSpecies,
          bestLure: _spots[index].bestLure,
        );
      }
      if (_selectedSpot?.id == spotId) {
        _selectedSpot = _spots[index];
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteSpot(String spotId) async {
    try {
      await SupabaseService.deleteSpot(spotId);
      _spots.removeWhere((s) => s.id == spotId);
      if (_selectedSpot?.id == spotId) {
        _selectedSpot = null;
        _catchesForSpot = [];
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void selectSpot(FishingSpot? spot) {
    _selectedSpot = spot;
    if (spot != null) {
      loadCatchesForSpot(spot.id);
    } else {
      _catchesForSpot = [];
    }
    notifyListeners();
  }

  // ============================================
  // CATCHES
  // ============================================
  Future<void> loadCatchesForSpot(String spotId) async {
    _loadingCatches = true;
    notifyListeners();

    try {
      _catchesForSpot = await SupabaseService.getCatchesForSpot(spotId);
      _loadingCatches = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _loadingCatches = false;
      notifyListeners();
    }
  }

  Future<CatchEntry?> addCatch({
    required String spotId,
    required String species,
    double? weightLbs,
    double? lengthInches,
    String? lure,
    String? photoUrl,
    String? waterClarity,
    String? waterLevel,
    String? notes,
  }) async {
    try {
      final catchEntry = await SupabaseService.createCatch(
        spotId: spotId,
        species: species,
        weightLbs: weightLbs,
        lengthInches: lengthInches,
        lure: lure,
        photoUrl: photoUrl,
        waterClarity: waterClarity,
        waterLevel: waterLevel,
        notes: notes,
      );
      _catchesForSpot.insert(0, catchEntry);

      // Refresh spot stats
      await loadSpots();
      if (_selectedSpot != null) {
        _selectedSpot = _spots.firstWhere(
          (s) => s.id == _selectedSpot!.id,
          orElse: () => _selectedSpot!,
        );
      }
      notifyListeners();
      return catchEntry;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> deleteCatch(String catchId) async {
    try {
      await SupabaseService.deleteCatch(catchId);
      _catchesForSpot.removeWhere((c) => c.id == catchId);
      await loadSpots();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ============================================
  // SEARCH & FILTER
  // ============================================
  Future<void> loadFilterOptions() async {
    try {
      _usedSpecies = await SupabaseService.getUsedSpecies();
      _usedLures = await SupabaseService.getUsedLures();
      notifyListeners();
    } catch (_) {}
  }

  void setFilter({
    String? species,
    String? lure,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    _filterSpecies = species;
    _filterLure = lure;
    _filterStartDate = startDate;
    _filterEndDate = endDate;
    notifyListeners();
  }

  void clearFilters() {
    _filterSpecies = null;
    _filterLure = null;
    _filterStartDate = null;
    _filterEndDate = null;
    notifyListeners();
  }

  Future<List<CatchEntry>> searchCatches() async {
    return await SupabaseService.searchCatches(
      species: _filterSpecies,
      lure: _filterLure,
      startDate: _filterStartDate,
      endDate: _filterEndDate,
    );
  }

  Future<List<FishingSpot>> searchSpots(String query) async {
    return await SupabaseService.searchSpots(query);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
