/// FishDex - Add Catch Screen (Quick-Log Form)
library;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../models/fishing_spot.dart';
import '../providers/map_provider.dart';
import '../services/supabase_service.dart';

class AddCatchScreen extends StatefulWidget {
  final FishingSpot spot;

  const AddCatchScreen({super.key, required this.spot});

  @override
  State<AddCatchScreen> createState() => _AddCatchScreenState();
}

class _AddCatchScreenState extends State<AddCatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightCtrl = TextEditingController();
  final _lengthCtrl = TextEditingController();
  final _lureCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedSpecies;
  String? _selectedLure;
  String? _waterClarity;
  String? _waterLevel;
  File? _photo;
  bool _saving = false;
  bool _showCustomSpecies = false;
  bool _showCustomLure = false;
  final _customSpeciesCtrl = TextEditingController();

  @override
  void dispose() {
    _weightCtrl.dispose();
    _lengthCtrl.dispose();
    _lureCtrl.dispose();
    _notesCtrl.dispose();
    _customSpeciesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FishDexTheme.primaryBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Column(
          children: [
            const Text('Log a Catch'),
            Text(
              widget.spot.name,
              style: const TextStyle(
                fontSize: 12,
                color: FishDexTheme.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ============================================
              // PHOTO DROP ZONE
              // ============================================
              _buildPhotoDropZone(),
              const SizedBox(height: 24),

              // ============================================
              // SPECIES CHIPS
              // ============================================
              _buildSectionLabel('Species *'),
              const SizedBox(height: 8),
              _buildSpeciesChips(),
              if (_showCustomSpecies) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _customSpeciesCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Enter species name',
                    fillColor: Colors.white,
                  ),
                  onChanged: (v) {
                    setState(() => _selectedSpecies = v);
                  },
                ),
              ],
              const SizedBox(height: 24),

              // ============================================
              // WEIGHT & LENGTH
              // ============================================
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionLabel('Weight (lbs)'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: FishDexTheme.actionColor,
                          ),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: '0.0',
                            hintStyle: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: FishDexTheme.textLight.withValues(alpha: 0.5),
                            ),
                            fillColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionLabel('Length (in)'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _lengthCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: FishDexTheme.actionColor,
                          ),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: '0.0',
                            hintStyle: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: FishDexTheme.textLight.withValues(alpha: 0.5),
                            ),
                            fillColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ============================================
              // LURE CHIPS
              // ============================================
              _buildSectionLabel('Lure / Bait'),
              const SizedBox(height: 8),
              _buildLureChips(),
              if (_showCustomLure) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _lureCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Enter lure name',
                    fillColor: Colors.white,
                  ),
                  onChanged: (v) {
                    setState(() => _selectedLure = v);
                  },
                ),
              ],
              const SizedBox(height: 24),

              // ============================================
              // WATER CONDITIONS
              // ============================================
              _buildSectionLabel('Water Conditions'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildToggleGroup(
                      'Clarity',
                      AppConstants.waterClarityOptions,
                      _waterClarity,
                      (v) => setState(() => _waterClarity = v),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildToggleGroup(
                      'Level',
                      AppConstants.waterLevelOptions,
                      _waterLevel,
                      (v) => setState(() => _waterLevel = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ============================================
              // NOTES
              // ============================================
              _buildSectionLabel('Notes'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Any notes about this catch...',
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 32),

              // ============================================
              // SAVE BUTTON
              // ============================================
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _saving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FishDexTheme.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Log Catch 🎣'),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================
  // PHOTO DROP ZONE
  // ============================================
  Widget _buildPhotoDropZone() {
    return GestureDetector(
      onTap: _pickPhoto,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _photo != null
                ? FishDexTheme.accent
                : FishDexTheme.textLight.withValues(alpha: 0.5),
            width: 2,
            strokeAlign: BorderSide.strokeAlignCenter,
          ),
        ),
        child: _photo != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      _photo!,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _photo = null),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    size: 48,
                    color: FishDexTheme.textLight.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap to add photo',
                    style: TextStyle(
                      color: FishDexTheme.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'The "Money Shot" 📸',
                    style: TextStyle(
                      color: FishDexTheme.textLight,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ============================================
  // SPECIES CHIPS
  // ============================================
  Widget _buildSpeciesChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...AppConstants.speciesPresets.map((species) {
          final isSelected = _selectedSpecies == species;
          return ChoiceChip(
            label: Text(species),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                _selectedSpecies = selected ? species : null;
                _showCustomSpecies = false;
              });
            },
            selectedColor: FishDexTheme.actionColor.withValues(alpha: 0.15),
            checkmarkColor: FishDexTheme.actionColor,
            labelStyle: TextStyle(
              color: isSelected
                  ? FishDexTheme.actionColor
                  : FishDexTheme.textPrimary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          );
        }),
        ActionChip(
          avatar: const Icon(Icons.add, size: 16),
          label: const Text('Custom'),
          onPressed: () {
            setState(() {
              _showCustomSpecies = !_showCustomSpecies;
              if (_showCustomSpecies) _selectedSpecies = null;
            });
          },
        ),
      ],
    );
  }

  // ============================================
  // LURE CHIPS
  // ============================================
  Widget _buildLureChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...AppConstants.lurePresets.map((lure) {
          final isSelected = _selectedLure == lure;
          return ChoiceChip(
            label: Text(lure),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                _selectedLure = selected ? lure : null;
                _showCustomLure = false;
              });
            },
            selectedColor: FishDexTheme.actionColor.withValues(alpha: 0.15),
            checkmarkColor: FishDexTheme.actionColor,
            labelStyle: TextStyle(
              color: isSelected
                  ? FishDexTheme.actionColor
                  : FishDexTheme.textPrimary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          );
        }),
        ActionChip(
          avatar: const Icon(Icons.add, size: 16),
          label: const Text('Custom'),
          onPressed: () {
            setState(() {
              _showCustomLure = !_showCustomLure;
              if (_showCustomLure) _selectedLure = null;
            });
          },
        ),
      ],
    );
  }

  // ============================================
  // WATER CONDITION TOGGLE GROUP
  // ============================================
  Widget _buildToggleGroup(
    String label,
    List<String> options,
    String? selected,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: FishDexTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        ...options.map((option) {
          final isSelected = selected == option;
          return GestureDetector(
            onTap: () => onChanged(isSelected ? null : option),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? FishDexTheme.actionColor.withValues(alpha: 0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? FishDexTheme.actionColor
                      : FishDexTheme.textLight.withValues(alpha: 0.3),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 13,
                  color: isSelected
                      ? FishDexTheme.actionColor
                      : FishDexTheme.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }),
      ],
    );
  }

  // ============================================
  // HELPERS
  // ============================================
  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: FishDexTheme.textPrimary,
      ),
    );
  }

  void _pickPhoto() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined,
                    color: FishDexTheme.actionColor),
                title: const Text('Take Photo'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined,
                    color: FishDexTheme.actionColor),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    final image = await picker.pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() => _photo = File(image.path));
    }
  }

  void _handleSave() async {
    final species = _selectedSpecies ?? _customSpeciesCtrl.text.trim();
    if (species.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or enter a species')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      // Upload photo if exists
      String? photoUrl;
      if (_photo != null) {
        photoUrl = await SupabaseService.uploadCatchPhoto(_photo!);
      }

      // Create catch
      final mapProvider = context.read<MapProvider>();
      await mapProvider.addCatch(
        spotId: widget.spot.id,
        species: species,
        weightLbs: _weightCtrl.text.isNotEmpty
            ? double.tryParse(_weightCtrl.text)
            : null,
        lengthInches: _lengthCtrl.text.isNotEmpty
            ? double.tryParse(_lengthCtrl.text)
            : null,
        lure: _selectedLure ?? (_lureCtrl.text.isNotEmpty ? _lureCtrl.text.trim() : null),
        photoUrl: photoUrl,
        waterClarity: _waterClarity,
        waterLevel: _waterLevel,
        notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text.trim() : null,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$species logged! 🎣'),
            backgroundColor: FishDexTheme.accent,
          ),
        );
      }
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
