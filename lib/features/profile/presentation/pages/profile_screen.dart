import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/state/auth_cubit.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/theme/theme_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'package:varadhi/features/auth/presentation/pages/signup_screen.dart';
import 'package:varadhi/features/news/presentation/pages/news_upload_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/language_selection_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/preferences_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/help_support_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/about_screen.dart';
import 'package:varadhi/features/news/presentation/pages/saved_articles_screen.dart';
import 'package:varadhi/features/auth/presentation/pages/admin_login_screen.dart';
import 'package:varadhi/features/admin/presentation/pages/admin_ugc_queue_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeCubit = context.read<ThemeCubit>();
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(localizations.profileTitle),
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final isLoggedIn = authState.isLoggedIn;
          final user = authState.user;

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 24),
                // User Avatar & Name
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, size: 50, color: AppColors.primary),
                ),
                const SizedBox(height: 16),
                Text(
                  isLoggedIn ? user!.fullName : localizations.guestUser,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textDark : AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 4),
                
                if (!isLoggedIn) ...[
                  Text(
                    localizations.signInSync,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  // Guest Mode: Become Reporter Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SignUpScreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.campaign, color: Colors.white),
                            const SizedBox(width: 12),
                            Text(
                              localizations.becomeReporter,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
                      );
                    },
                    icon: const Icon(Icons.admin_panel_settings, color: AppColors.primary),
                    label: const Text('Admin Login', style: TextStyle(color: AppColors.primary)),
                  ),
                ] else ...[
                  // Logged-in Mode: Rewards and Upload News
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const NewsUploadScreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.cardDark : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary, width: 1),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.upload_file, color: AppColors.primary, size: 32),
                            const SizedBox(height: 8),
                            Text(
                              localizations.uploadNews,
                              style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppColors.textDark : AppColors.textPrimary, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(localizations.submitReport, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (user!.isAdmin) ...[
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AdminUgcQueueScreen()),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.redAccent.shade700, Colors.redAccent.shade400],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(color: Colors.redAccent.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4)),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.gavel, color: Colors.white),
                              const SizedBox(width: 12),
                              const Text(
                                'Review News Upload Requests',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],

                const SizedBox(height: 32),

                // Options List
                _buildSectionHeader('Preferences', isDark),
                _buildListTile(
                  context,
                  icon: Icons.tune,
                  title: localizations.editPreferences,
                  subtitle: localizations.changeNewsInterests,
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PreferencesScreen()),
                    );
                  },
                ),
                _buildListTile(
                  context,
                  icon: Icons.bookmark,
                  title: localizations.savedArticles,
                  subtitle: localizations.viewBookmarkedArticles,
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SavedArticlesScreen()),
                    );
                  },
                ),
                _buildListTile(
                  context,
                  icon: Icons.language,
                  title: localizations.languageOption,
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LanguageSelectionScreen(),
                      ),
                    );
                  },
                ),
                
                // Change Location
                BlocBuilder<LocationCubit, LocationState>(
                  builder: (context, locationState) {
                    final selectedLocation = locationState.selectedLocation;
                    return _buildListTile(
                      context,
                      icon: Icons.location_on,
                      title: localizations.changeLocation,
                      subtitle: selectedLocation ?? localizations.selectLocation,
                      isDark: isDark,
                      onTap: () => _showLocationSelector(context, isDark, localizations),
                    );
                  },
                ),
                
                // Dark Mode Toggle
                BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, themeMode) {
                    final isDarkModeOn = themeMode == ThemeMode.dark || 
                                         (themeMode == ThemeMode.system && isDark);
                    return SwitchListTile(
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.dark_mode, color: isDark ? AppColors.textDark : AppColors.primary),
                      ),
                      title: Text(
                        localizations.darkMode,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textDark : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        localizations.toggleDarkTheme,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      value: isDarkModeOn,
                      activeThumbColor: AppColors.primary,
                      onChanged: (value) {
                        themeCubit.toggleTheme(value);
                      },
                    );
                  },
                ),

                const SizedBox(height: 16),
                _buildSectionHeader(localizations.general, isDark),
                BlocBuilder<NotificationCubit, NotificationState>(
                  builder: (context, notifState) {
                    return SwitchListTile(
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.notifications_active_outlined, color: isDark ? AppColors.textDark : AppColors.primary),
                      ),
                      title: Text(
                        localizations.pushNotifications,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textDark : AppColors.textPrimary,
                        ),
                      ),
                      value: notifState.isEnabled,
                      activeThumbColor: AppColors.primary,
                      onChanged: (value) {
                        context.read<NotificationCubit>().toggleNotifications(value);
                      },
                    );
                  },
                ),
                _buildListTile(
                  context,
                  icon: Icons.help_outline,
                  title: localizations.helpSupport,
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HelpSupportScreen()),
                    );
                  },
                ),
                _buildListTile(
                  context,
                  icon: Icons.info_outline,
                  title: localizations.aboutVaradhi,
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AboutScreen()),
                    );
                  },
                ),

                if (isLoggedIn) ...[
                  const SizedBox(height: 16),
                  _buildListTile(
                    context,
                    icon: Icons.logout,
                    title: localizations.logout,
                    isDark: isDark,
                    onTap: () {
                      context.read<AuthCubit>().logout();
                    },
                  ),
                ],

                const SizedBox(height: 48),
                // Privacy Policies Footer
                Text(
                  localizations.footerText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: isDark ? AppColors.textDark : AppColors.primary),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textDark : AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))
          : null,
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

  void _showLocationSelector(BuildContext context, bool isDark, AppLocalizations localizations) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.8,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 16),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  localizations.selectLocation,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: LocationCubit.availableLocations.length,
                    itemBuilder: (context, index) {
                      final location = LocationCubit.availableLocations[index];
                      return ListTile(
                        leading: const Icon(Icons.location_city, color: AppColors.primary),
                        title: Text(location),
                        onTap: () {
                          context.read<LocationCubit>().setLocation(location);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
