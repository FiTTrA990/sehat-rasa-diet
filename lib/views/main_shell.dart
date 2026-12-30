import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../../presenters/exercise_presenter.dart';
import '../../presenters/favorite_presenter.dart';
import '../../presenters/history_presenter.dart';
import '../../presenters/home_presenter.dart';
import '../../presenters/settings_presenter.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxury_effects.dart';
import 'exercise/exercise_screen.dart';
import 'favorites/favorites_screen.dart';
import 'history/history_screen.dart';
import 'home/home_screen.dart';
import 'settings/settings_screen.dart';

class MainShell extends StatefulWidget {
  final StorageService storage;
  final UserProfile initialProfile;
  final VoidCallback onResetOnboarding;

  const MainShell({
    super.key,
    required this.storage,
    required this.initialProfile,
    required this.onResetOnboarding,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  late final HomePresenter _homePresenter;
  late final ExercisePresenter _exercisePresenter;
  late final HistoryPresenter _historyPresenter;
  late final FavoritePresenter _favoritePresenter;
  late final SettingsPresenter _settingsPresenter;

  @override
  void initState() {
    super.initState();
    _homePresenter = HomePresenter(widget.storage, widget.initialProfile);
    _exercisePresenter = ExercisePresenter(widget.initialProfile);
    _historyPresenter = HistoryPresenter(widget.storage);
    _favoritePresenter = FavoritePresenter(widget.storage);
    _settingsPresenter = SettingsPresenter(widget.storage, widget.initialProfile);
    _initAsyncData();
  }

  Future<void> _initAsyncData() async {
    await _homePresenter.loadLocalExtras();
    _favoritePresenter.syncCustomFoods(_homePresenter.customFoods);
    await Future.wait([
      _historyPresenter.load(customFoods: _homePresenter.customFoods),
      _favoritePresenter.load(),
      _settingsPresenter.load(),
    ]);
  }

  @override
  void dispose() {
    _homePresenter.dispose();
    _exercisePresenter.dispose();
    _historyPresenter.dispose();
    _favoritePresenter.dispose();
    _settingsPresenter.dispose();
    super.dispose();
  }

  void _handleProfileUpdated(UserProfile updated) {
    _homePresenter.updateProfile(updated);
    _exercisePresenter.updateProfile(updated);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        homePresenter: _homePresenter,
        historyPresenter: _historyPresenter,
        favoritePresenter: _favoritePresenter,
        settingsPresenter: _settingsPresenter,
        onOpenExerciseTab: () => setState(() => _currentIndex = 1),
        onCustomFoodsChanged: () =>
            _favoritePresenter.syncCustomFoods(_homePresenter.customFoods),
      ),
      ExerciseScreen(presenter: _exercisePresenter),
      HistoryScreen(
        historyPresenter: _historyPresenter,
        favoritePresenter: _favoritePresenter,
        onReuseMeal: (entry) {
          _homePresenter.loadIngredientsFromHistory(entry.ingredients);
          setState(() => _currentIndex = 0);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '"${entry.title}" dimuat ke Gabungan Menu di Home.',
              ),
            ),
          );
        },
      ),
      FavoritesScreen(
        favoritePresenter: _favoritePresenter,
        homePresenter: _homePresenter,
        onJumpToHome: () => setState(() => _currentIndex = 0),
      ),
      SettingsScreen(
        presenter: _settingsPresenter,
        onProfileSaved: _handleProfileUpdated,
        onResetOnboarding: widget.onResetOnboarding,
      ),
    ];

    return LuxuryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface.withValues(alpha: 0.96),
            border: const Border(
              top: BorderSide(color: AppTheme.borderHairline, width: 1),
            ),
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.fitness_center_outlined),
                activeIcon: Icon(Icons.fitness_center),
                label: 'Olahraga',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history_outlined),
                activeIcon: Icon(Icons.history),
                label: 'Riwayat',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_outline),
                activeIcon: Icon(Icons.favorite),
                label: 'Favorit',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings),
                label: 'Setting',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
