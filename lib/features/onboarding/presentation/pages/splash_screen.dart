import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/providers/core_providers.dart';
import 'package:varadhi/providers/home_providers.dart';
import 'package:varadhi/providers/ads_providers.dart';
import 'package:varadhi/features/ads/data/models/ad_model.dart';
import 'package:varadhi/features/home/presentation/widgets/mixed_feed_widgets.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _hasError = false;
  AdModel? _splashAd;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Wait for minimum splash time to show branding
    await Future.delayed(
      const Duration(seconds: 1),
    ); // ponytail: reduced to 1s to feel faster

    if (mounted) {
      final authNotifier = ref.read(authNotifierProvider.notifier);
      await authNotifier.restoreSession(); // 1. Reads tokens

      final client = ref.read(apiClientProvider);
      // Only backend health determines whether the app can start. Content
      // warm-up is best-effort: an empty ad/quote/poster feed must not trap a
      // reader on the splash screen.
      try {
        await client.dio.get('/health/');
      } catch (_) {
        if (mounted) {
          setState(() {
            _hasError = true;
          });
        }
        return;
      }

      final home = ref.read(homeRemoteProvider);
      final warmups = [
        client.dio.get('/articles/shorts-feed/'),
        client.dio.get('/categories/'),
        client.dio.get('/articles/feed/'),
        client.dio.get('/ads/'),
        client.dio.get('/quotes/random/'),
        home.fetchPosters(lang: 'te'),
      ];
      for (final warmup in warmups) {
        unawaited(warmup.then<void>((_) {}, onError: (_, stackTrace) {}));
      }

      if (mounted) {
        final prefs = await SharedPreferences.getInstance();
        final hasSeenPermissions =
            prefs.getBool('has_seen_permissions') ?? false;
        if (!mounted) return;
        
        try {
          final splashAds = await ref.read(adsRepositoryProvider).getAds(placementZone: 'splash');
          if (splashAds.isNotEmpty && mounted) {
            setState(() {
              _splashAd = splashAds.first;
            });
            return; // Wait for user to dismiss splash ad
          }
        } catch (_) {}

        if (mounted) {
          Navigator.pushReplacementNamed(
            context,
            hasSeenPermissions ? '/feed-mode' : '/permissions',
          );
        }
      }
    }
  }

  void _dismissSplashAd() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenPermissions = prefs.getBool('has_seen_permissions') ?? false;
    if (mounted) {
      Navigator.pushReplacementNamed(
        context,
        hasSeenPermissions ? '/feed-mode' : '/permissions',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_splashAd != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Center(child: AdCard(ad: _splashAd!)),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton(
                  onPressed: _dismissSplashAd,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Continue to App', style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', width: 200),
            if (_hasError) ...[
              const SizedBox(height: 32),
              const Text(
                'Failed to connect to server',
                style: TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _hasError = false;
                  });
                  _checkAuth();
                },
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
