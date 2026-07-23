import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/locale_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/providers/profile_providers.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';

class LanguageSelectionScreen extends ConsumerStatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  ConsumerState<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends ConsumerState<LanguageSelectionScreen> {
  String? _updatingLanguage;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).selectLanguage),
      ),
      body: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, currentLocale) {
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            physics: const BouncingScrollPhysics(),
            children: [
              _buildLanguageTile(
                context: context,
                languageCode: 'te',
                title: 'తెలుగు',
                isDark: isDark,
                currentLocale: currentLocale,
              ),
              const SizedBox(height: 12),
              _buildLanguageTile(
                context: context,
                languageCode: 'en',
                title: 'English',
                isDark: isDark,
                currentLocale: currentLocale,
              ),
              const SizedBox(height: 12),
              _buildLanguageTile(
                context: context,
                languageCode: 'hi',
                title: 'हिन्दी',
                isDark: isDark,
                currentLocale: currentLocale,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLanguageTile({
    required BuildContext context,
    required String languageCode,
    required String title,
    required bool isDark,
    required Locale currentLocale,
  }) {
    final isSelected = currentLocale.languageCode == languageCode;

    return InkWell(
      onTap: _updatingLanguage != null || isSelected ? null : () async {
        final authState = ref.read(authNotifierProvider);
        final user = authState.user;

        // Sync with backend if logged in
        if (user != null && authState.status == AuthStatus.authenticated) {
          setState(() {
            _updatingLanguage = languageCode;
          });

          final Map<String, dynamic> data = {
            'full_name': user.name,
            'preferred_language': languageCode,
            'theme': 'light',
            'font_size': 15,
          };

          try {
            await ref.read(profileRepositoryProvider).updateProfile(data);
            await ref.read(authNotifierProvider.notifier).restoreSession();
          } catch (e) {
            if (!context.mounted) return;
            setState(() {
              _updatingLanguage = null;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.errorMessage)),
            );
            return;
          }
          if (!context.mounted) return;
        }

        if (!context.mounted) return;
        context.read<LocaleCubit>().changeLanguage(Locale(languageCode));
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isDark ? AppColors.textDark : AppColors.textPrimary,
                height: 1.2,
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.primary)
            else if (_updatingLanguage == languageCode)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              )
            else
              Icon(Icons.radio_button_unchecked, color: AppColors.textSecondary.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}
