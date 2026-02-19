/// FishDex - Map Home Screen (Heart of the App)
library;

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../models/fishing_spot.dart';
import '../providers/auth_provider.dart';
import '../providers/map_provider.dart';
import 'spot_bottom_sheet.dart';
import 'add_spot_dialog.dart';
import 'search_filter_sheet.dart';

class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchCtrl = TextEditingController();
  bool _searchFocused = false;
  List<FishingSpot> _searchResults = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mapProvider = context.read<MapProvider>();
      mapProvider.initialize();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<MapProvider>(
        builder: (context, mapProvider, _) {
          return Stack(
            children: [
              // ============================================
              // THE MAP
              // ============================================
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: mapProvider.initialCenter,
                  initialZoom: mapProvider.currentLocation != null
                      ? AppConstants.spotDetailZoom
                      : AppConstants.defaultMapZoom,
                  onLongPress: (tapPosition, latLng) {
                    _handleLongPress(latLng);
                  },
                  onTap: (_, __) {
                    // Deselect spot when tapping empty map
                    if (mapProvider.selectedSpot != null) {
                      mapProvider.selectSpot(null);
                    }
                    if (_searchFocused) {
                      setState(() {
                        _searchFocused = false;
                        _searchResults = [];
                      });
                      FocusScope.of(context).unfocus();
                    }
                  },
                ),
                children: [
                  // Tile Layer (OpenStreetMap)
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.fishdex.app',
                  ),

                  // Marker Cluster Layer
                  MarkerClusterLayerWidget(
                    options: MarkerClusterLayerOptions(
                      maxClusterRadius: 80,
                      size: const Size(50, 50),
                      markers: _buildMarkers(mapProvider),
                      builder: (context, markers) {
                        return Container(
                          decoration: BoxDecoration(
                            color: FishDexTheme.actionColor.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: FishDexTheme.actionColor.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              '${markers.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Current location marker
                  if (mapProvider.currentLocation != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: mapProvider.currentLocation!,
                          width: 24,
                          height: 24,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),

              // ============================================
              // FLOATING SEARCH BAR
              // ============================================
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                left: 16,
                right: 16,
                child: Column(
                  children: [
                    _buildSearchBar(mapProvider),
                    if (_searchFocused && _searchResults.isNotEmpty)
                      _buildSearchResults(),
                  ],
                ),
              ),

              // ============================================
              // FILTER INDICATOR
              // ============================================
              if (mapProvider.hasActiveFilters)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 72,
                  left: 16,
                  right: 16,
                  child: _buildFilterBanner(mapProvider),
                ),

              // ============================================
              // BOTTOM BUTTONS (One-handed use)
              // ============================================
              Positioned(
                bottom: 32,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Filter button
                    _buildGlassButton(
                      icon: Icons.filter_list_rounded,
                      onTap: () => _openFilterSheet(mapProvider),
                      badge: mapProvider.hasActiveFilters,
                    ),
                    // Quick Pin FAB
                    _buildQuickPinFAB(mapProvider),
                    // Settings / Profile
                    _buildGlassButton(
                      icon: Icons.person_outline_rounded,
                      onTap: _openProfileMenu,
                    ),
                  ],
                ),
              ),

              // ============================================
              // MY LOCATION BUTTON
              // ============================================
              Positioned(
                bottom: 100,
                right: 16,
                child: _buildGlassButton(
                  icon: Icons.my_location_rounded,
                  onTap: () => _goToCurrentLocation(mapProvider),
                ),
              ),

              // ============================================
              // BOTTOM SHEET (when spot selected)
              // ============================================
              if (mapProvider.selectedSpot != null)
                SpotBottomSheet(
                  spot: mapProvider.selectedSpot!,
                  catches: mapProvider.catchesForSpot,
                  loadingCatches: mapProvider.loadingCatches,
                ),
            ],
          );
        },
      ),
    );
  }

  // ============================================
  // BUILD MARKERS
  // ============================================
  List<Marker> _buildMarkers(MapProvider mapProvider) {
    return mapProvider.spots.map((spot) {
      final isSelected = mapProvider.selectedSpot?.id == spot.id;
      return Marker(
        point: spot.latLng,
        width: isSelected ? 52 : 44,
        height: isSelected ? 52 : 44,
        child: GestureDetector(
          onTap: () {
            mapProvider.selectSpot(spot);
            _mapController.move(spot.latLng, _mapController.camera.zoom);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? FishDexTheme.accent
                  : FishDexTheme.actionColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: isSelected ? 3 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isSelected
                          ? FishDexTheme.accent
                          : FishDexTheme.actionColor)
                      .withValues(alpha: 0.4),
                  blurRadius: isSelected ? 12 : 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.phishing_rounded,
                    color: Colors.white,
                    size: isSelected ? 20 : 16,
                  ),
                  if (spot.totalCatches > 0)
                    Text(
                      '${spot.totalCatches}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isSelected ? 10 : 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  // ============================================
  // SEARCH BAR
  // ============================================
  Widget _buildSearchBar(MapProvider mapProvider) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => _onSearch(v, mapProvider),
            onTap: () => setState(() => _searchFocused = true),
            style: const TextStyle(
              color: FishDexTheme.textPrimary,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              hintText: 'Search my spots...',
              hintStyle: TextStyle(
                color: FishDexTheme.textSecondary.withValues(alpha: 0.6),
                fontSize: 15,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: FishDexTheme.textSecondary,
              ),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded,
                          color: FishDexTheme.textSecondary),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {
                          _searchResults = [];
                          _searchFocused = false;
                        });
                        FocusScope.of(context).unfocus();
                      },
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              filled: false,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: const BoxConstraints(maxHeight: 250),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _searchResults.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final spot = _searchResults[index];
          return ListTile(
            dense: true,
            leading: const Icon(
              Icons.location_on_outlined,
              color: FishDexTheme.actionColor,
            ),
            title: Text(
              spot.name,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              '${spot.totalCatches} catches',
              style: const TextStyle(fontSize: 12),
            ),
            onTap: () {
              context.read<MapProvider>().selectSpot(spot);
              _mapController.move(spot.latLng, AppConstants.spotDetailZoom);
              setState(() {
                _searchFocused = false;
                _searchResults = [];
              });
              _searchCtrl.clear();
              FocusScope.of(context).unfocus();
            },
          );
        },
      ),
    );
  }

  // ============================================
  // FILTER BANNER
  // ============================================
  Widget _buildFilterBanner(MapProvider mapProvider) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: FishDexTheme.accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: FishDexTheme.accent.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.filter_alt_rounded,
                  size: 16, color: FishDexTheme.actionColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _buildFilterText(mapProvider),
                  style: const TextStyle(
                    fontSize: 12,
                    color: FishDexTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () => mapProvider.clearFilters(),
                child: const Icon(Icons.close_rounded,
                    size: 16, color: FishDexTheme.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildFilterText(MapProvider mp) {
    final parts = <String>[];
    if (mp.filterSpecies != null) parts.add(mp.filterSpecies!);
    if (mp.filterLure != null) parts.add(mp.filterLure!);
    if (mp.filterStartDate != null || mp.filterEndDate != null) {
      parts.add('Date filtered');
    }
    return 'Filtered: ${parts.join(', ')}';
  }

  // ============================================
  // GLASS BUTTON
  // ============================================
  Widget _buildGlassButton({
    required IconData icon,
    required VoidCallback onTap,
    bool badge = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: FishDexTheme.actionColor, size: 24),
                if (badge)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: FishDexTheme.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================
  // QUICK PIN FAB
  // ============================================
  Widget _buildQuickPinFAB(MapProvider mapProvider) {
    return GestureDetector(
      onTap: () => _handleQuickPin(mapProvider),
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: FishDexTheme.actionColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: FishDexTheme.actionColor.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.add_location_alt_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  // ============================================
  // ACTIONS
  // ============================================
  void _handleLongPress(LatLng latLng) {
    showDialog(
      context: context,
      builder: (_) => AddSpotDialog(
        latitude: latLng.latitude,
        longitude: latLng.longitude,
      ),
    );
  }

  void _handleQuickPin(MapProvider mapProvider) async {
    await mapProvider.quickPin();
    if (mapProvider.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mapProvider.error!)),
      );
      mapProvider.clearError();
    } else if (mapProvider.spots.isNotEmpty) {
      final latest = mapProvider.spots.first;
      _mapController.move(latest.latLng, AppConstants.spotDetailZoom);
      mapProvider.selectSpot(latest);
    }
  }

  void _goToCurrentLocation(MapProvider mapProvider) {
    if (mapProvider.currentLocation != null) {
      _mapController.move(
          mapProvider.currentLocation!, AppConstants.spotDetailZoom);
    }
  }

  void _onSearch(String query, MapProvider mapProvider) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    // Client-side search for responsiveness
    final results = mapProvider.allSpots
        .where((s) => s.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    setState(() => _searchResults = results);
  }

  void _openFilterSheet(MapProvider mapProvider) {
    mapProvider.loadFilterOptions();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SearchFilterSheet(),
    );
  }

  void _openProfileMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: FishDexTheme.textLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Icon(
                Icons.phishing_rounded,
                size: 48,
                color: FishDexTheme.actionColor,
              ),
              const SizedBox(height: 12),
              Text(
                'FishDex',
                style: Theme.of(ctx).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Consumer<MapProvider>(
                builder: (_, mp, __) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _statColumn(
                          '${mp.allSpots.length}', 'Spots'),
                      _statColumn(
                          '${mp.allSpots.fold(0, (sum, s) => sum + s.totalCatches)}',
                          'Catches'),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded,
                    color: FishDexTheme.errorColor),
                title: const Text('Sign Out'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<AuthProvider>().signOut();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: FishDexTheme.actionColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: FishDexTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
