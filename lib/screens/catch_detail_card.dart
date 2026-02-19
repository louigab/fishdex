/// FishDex - Catch Detail Card
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme.dart';
import '../models/catch_entry.dart';

class CatchDetailCard extends StatelessWidget {
  final CatchEntry catchEntry;
  final VoidCallback? onDelete;

  const CatchDetailCard({
    super.key,
    required this.catchEntry,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo (if present)
          if (catchEntry.photoUrl != null && catchEntry.photoUrl!.isNotEmpty)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: catchEntry.photoUrl!,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 180,
                  color: FishDexTheme.primaryBg,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: FishDexTheme.actionColor,
                    ),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 180,
                  color: FishDexTheme.primaryBg,
                  child: const Center(
                    child: Icon(Icons.broken_image_outlined,
                        color: FishDexTheme.textLight, size: 40),
                  ),
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Species & Weight Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Species - Large, Bold
                          Text(
                            catchEntry.species,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: FishDexTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          // Date - Small, Light
                          Text(
                            DateFormat('MMM d, yyyy • h:mm a')
                                .format(catchEntry.caughtAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: FishDexTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Weight & Length - Right Aligned
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (catchEntry.weightLbs != null)
                          Text(
                            '${catchEntry.weightLbs!.toStringAsFixed(1)} lbs',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: FishDexTheme.actionColor,
                            ),
                          ),
                        if (catchEntry.lengthInches != null)
                          Text(
                            '${catchEntry.lengthInches!.toStringAsFixed(1)}"',
                            style: const TextStyle(
                              fontSize: 13,
                              color: FishDexTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Info Chips Row
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (catchEntry.lure != null)
                      _infoChip(Icons.catching_pokemon_outlined,
                          catchEntry.lure!),
                    if (catchEntry.waterClarity != null)
                      _infoChip(
                          Icons.water_drop_outlined, catchEntry.waterClarity!),
                    if (catchEntry.waterLevel != null)
                      _infoChip(Icons.waves_outlined,
                          '${catchEntry.waterLevel!} Water'),
                    if (catchEntry.weatherCondition != null)
                      _weatherChip(catchEntry.weatherCondition!),
                    if (catchEntry.temperatureF != null)
                      _infoChip(Icons.thermostat_outlined,
                          '${catchEntry.temperatureF!.round()}°F'),
                    if (catchEntry.windSpeedMph != null)
                      _infoChip(Icons.air_outlined,
                          '${catchEntry.windSpeedMph!.round()} mph'),
                  ],
                ),

                // Notes
                if (catchEntry.notes != null &&
                    catchEntry.notes!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    catchEntry.notes!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: FishDexTheme.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],

                // Delete action
                if (onDelete != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => _confirmDelete(context),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: FishDexTheme.textLight,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: FishDexTheme.primaryBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: FishDexTheme.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: FishDexTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _weatherChip(String condition) {
    IconData icon;
    switch (condition.toLowerCase()) {
      case 'sunny':
      case 'clear':
        icon = Icons.wb_sunny_outlined;
        break;
      case 'cloudy':
      case 'overcast':
        icon = Icons.cloud_outlined;
        break;
      case 'rain':
      case 'rainy':
        icon = Icons.water_drop_outlined;
        break;
      case 'storm':
      case 'thunderstorm':
        icon = Icons.thunderstorm_outlined;
        break;
      case 'snow':
      case 'snowy':
        icon = Icons.ac_unit_outlined;
        break;
      case 'windy':
        icon = Icons.air_outlined;
        break;
      default:
        icon = Icons.cloud_outlined;
    }
    return _infoChip(icon, condition);
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Catch?'),
        content: Text('Delete this ${catchEntry.species} catch?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete?.call();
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
}
