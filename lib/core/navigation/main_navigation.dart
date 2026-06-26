import 'package:flutter/material.dart';
import '../../features/news/presentation/pages/home_screen.dart';
import '../../features/news/presentation/pages/location_screen.dart';
import '../../features/news/presentation/pages/news_upload_screen.dart';
import '../../features/news/presentation/pages/notifications_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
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
    const LocationScreen(),
    const NewsUploadScreen(),
    const NotificationsScreen(),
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
          setState(() {
            _currentIndex = index;
          });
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
            label: loc.navHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.location_on_outlined), 
            activeIcon: const Icon(Icons.location_on), 
            label: loc.navLocation,
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline), 
            activeIcon: Icon(Icons.add_circle), 
            label: 'Post News',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none), 
            activeIcon: Icon(Icons.notifications), 
            label: 'Notifications',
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
