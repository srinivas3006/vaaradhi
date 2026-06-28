import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/state/auth_cubit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Wait for minimum splash time to show branding
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      final authCubit = context.read<AuthCubit>();
      await authCubit.checkAuthStatus();
      
      final prefs = await SharedPreferences.getInstance();
      
      if (mounted) {
        if (!authCubit.state.isLoggedIn) {
          authCubit.setGuestMode();
        }
        
        final hasSeenPermissions = prefs.getBool('has_seen_permissions') ?? false;
        
        if (!hasSeenPermissions) {
          Navigator.pushReplacementNamed(context, '/permissions');
        } else {
          Navigator.pushReplacementNamed(context, '/main');
          Navigator.pushNamed(context, '/top_news');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/logo.png',
          width: 200,
        ),
      ),
    );
  }
}
