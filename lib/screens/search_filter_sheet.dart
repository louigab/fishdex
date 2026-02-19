/// FishDex - Search & Filter Bottom Sheet
library;

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/map_provider.dart';

class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({super.key});

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String? _selectedSpecies;
  String? _selectedLure;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    final mp = context.read<MapProvider>();
    _selectedSpecies = mp.filterSpecies;
    _selectedLure = mp.filterLure;
    _startDate = mp.filterStartDate;
    _endDate = mp.filterEndDate;
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Handle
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

                  // Title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Search & Filter',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        TextButton(
                          onPressed: _clearAll,
                          child: const Text('Clear All'),
                        ),
                      ],
                    ),
                  ),

                  // Tab Bar
                  Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: FishDexTheme.primaryBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      controller: _tabCtrl,
                      indicator: BoxDecoration(
                        color: FishDexTheme.actionColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: FishDexTheme.textSecondary,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: const [
                        Tab(text: 'Species'),
                        Tab(text: 'Lure'),
                        Tab(text: 'Date'),
                      ],
                    ),
                  ),

                  // Tab Content
                  Expanded(
                    child: TabBarView(
                      controller: _tabCtrl,
                      children: [
                        _buildSpeciesTab(scrollController),
                        _buildLureTab(scrollController),
                        _buildDateTab(scrollController),
                      ],
                    ),
                  ),

                  // Apply Button
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _applyFilters,
                        child: _searching
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Apply Filters'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================
  // SPECIES TAB
  // ============================================
  Widget _buildSpeciesTab(ScrollController scrollController) {
    return Consumer<MapProvider>(
      builder: (context, mp, _) {
        final species = mp.usedSpecies;
        if (species.isEmpty) {
          return const Center(
            child: Text(
              'No species logged yet.\nStart catching fish!',
              textAlign: TextAlign.center,
              style: TextStyle(color: FishDexTheme.textSecondary),
            ),
          );
        }
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 8),
            Text(
              'Show pins where you caught:',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: species.map((s) {
                final isSelected = _selectedSpecies == s;
                return ChoiceChip(
                  label: Text(s),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedSpecies = selected ? s : null;
                    });
                  },
                  selectedColor: FishDexTheme.actionColor.withValues(alpha: 0.15),
                  checkmarkColor: FishDexTheme.actionColor,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? FishDexTheme.actionColor
                        : FishDexTheme.textPrimary,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  // ============================================
  // LURE TAB
  // ============================================
  Widget _buildLureTab(ScrollController scrollController) {
    return Consumer<MapProvider>(
      builder: (context, mp, _) {
        final lures = mp.usedLures;
        if (lures.isEmpty) {
          return const Center(
            child: Text(
              'No lures logged yet.\nStart recording your bait!',
              textAlign: TextAlign.center,
              style: TextStyle(color: FishDexTheme.textSecondary),
            ),
          );
        }
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 8),
            Text(
              'Show pins where you used:',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: lures.map((l) {
                final isSelected = _selectedLure == l;
                return ChoiceChip(
                  label: Text(l),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedLure = selected ? l : null;
                    });
                  },
                  selectedColor: FishDexTheme.actionColor.withValues(alpha: 0.15),
                  checkmarkColor: FishDexTheme.actionColor,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? FishDexTheme.actionColor
                        : FishDexTheme.textPrimary,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  // ============================================
  // DATE TAB
  // ============================================
  Widget _buildDateTab(ScrollController scrollController) {
    final dateFormat = DateFormat('MMM d, yyyy');
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        const SizedBox(height: 8),
        Text(
          'Filter catches by date range:',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),

        // Quick Presets
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _datePresetChip('Last 7 Days', () {
              setState(() {
                _startDate = DateTime.now().subtract(const Duration(days: 7));
                _endDate = DateTime.now();
              });
            }),
            _datePresetChip('Last 30 Days', () {
              setState(() {
                _startDate = DateTime.now().subtract(const Duration(days: 30));
                _endDate = DateTime.now();
              });
            }),
            _datePresetChip('Last 3 Months', () {
              setState(() {
                _startDate = DateTime.now().subtract(const Duration(days: 90));
                _endDate = DateTime.now();
              });
            }),
            _datePresetChip('This Year', () {
              setState(() {
                _startDate = DateTime(DateTime.now().year, 1, 1);
                _endDate = DateTime.now();
              });
            }),
          ],
        ),
        const SizedBox(height: 20),

        // Custom Range
        Row(
          children: [
            Expanded(
              child: _buildDatePicker(
                'From',
                _startDate,
                (d) => setState(() => _startDate = d),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.arrow_forward_rounded,
                  color: FishDexTheme.textLight, size: 20),
            ),
            Expanded(
              child: _buildDatePicker(
                'To',
                _endDate,
                (d) => setState(() => _endDate = d),
              ),
            ),
          ],
        ),

        if (_startDate != null || _endDate != null) ...[
          const SizedBox(height: 12),
          Text(
            '${_startDate != null ? dateFormat.format(_startDate!) : 'Any'} → ${_endDate != null ? dateFormat.format(_endDate!) : 'Now'}',
            style: const TextStyle(
              color: FishDexTheme.actionColor,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _datePresetChip(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: Colors.white,
    );
  }

  Widget _buildDatePicker(
    String label,
    DateTime? value,
    ValueChanged<DateTime?> onChanged,
  ) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: FishDexTheme.actionColor,
                ),
              ),
              child: child!,
            );
          },
        );
        onChanged(date);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: FishDexTheme.textLight.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 16, color: FishDexTheme.textSecondary),
            const SizedBox(width: 8),
            Text(
              value != null
                  ? DateFormat('MMM d').format(value)
                  : label,
              style: TextStyle(
                fontSize: 13,
                color: value != null
                    ? FishDexTheme.textPrimary
                    : FishDexTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // ACTIONS
  // ============================================
  void _applyFilters() {
    final mp = context.read<MapProvider>();
    mp.setFilter(
      species: _selectedSpecies,
      lure: _selectedLure,
      startDate: _startDate,
      endDate: _endDate,
    );
    Navigator.pop(context);
  }

  void _clearAll() {
    setState(() {
      _selectedSpecies = null;
      _selectedLure = null;
      _startDate = null;
      _endDate = null;
    });
    context.read<MapProvider>().clearFilters();
  }
}
