import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'package:varadhi/features/profile/presentation/pages/profile_screen.dart';
import 'package:varadhi/features/home/presentation/providers/feed_notifier.dart';
import 'package:varadhi/features/home/data/models.dart';
import 'package:varadhi/features/home/presentation/screens/article_detail_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:varadhi/core/services/location_service.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/core/widgets/custom_error_widget.dart';
import 'package:varadhi/core/widgets/location_selection_sheet.dart';
import 'package:varadhi/providers/profile_providers.dart';

class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _lastFetchedLocation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchForCurrentLocation();
      _checkAndAskLocation();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        ref.read(locationFeedNotifierProvider.notifier).fetchNextPage();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _fetchForCurrentLocation() {
    final locationState = context.read<LocationCubit>().state;
    final loc = locationState.selectedLocation;
    if (loc != null && loc != _lastFetchedLocation) {
      _lastFetchedLocation = loc;
      ref.read(locationFeedNotifierProvider.notifier).fetchFirstPage(
        district: locationState.district,
        stateName: locationState.stateName,
        city: locationState.city,
        subdistrict: locationState.subdistrict,
        village: locationState.village,
        scope: 'local',
      );
    }
  }

  Future<void> _checkAndAskLocation({bool force = false}) async {
    final locationCubit = context.read<LocationCubit>();
    if (force || locationCubit.state.selectedLocation == null || locationCubit.state.selectedLocation!.isEmpty) {
      final locStatus = await Permission.location.request();
      if (locStatus.isGranted) {
        final locService = LocationService();
        final pos = await locService.getCurrentLocation();
        if (pos != null) {
          final locData = await locService.reverseGeocode(pos);
          if (locData != null) {
            await locService.saveManualLocation(locData);
            if (!mounted) return;
            if (locData['city'] != null && locData['city']!.isNotEmpty) {
              await locationCubit.setFullLocation(
                city: locData['city']!,
                stateName: locData['state'],
                district: locData['district'],
                country: locData['country'],
                village: locData['village'],
                subdistrict: locData['subdistrict'],
              );
            }
            if (!mounted) return;
            try {
              final authState = ref.read(authNotifierProvider);
              if (authState.status == AuthStatus.authenticated) {
                final request = {
                  'lat': pos.latitude,
                  'lon': pos.longitude,
                  'city': locData['city'] ?? '',
                  'state': locData['state'] ?? '',
                  'country': locData['country'] ?? '',
                  'district': locData['district'] ?? '',
                  'village': locData['village'] ?? '',
                  'subdistrict': locData['subdistrict'] ?? '',
                };
                await ref.read(profileRepositoryProvider).updateLocation(request);
              }
            } catch (e) {
              debugPrint('Failed to send location to backend: $e');
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not determine your city.')));
            }
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not fetch location. Is GPS enabled?')));
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Location permission denied.'),
              action: SnackBarAction(label: 'Settings', onPressed: () => openAppSettings()),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(localizations.navLocation),
      ),
      body: BlocListener<LocationCubit, LocationState>(
        listenWhen: (previous, current) => previous.selectedLocation != current.selectedLocation,
        listener: (context, state) {
          if (state.selectedLocation != null) {
            _fetchForCurrentLocation();
          }
        },
        child: BlocBuilder<LocationCubit, LocationState>(
          builder: (context, locationState) {
            final selectedLocation = locationState.selectedLocation;

            if (selectedLocation == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_off, size: 80, color: AppColors.primary.withValues(alpha: 0.5)),
                      const SizedBox(height: 16),
                      Text(
                        localizations.pleaseSelectLocation,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? AppColors.textSecondary : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                       ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _checkAndAskLocation(force: true),
                        icon: const Icon(Icons.my_location),
                        label: const Text('Detect My Location'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? AppColors.textDark : AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => LocationSelectionSheet.show(context),
                        icon: const Icon(Icons.edit_location_alt),
                        label: const Text('Choose Manually'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? AppColors.textDark : AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ProfileScreen()),
                          );
                        },
                        icon: const Icon(Icons.person),
                        label: Text(localizations.profileTitle),
                      ),
                    ],
                  ),
                ),
              );
            }

            final feedState = ref.watch(locationFeedNotifierProvider);

            if (feedState.isLoading && feedState.articles.isEmpty) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }

            if (feedState.error != null && feedState.articles.isEmpty) {
              return CustomErrorWidget(
                error: feedState.error!,
                onRetry: () {
                  final locationState = context.read<LocationCubit>().state;
                  ref.read(locationFeedNotifierProvider.notifier).fetchFirstPage(
                    district: locationState.district,
                    stateName: locationState.stateName,
                    city: locationState.city,
                    subdistrict: locationState.subdistrict,
                    village: locationState.village,
                    scope: 'local',
                  );
                },
              );
            }

            if (feedState.articles.isEmpty) {
              return Center(
                child: Text(
                  'No local news found for $selectedLocation at the moment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: isDark ? AppColors.textSecondary : AppColors.textPrimary, fontSize: 16),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                final locationState = context.read<LocationCubit>().state;
                await ref.read(locationFeedNotifierProvider.notifier).fetchFirstPage(
                  district: locationState.district,
                  stateName: locationState.stateName,
                  city: locationState.city,
                  subdistrict: locationState.subdistrict,
                  village: locationState.village,
                  scope: 'local',
                );
              },
              color: AppColors.primary,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: feedState.articles.length + (feedState.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == feedState.articles.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    );
                  }
                  final article = feedState.articles[index];
                  return _buildArticleCard(context, article, selectedLocation, index, isDark);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildArticleCard(BuildContext context, Article article, String location, int index, bool isDark) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArticleDetailScreen(
              initialIndex: index,
              isLocationFeed: true,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: isDark ? AppColors.cardDark : Colors.white,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.imageUrl != null)
              CachedNetworkImage(
                imageUrl: article.imageUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                memCacheWidth: 600,
                placeholder: (context, url) => Container(
                  height: 180,
                  width: double.infinity,
                  color: Colors.grey[300],
                ),
                errorWidget: (context, url, error) => Container(
                  height: 180,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        location,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      if (article.publishedAt != null)
                        Text(
                          _formatDate(article.publishedAt!),
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    article.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                    ),
                  ),
                  if (article.excerpt != null && article.excerpt!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      article.excerpt!,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppColors.textSecondary : Colors.black87,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${diff.inDays} days ago';
  }
}
