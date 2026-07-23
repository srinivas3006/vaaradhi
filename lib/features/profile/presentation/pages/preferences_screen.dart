import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/preferences_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/providers/profile_providers.dart';
import 'package:varadhi/providers/home_providers.dart';

class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).editPreferences),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          final validCategories = categories.where((c) {
            final s = (c.slug ?? c.id).toLowerCase();
            return s != 'telangana' && s != 'andhra-pradesh' && s != 'ap' && s != 'ts';
          }).toList();

          return BlocBuilder<PreferencesCubit, List<String>>(
            builder: (context, selectedCategories) {
              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: validCategories.length,
                itemBuilder: (context, index) {
                  final cat = validCategories[index];
                  final slug = (cat.slug != null && cat.slug!.isNotEmpty) ? cat.slug! : cat.name.toLowerCase();
                  final isSelected = selectedCategories.contains(slug) || selectedCategories.contains(cat.name);

                  return CheckboxListTile(
                    title: Text(
                      cat.name,
                      style: TextStyle(
                        color: isDark ? AppColors.textDark : AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: isSelected,
                    activeColor: AppColors.primary,
                    onChanged: (bool? value) {
                      context.read<PreferencesCubit>().toggleCategory(slug);
                      final updated = context.read<PreferencesCubit>().state;
                      unawaited(
                        ref.read(profileRemoteProvider).updatePreferences(updated).then((_) {}, onError: (_) {}),
                      );
                    },
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text(
            'Failed to load categories',
            style: TextStyle(color: isDark ? AppColors.textDark : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
