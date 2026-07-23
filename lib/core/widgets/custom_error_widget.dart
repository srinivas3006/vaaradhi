import 'package:flutter/material.dart';
import 'package:varadhi/core/theme/app_theme.dart';

class CustomErrorWidget extends StatelessWidget {
  final String error;
  final VoidCallback? onRetry;

  const CustomErrorWidget({super.key, required this.error, this.onRetry});

  bool _isNetworkError(String error) {
    final lower = error.toLowerCase();
    return lower.contains('connection') || 
           lower.contains('internet') || 
           lower.contains('timeout') ||
           lower.contains('network') ||
           lower.contains('socket');
  }

  @override
  Widget build(BuildContext context) {
    final isNetwork = _isNetworkError(error);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
          children: [
            if (isNetwork)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/no_connection.jpg',
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              )
            else
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
            
            if (!isNetwork) ...[
              const SizedBox(height: 16),
              Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16, 
                  color: isDark ? AppColors.textSecondary : AppColors.textPrimary,
                ),
              ),
            ],
            
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
    );
  }
}
