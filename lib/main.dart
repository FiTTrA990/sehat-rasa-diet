import 'package:flutter/material.dart';
import 'models/user_profile.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'views/main_shell.dart';
import 'views/onboarding/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DietApp());
}

class DietApp extends StatefulWidget {
  const DietApp({super.key});

  @override
  State<DietApp> createState() => _DietAppState();
}

class _DietAppState extends State<DietApp> {
  final StorageService _storage = StorageService();
  UserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialProfile();
  }

  Future<void> _loadInitialProfile() async {
    final loaded = await _storage.loadProfile();
    if (!mounted) return;
    setState(() {
      _profile = loaded;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SehatRasa - Aplikasi Diet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _isLoading
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : _profile == null
              ? OnboardingScreen(
                  storage: _storage,
                  onCompleted: (profile) {
                    setState(() => _profile = profile);
                  },
                )
              : MainShell(
                  storage: _storage,
                  initialProfile: _profile!,
                  onResetOnboarding: () {
                    setState(() => _profile = null);
                  },
                ),
    );
  }
}
