/// FishDex - Glassmorphism Spot Bottom Sheet
library;

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme.dart';
import '../models/fishing_spot.dart';
import '../models/catch_entry.dart';
import '../providers/map_provider.dart';
import 'add_catch_screen.dart';
import 'catch_detail_card.dart';

class SpotBottomSheet extends StatefulWidget {
  final FishingSpot spot;
  final List<CatchEntry> catches;
  final bool loadingCatches;

  const SpotBottomSheet({
    super.key,
    required this.spot,
    required this.catches,
    this.loadingCatches = false,
  });

  @override
  State<SpotBottomSheet> createState() => _SpotBottomSheetState();
}

class _SpotBottomSheetState extends State<SpotBottomSheet> {
  final DraggableScrollableController _sheetCtrl =
      DraggableScrollableController();
  bool _isEditing = false;
  late TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.spot.name);
  }

  @override
  void didUpdateWidget(SpotBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spot.id != widget.spot.id) {
      _nameCtrl.text = widget.spot.name;
      _isEditing = false;
    }
  }

  @override
  void dispose() {
    _sheetCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _sheetCtrl,
      initialChildSize: 0.4,
      minChildSize: 0.15,
      maxChildSize: 0.85,
      snap: true,
      snapSizes: const [0.15, 0.4, 0.85],
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: FishDexTheme.textLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Spot Name & Actions
                  _buildSpotHeader(),
                  const SizedBox(height: 16),

                  // Stats Row
                  _buildStatsRow(),
                  const SizedBox(height: 20),

                  // Photo Gallery (horizontal scroll)
                  if (widget.catches
                      .any((c) => c.photoUrl != null && c.photoUrl!.isNotEmpty))
                    _buildPhotoGallery(),

                  // Add Catch Button
                  _buildAddCatchButton(),
                  const SizedBox(height: 16),

                  // Catch Log Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Catch Log',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${widget.catches.length} entries',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Chronological Catch List
                  if (widget.loadingCatches)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: FishDexTheme.actionColor,
                        ),
                      ),
                    )
                  else if (widget.catches.isEmpty)
                    _buildEmptyCatches()
                  else
                    ...widget.catches.map((c) => CatchDetailCard(
                          catchEntry: c,
                          onDelete: () => _deleteCatch(c.id),
                        )),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================
  // SPOT HEADER
  // ============================================
  Widget _buildSpotHeader() {
    return Row(
      children: [
        Expanded(
          child: _isEditing
              ? TextField(
                  controller: _nameCtrl,
                  autofocus: true,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: FishDexTheme.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                  onSubmitted: (_) => _saveSpotName(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.spot.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: FishDexTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.spot.latitude.toStringAsFixed(4)}, ${widget.spot.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: FishDexTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
        ),
        IconButton(
          icon: Icon(
            _isEditing ? Icons.check_rounded : Icons.edit_outlined,
            color: FishDexTheme.actionColor,
            size: 20,
          ),
          onPressed: () {
            if (_isEditing) {
              _saveSpotName();
            } else {
              setState(() => _isEditing = true);
            }
          },
        ),
        IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: FishDexTheme.errorColor,
            size: 20,
          ),
          onPressed: _confirmDeleteSpot,
        ),
      ],
    );
  }

  // ============================================
  // STATS ROW
  // ============================================
  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FishDexTheme.primaryBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(
            Icons.phishing_rounded,
            '${widget.spot.totalCatches}',
            'Catches',
          ),
          Container(width: 1, height: 36, color: FishDexTheme.textLight),
          _statItem(
            Icons.monitor_weight_outlined,
            widget.spot.biggestWeight != null
                ? '${widget.spot.biggestWeight!.toStringAsFixed(1)} lbs'
                : '--',
            'Personal Best',
          ),
          Container(width: 1, height: 36, color: FishDexTheme.textLight),
          _statItem(
            Icons.catching_pokemon_outlined,
            widget.spot.bestLure ?? '--',
            'Best Lure',
            maxWidth: 80,
          ),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label,
      {double maxWidth = 70}) {
    return SizedBox(
      width: maxWidth,
      child: Column(
        children: [
          Icon(icon, color: FishDexTheme.actionColor, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: FishDexTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: FishDexTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ============================================
  // PHOTO GALLERY
  // ============================================
  Widget _buildPhotoGallery() {
    final photoCatches =
        widget.catches.where((c) => c.photoUrl != null && c.photoUrl!.isNotEmpty).toList();
    if (photoCatches.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Photos',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: photoCatches.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final c = photoCatches[index];
              final isBiggest = widget.spot.biggestWeight != null &&
                  c.weightLbs == widget.spot.biggestWeight;
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: c.photoUrl!,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        width: 100,
                        height: 100,
                        color: FishDexTheme.primaryBg,
                        child: const Icon(Icons.image_outlined,
                            color: FishDexTheme.textLight),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        width: 100,
                        height: 100,
                        color: FishDexTheme.primaryBg,
                        child: const Icon(Icons.broken_image_outlined,
                            color: FishDexTheme.textLight),
                      ),
                    ),
                  ),
                  if (isBiggest)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: FishDexTheme.accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'PB',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ============================================
  // ADD CATCH BUTTON
  // ============================================
  Widget _buildAddCatchButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () => _openAddCatch(),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text('Add Catch to This Spot'),
        style: ElevatedButton.styleFrom(
          backgroundColor: FishDexTheme.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // ============================================
  // EMPTY STATE
  // ============================================
  Widget _buildEmptyCatches() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.catching_pokemon_outlined,
            size: 48,
            color: FishDexTheme.textLight.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'No catches yet',
            style: TextStyle(
              color: FishDexTheme.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap "Add Catch" to log your first fish here!',
            style: TextStyle(
              color: FishDexTheme.textLight,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ============================================
  // ACTIONS
  // ============================================
  void _saveSpotName() {
    final name = _nameCtrl.text.trim();
    if (name.isNotEmpty) {
      context.read<MapProvider>().updateSpot(
            spotId: widget.spot.id,
            name: name,
          );
    }
    setState(() => _isEditing = false);
  }

  void _confirmDeleteSpot() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Spot?'),
        content: Text(
          'This will permanently delete "${widget.spot.name}" and all ${widget.spot.totalCatches} catches at this spot.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<MapProvider>().deleteSpot(widget.spot.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: FishDexTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openAddCatch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddCatchScreen(spot: widget.spot),
      ),
    );
  }

  void _deleteCatch(String catchId) {
    context.read<MapProvider>().deleteCatch(catchId);
  }
}
