import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';
import 'local_news_tab.dart';
import 'news_feed_tab.dart';
import 'notifications_tab.dart';
import 'profile_tab.dart';
import 'video_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = const [
      NewsFeedTab(),
      VideoTab(),
      LocalNewsTab(),
      NotificationsTab(),
      ProfileTab(),
    ];

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: IndexedStack(index: _navIndex, children: tabs),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _navIndex,
        onTap: (index) => setState(() => _navIndex = index),
      ),
    );
  }
}
