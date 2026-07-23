import 'package:flutter/material.dart';
import 'package:varadhi/core/theme/app_theme.dart';

class ReelLoading extends StatelessWidget {
  const ReelLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}
