import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/core/utils/auth_guard.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/theme/theme_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
// import 'package:varadhi/features/auth/presentation/pages/signup_screen.dart';
import 'package:varadhi/features/auth/presentation/screens/login_screen.dart';
import 'package:varadhi/features/news/presentation/pages/news_upload_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/language_selection_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/preferences_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/about_screen.dart';

import 'package:varadhi/features/news/presentation/pages/saved_articles_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:varadhi/features/profile/presentation/pages/edit_profile_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/change_password_screen.dart';
import 'package:varadhi/features/ads/presentation/pages/ads_booking_screen.dart';
import 'package:varadhi/features/rewards/presentation/pages/wallet_screen.dart';
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeCubit = context.read<ThemeCubit>();
    final localizations = AppLocalizations.of(context);

    final authState = ref.watch(authNotifierProvider);
    final isLoggedIn = authState.status == AuthStatus.authenticated;
    final user = authState.user;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(localizations.profileTitle),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // User Avatar & Name
            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              backgroundImage: user?.profileImage != null && user!.profileImage!.isNotEmpty
                  ? CachedNetworkImageProvider(user.profileImage!)
                  : null,
              child: user?.profileImage == null || user!.profileImage!.isEmpty
                  ? Text(
                      authState.user?.name?.isNotEmpty == true ? authState.user!.name![0].toUpperCase() : 'U',
                      style: const TextStyle(fontSize: 32, color: AppColors.primary),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              isLoggedIn ? (user?.name ?? 'User') : localizations.guestUser,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textDark : AppColors.textPrimary,
                  ),
            ),
            const SizedBox(height: 4),
            
            if (isLoggedIn) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                  );
                },
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Edit Profile'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
              const SizedBox(height: 16),
            ],
            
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
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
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
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.campaign, color: Colors.white),
                        SizedBox(width: 12),
                        Text(
                          "Become a Reporter / Sign Up",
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
            ] else ...[
              // Logged-in Mode: Rewards and Upload News
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: InkWell(
                  onTap: () {
                    AuthGuard.guardAction(context, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const NewsUploadScreen()),
                      );
                    });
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
                          "Upload News",
                          style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppColors.textDark : AppColors.textPrimary, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
              ),
              if (authState.user?.isAdmin == true || authState.user?.isContributor == true) ...[
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: InkWell(
                    onTap: () {
                      AuthGuard.guardAction(context, () {
                        Navigator.pushNamed(context, '/admin_ugc');
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.redAccent, width: 1),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.admin_panel_settings, color: Colors.redAccent, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            "Admin UGC Dashboard",
                            style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppColors.textDark : AppColors.textPrimary, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          const Text("Approve or reject submitted news", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              // const SizedBox(height: 16),
              // Padding(
              //   padding: const EdgeInsets.symmetric(horizontal: 16.0),
              //   child: InkWell(
              //     onTap: () {
              //       AuthGuard.guardAction(context, () {
              //         Navigator.push(
              //           context,
              //           MaterialPageRoute(builder: (context) => const ReporterDashboardScreen()),
              //         );
              //       });
              //     },
              //     borderRadius: BorderRadius.circular(12),
              //     child: Container(
              //       width: double.infinity,
              //       padding: const EdgeInsets.all(16),
              //       decoration: BoxDecoration(
              //         color: isDark ? AppColors.cardDark : Colors.white,
              //         borderRadius: BorderRadius.circular(12),
              //         border: Border.all(color: AppColors.primary, width: 1),
              //         boxShadow: [
              //           BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2)),
              //         ],
              //       ),
              //       child: Column(
              //         children: [
              //           const Icon(Icons.dashboard_customize, color: AppColors.primary, size: 32),
              //           const SizedBox(height: 8),
              //           Text(
              //             "Reporter Dashboard",
              //             style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppColors.textDark : AppColors.textPrimary, fontSize: 16),
              //           ),
              //           const SizedBox(height: 4),
              //           const Text("View stats and submissions", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
            ],

            const SizedBox(height: 24),
            // Explore Section
            _buildSectionHeader(localizations.explore, isDark),
            _buildListTile(
              context,
              icon: Icons.account_balance_wallet_outlined,
              title: 'Rewards & Wallet',
              color: Colors.amber.shade700,
              isDark: isDark,
              onTap: () {
                AuthGuard.guardAction(context, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WalletScreen()),
                  );
                });
              },
            ),
            _buildListTile(
              context,
              icon: Icons.campaign_outlined,
              title: localizations.advertiseWithUs,
              color: Colors.redAccent,
              isDark: isDark,
              onTap: () {
                AuthGuard.guardAction(context, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AdsBookingScreen()),
                  );
                });
              },
            ),

            const SizedBox(height: 8),
            // Settings Section
            _buildSectionHeader(localizations.settings, isDark),
            _buildListTile(
              context,
              icon: Icons.bookmark_border,
              title: localizations.savedArticles,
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
              icon: Icons.tune,
              title: localizations.newsPreferences,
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
              icon: Icons.language,
              title: localizations.languageOption,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    localizations.locale.languageCode == 'te' 
                        ? 'Telugu' 
                        : (localizations.locale.languageCode == 'hi' ? 'Hindi' : 'English'),
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
              isDark: isDark,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LanguageSelectionScreen()),
                );
              },
            ),
            BlocBuilder<NotificationCubit, NotificationState>(
              builder: (context, notifState) {
                return _buildListTile(
                  context,
                  icon: Icons.notifications_none,
                  title: localizations.pushNotifications,
                  trailing: Switch(
                    value: notifState.isEnabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: Colors.redAccent,
                    onChanged: (value) {
                      context.read<NotificationCubit>().toggleNotifications(value);
                    },
                  ),
                  isDark: isDark,
                  onTap: () {},
                );
              },
            ),
            BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                final isDarkModeOn = themeMode == ThemeMode.dark || 
                                     (themeMode == ThemeMode.system && isDark);
                return _buildListTile(
                  context,
                  icon: Icons.light_mode_outlined,
                  title: localizations.darkMode,
                  trailing: Switch(
                    value: isDarkModeOn,
                    activeThumbColor: Colors.white,
                    activeTrackColor: Colors.orangeAccent,
                    onChanged: (value) {
                      themeCubit.toggleTheme(value);
                    },
                  ),
                  isDark: isDark,
                  onTap: () {},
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
            _buildListTile(
              context,
              icon: Icons.shield_outlined,
              title: localizations.privacyPolicy,
              isDark: isDark,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${localizations.privacyPolicy} coming soon!')),
                );
              },
            ),
            _buildListTile(
              context,
              icon: Icons.lock_outline,
              title: localizations.changePassword,
              isDark: isDark,
              onTap: () {
                AuthGuard.guardAction(context, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
                  );
                });
              },
            ),

            if (isLoggedIn) ...[
              const SizedBox(height: 16),
              _buildListTile(
                context,
                icon: Icons.logout,
                title: localizations.logout,
                color: Colors.redAccent,
                isDark: isDark,
                onTap: () {
                  ref.read(authNotifierProvider.notifier).logout();
                },
              ),
            ],

            const SizedBox(height: 48),
            // Privacy Policies Footer
            const Text(
              'Varadhi v1.0.0\nPrivacy Policy • Terms of Service',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? trailing,
    Color? color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final itemColor = color ?? (isDark ? AppColors.textDark : Colors.black87);
    return ListTile(
      leading: Icon(icon, color: itemColor, size: 24),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: itemColor,
          fontSize: 15,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

}
