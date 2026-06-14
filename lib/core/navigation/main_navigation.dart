import 'package:flutter/material.dart';
import '../../features/news/presentation/pages/home_screen.dart';
import '../../features/reels/presentation/pages/reels_screen.dart';
import '../../features/news/presentation/pages/saved_articles_screen.dart';
import '../../features/news/presentation/pages/location_screen.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ReelsScreen(),
    const SavedArticlesScreen(),
    const LocationScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 8,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), activeIcon: const Icon(Icons.home), label: AppLocalizations.of(context).navHome),
          BottomNavigationBarItem(icon: const Icon(Icons.play_circle_outline), activeIcon: const Icon(Icons.play_circle_filled), label: AppLocalizations.of(context).navReels),
          BottomNavigationBarItem(icon: const Icon(Icons.bookmark_outline), activeIcon: const Icon(Icons.bookmark), label: AppLocalizations.of(context).navSaved),
          BottomNavigationBarItem(icon: const Icon(Icons.location_on_outlined), activeIcon: const Icon(Icons.location_on), label: AppLocalizations.of(context).navLocation),
        ],
      ),
    );
  }
}
