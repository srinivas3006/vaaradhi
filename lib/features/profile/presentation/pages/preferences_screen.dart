import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/preferences_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = AppLocalizations.of(context).newsCategories;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).editPreferences),
      ),
      body: BlocBuilder<PreferencesCubit, List<String>>(
        builder: (context, selectedCategories) {
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = selectedCategories.contains(category);
              
              return CheckboxListTile(
                title: Text(
                  category,
                  style: TextStyle(
                    color: isDark ? AppColors.textDark : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                value: isSelected,
                activeColor: AppColors.primary,
                onChanged: (bool? value) {
                  context.read<PreferencesCubit>().toggleCategory(category);
                },
              );
            },
          );
        },
      ),
    );
  }
}
