import 'package:flutter/material.dart';
import '../../features/home/presentation/screens/feed_screen.dart';
import '../../features/news/presentation/pages/location_screen.dart';
import '../../features/news/presentation/pages/news_upload_screen.dart';
import '../../features/reels/presentation/pages/reels_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/utils/auth_guard.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const FeedScreen(),
    const LocationScreen(),
    const NewsUploadScreen(),
    const ReelsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) {
            AuthGuard.guardAction(context, () {
              setState(() {
                _currentIndex = index;
              });
            });
          } else {
            setState(() {
              _currentIndex = index;
            });
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        elevation: 8,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined), 
            activeIcon: const Icon(Icons.home), 
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined), 
            activeIcon: Icon(Icons.location_on), 
            label: 'Local',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline), 
            activeIcon: Icon(Icons.add_circle), 
            label: 'Post News',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.video_collection_outlined), 
            activeIcon: Icon(Icons.video_collection), 
            label: 'Reels',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline), 
            activeIcon: const Icon(Icons.person), 
            label: loc.profileTitle,
          ),
        ],
      ),
    );
  }
}
