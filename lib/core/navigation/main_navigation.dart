import 'package:flutter/material.dart';
import '../../features/home/presentation/screens/feed_screen.dart';
import '../../features/news/presentation/pages/news_upload_screen.dart';
import '../../features/news/presentation/pages/location_screen.dart';
import '../../features/reels/presentation/pages/reels_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/utils/auth_guard.dart';
import 'package:flutter/services.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    final List<Widget> screens = [
      const FeedScreen(),
      const LocationScreen(),
      const NewsUploadScreen(),
      ReelsScreen(
        onBack: () {
          setState(() {
            _currentIndex = 0;
          });
        },
      ),
      const ProfileScreen(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
        } else {
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (context) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return AlertDialog(
                backgroundColor: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2EAF1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                title: Text(loc.exitAppTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w400)),
                content: Text(loc.exitAppMessage, style: const TextStyle(fontSize: 16, height: 1.4)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(loc.no, style: const TextStyle(color: Color(0xFFD95A2B), fontSize: 16)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(loc.yes, style: const TextStyle(color: Color(0xFFD95A2B), fontSize: 16)),
                  ),
                ],
              );
            },
          );

          if (shouldExit == true) {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        body: screens[_currentIndex],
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
              label: loc.navHome,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.location_on_outlined),
              activeIcon: const Icon(Icons.location_on),
              label: loc.navLocation,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.add_circle_outline),
              activeIcon: const Icon(Icons.add_circle),
              label: loc.navPostNews,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.video_collection_outlined),
              activeIcon: const Icon(Icons.video_collection),
              label: loc.navReels,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: loc.profileTitle,
            ),
          ],
        ),
      ),
    );
  }
}
