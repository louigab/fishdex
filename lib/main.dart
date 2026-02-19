// FishDex - Main Entry Point

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/constants.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/map_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/map_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait for one-handed use
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const AppInitializer());
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  String? _error;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      // Enforce a minimum splash duration so the user actually sees it.
      final minimumSplash = Future<void>.delayed(const Duration(milliseconds: 2500));

      // Try loading .env but don't fail hard if it's missing on device.
      try {
        await dotenv.load(fileName: '.env');
      } catch (e) {
        // Most likely .env is not bundled on-device; continue and validate keys below.
        // ignore: avoid_print
        print('dotenv.load warning: $e');
      }

      // Validate Supabase keys (dotenv may not have been present)
      final url = AppConstants.supabaseUrl;
      final anon = AppConstants.supabaseAnonKey;
      if (url.isEmpty || anon.isEmpty) {
        throw Exception('Supabase credentials not found.\n\n'
            'Provide a .env file with SUPABASE_URL and SUPABASE_ANON_KEY,\n'
            'or pass them with --dart-define when building/running.');
      }

      await Future.wait([
        Supabase.initialize(url: url, anonKey: anon),
        minimumSplash,
      ]);

      setState(() => _done = true);
    } catch (e, st) {
      // Capture initialization error for display and logs
      _error = '$e\n${st.toString().split('\n').take(6).join('\n')}';
      // keep _done false so we show error UI
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_done && _error == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: FishDexTheme.lightTheme,
        home: const SplashScreen(),
      );
    }

    if (_error != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: FishDexTheme.lightTheme,
        home: Scaffold(
          appBar: AppBar(title: const Text('Initialization Error')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  const Text('An error occurred during startup:', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SelectableText(_error!),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry Init'),
                    onPressed: () {
                      setState(() {
                        _error = null;
                        _done = false;
                      });
                      _init();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Success: show the real app
    return const FishDexApp();
  }
}

class FishDexApp extends StatelessWidget {
  const FishDexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MapProvider()),
      ],
      child: MaterialApp(
        title: 'FishDex',
        debugShowCheckedModeBanner: false,
        theme: FishDexTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}

/// Routes user to Auth or Map screen based on auth state
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isAuthenticated) {
          return const MapHomeScreen();
        }
        return const AuthScreen();
      },
    );
  }
}


