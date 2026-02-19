/// FishDex App Constants & Configuration
library;

import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
    // ============================================
    // SUPABASE - prefer .env via flutter_dotenv, fallback to --dart-define
    // ============================================
    // Note: when running on-device or in release builds a local `.env` file
    // may not be available. Use `--dart-define` during `flutter run/build` as
    // a reliable fallback (see run commands in the reply).
    static final String supabaseUrl =
      (dotenv.env['SUPABASE_URL']?.isNotEmpty == true)
        ? dotenv.env['SUPABASE_URL']!
        : const String.fromEnvironment('SUPABASE_URL', defaultValue: '');

    static final String supabaseAnonKey =
      (dotenv.env['SUPABASE_ANON_KEY']?.isNotEmpty == true)
        ? dotenv.env['SUPABASE_ANON_KEY']!
        : const String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  // ============================================
  // STORAGE
  // ============================================
  static const String catchPhotosBucket = 'catch-photos';

  // ============================================
  // MAP DEFAULTS
  // ============================================
  static const double defaultMapLat = 39.8283;
  static const double defaultMapLng = -98.5795;
  static const double defaultMapZoom = 5.0;
  static const double spotDetailZoom = 14.0;

  // ============================================
  // SPECIES PRESETS
  // ============================================
  static const List<String> speciesPresets = [
    'Largemouth Bass',
    'Smallmouth Bass',
    'Striped Bass',
    'Rainbow Trout',
    'Brown Trout',
    'Brook Trout',
    'Northern Pike',
    'Muskie',
    'Walleye',
    'Crappie',
    'Bluegill',
    'Channel Catfish',
    'Blue Catfish',
    'Flathead Catfish',
    'Perch',
    'Carp',
    'Sauger',
    'Redfish',
    'Snook',
    'Tarpon',
    'Flounder',
    'Salmon',
    'Steelhead',
    'Panfish',
  ];

  // ============================================
  // LURE PRESETS
  // ============================================
  static const List<String> lurePresets = [
    'Senko Worm',
    'Crankbait',
    'Spinnerbait',
    'Jig',
    'Topwater Frog',
    'Buzzbait',
    'Soft Plastic',
    'Swimbait',
    'Jerkbait',
    'Drop Shot',
    'Texas Rig',
    'Carolina Rig',
    'Ned Rig',
    'Chatterbait',
    'Rooster Tail',
    'Rapala',
    'Live Bait - Worm',
    'Live Bait - Minnow',
    'Live Bait - Cricket',
    'Fly',
    'Spoon',
    'Inline Spinner',
  ];

  // ============================================
  // WATER CONDITIONS
  // ============================================
  static const List<String> waterClarityOptions = ['Clear', 'Murky', 'Muddy'];
  static const List<String> waterLevelOptions = ['High', 'Normal', 'Low'];
}
