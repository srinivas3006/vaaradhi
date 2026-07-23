import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marquee/marquee.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:varadhi/core/services/location_service.dart';
import 'package:varadhi/core/widgets/location_selection_sheet.dart';

import 'package:varadhi/features/news/presentation/pages/notifications_screen.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/features/home/data/models.dart' as core_model;
import 'package:varadhi/core/utils/share_helper.dart';
import 'package:varadhi/core/config/app_config.dart';
import 'package:varadhi/core/widgets/custom_share_sheet.dart';
import 'package:varadhi/core/widgets/custom_network_image.dart';
import 'package:varadhi/core/widgets/custom_error_widget.dart';
import 'package:varadhi/core/widgets/skeleton_loader.dart';
import 'package:varadhi/providers/profile_providers.dart';
import 'package:varadhi/core/utils/auth_guard.dart';

import '../providers/feed_notifier.dart';
import 'package:varadhi/providers/home_providers.dart';
import 'package:varadhi/providers/ads_providers.dart';
import 'article_detail_screen.dart'; // We'll update this next
import '../../../polls/widgets/poll_card.dart';
import '../widgets/mixed_feed_widgets.dart';
import '../../../ads/data/models/ad_model.dart';
import 'package:varadhi/features/reels/models.dart';
import 'package:varadhi/features/reels/presentation/pages/standalone_reels_screen.dart';

class FeedScreen extends ConsumerStatefulWidget {
  final bool initialLocal;
  final bool showAppBar;
  final bool showFeedControls;

  const FeedScreen({
    super.key,
    this.initialLocal = false,
    this.showAppBar = true,
    this.showFeedControls = true,
  });

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  Color _parseColor(String? hex, Color defaultColor) {
    if (hex == null || hex.isEmpty) return defaultColor;
    try {
      final cleanHex = hex.replaceAll('#', '');
      return Color(
        int.parse(cleanHex.length == 6 ? 'FF$cleanHex' : cleanHex, radix: 16),
      );
    } catch (_) {
      return defaultColor;
    }
  }

  final ScrollController _scrollController = ScrollController();
  int _selectedCategoryIndex = 0;
  String? _selectedCategoryId;
  late final bool _isLocal;
  List<AdModel> _localAds = const [];
  List<core_model.Article> _recommendations = [];
  bool _interstitialShown = false;

  final GlobalKey _shareBoundaryKey = GlobalKey();
  core_model.Article? _articleToShare;
  bool _isSharing = false;

  NotifierProvider<FeedNotifier, FeedState> get _activeFeedProvider =>
      _isLocal ? locationFeedNotifierProvider : feedNotifierProvider;

  String? get _feedScope => _isLocal ? 'local' : null;

  @override
  void initState() {
    super.initState();
    _isLocal = widget.initialLocal;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeFeed();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(_activeFeedProvider.notifier).fetchNextPage();
      }
    });
  }

  Future<void> _initializeFeed() async {
    await _checkAndAskLocation();
    await _reloadFeed();
  }

  Future<void> _reloadFeed() async {
    final locState = context.read<LocationCubit>().state;
    await ref
        .read(_activeFeedProvider.notifier)
        .fetchFirstPage(
          categoryId: _selectedCategoryId,
          stateName: locState.stateName,
          district: locState.district,
          city: locState.city,
          subdistrict: locState.subdistrict,
          village: locState.village,
          scope: _feedScope,
        );
    if (_isLocal) {
      await _loadLocalAds(locState);
    } else {
      await _loadRecommendations();
    }
  }

  Future<void> _loadRecommendations() async {
    try {
      final recs = await ref.read(homeRepositoryProvider).getRecommendations();
      if (mounted) setState(() => _recommendations = recs);
    } catch (_) {
      if (mounted) setState(() => _recommendations = const []);
    }
  }

  Future<void> _loadLocalAds(LocationState location) async {
    try {
      final ads = await ref
          .read(adsRepositoryProvider)
          .getAds(
            placementZone: 'feed',
            scope: 'local',
            state: location.stateName,
            district: location.district,
            city: location.city,
            subdistrict: location.subdistrict,
            village: location.village,
          );
      if (mounted) setState(() => _localAds = ads);
    } catch (_) {
      if (mounted) setState(() => _localAds = const []);
    }
  }

  Future<void> _checkAndAskLocation({bool force = false}) async {
    // Wait slightly to ensure LocationCubit has finished loading from SharedPreferences
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final locationCubit = context.read<LocationCubit>();
    if (force ||
        locationCubit.state.selectedLocation == null ||
        locationCubit.state.selectedLocation!.isEmpty) {
      final locStatus = await Permission.location.request();
      if (locStatus.isGranted) {
        final locService = LocationService();
        final pos = await locService.getCurrentLocation();
        if (pos != null) {
          final locData = await locService.reverseGeocode(pos);
          if (locData != null) {
            await locService.saveManualLocation(locData);
            if (mounted &&
                locData['city'] != null &&
                locData['city']!.isNotEmpty) {
              locationCubit.setFullLocation(
                city: locData['city']!,
                stateName: locData['state'],
                district: locData['district'],
                country: locData['country'],
                village: locData['village'],
                subdistrict: locData['subdistrict'],
              );
            }
            try {
              if (mounted) {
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
                  await ref
                      .read(profileRepositoryProvider)
                      .updateLocation(request);
                }
              }
            } catch (e) {
              debugPrint('Failed to send location to backend: $e');
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Could not determine your city.')),
              );
            }
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not fetch location. Is GPS enabled?'),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Location permission denied.'),
              action: SnackBarAction(
                label: 'Settings',
                onPressed: () => openAppSettings(),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await _reloadFeed();
  }

  void _shareArticle(core_model.Article article) async {
    if (_isSharing) return; // Prevent multi-taps

    setState(() {
      _articleToShare = article;
      _isSharing = true;
    });

    // Wait for the UI to render the Offstage widget
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final baseUrl = AppConfig.backendBaseUrl.replaceAll('api/v1/', '');
      final content = article.excerpt?.isNotEmpty == true
          ? '${article.excerpt}\n\n'
          : '';
      final link = '${baseUrl}articles/${article.id}';
      final fallbackText =
          '${article.title}\n\n$contentమరిన్ని వివరాల కోసం: $link';

      if (mounted) {
        setState(() {
          _isSharing = false;
        });

        CustomShareSheet.show(
          context,
          text: fallbackText,
          url: link,
          onMoreTap: () async {
            await ShareHelper.shareRepaintBoundary(
              boundaryKey: _shareBoundaryKey,
              fallbackText: fallbackText,
            );
          },
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final feedState = ref.watch(_activeFeedProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final mixedFeed = _isLocal ? null : ref.watch(mixedFeedProvider).value;
    final liveUpdates = _isLocal
        ? const <Map<String, dynamic>>[]
        : ref.watch(liveUpdatesProvider).value ??
              const <Map<String, dynamic>>[];
    final breakingVideos = _isLocal
        ? const <VideoItem>[]
        : ref.watch(breakingVideosProvider).value ?? const <VideoItem>[];
    final mainAds =
        (mixedFeed?['ads'] as Iterable?)?.whereType<AdModel>().toList() ?? [];

    final allAds = _isLocal ? _localAds : mainAds;
    final feedAds = allAds.where((a) => a.adType != 'interstitial').toList();
    final interstitialAds = allAds
        .where((a) => a.adType == 'interstitial')
        .toList();

    if (interstitialAds.isNotEmpty && !_interstitialShown) {
      _interstitialShown = true;
      // Interstitial ad popup removed as per user request
    }

    final posters =
        (mixedFeed?['posters'] as Iterable?)
            ?.whereType<Map<String, dynamic>>()
            .toList() ??
        [];
    final quote = mixedFeed?['quote'] as Map<String, dynamic>?;

    // Pre-calculate the combined list of extra widgets for the mixed feed
    final List<Widget> extraWidgets = [];
    if (!_isLocal) {
      extraWidgets.add(
        const Padding(
          padding: EdgeInsets.only(bottom: 16.0),
          child: PollCard(),
        ),
      );
    }
    // Ads will be handled dynamically based on their displayFrequency
    if (!_isLocal && posters.isNotEmpty) {
      extraWidgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: PostersCarousel(posters: posters),
        ),
      );
    }
    if (!_isLocal && quote != null) {
      extraWidgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: QuoteCard(quote: quote),
        ),
      );
    }
    if (!_isLocal && _recommendations.isNotEmpty) {
      extraWidgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: RecommendationsCarousel(recommendations: _recommendations),
        ),
      );
    }

    // Build a real sequence rather than attaching extras to an article index.
    // The old approach dropped ads/posters/quotes when fewer than four news
    // items were returned and could also hide them behind the bento layout.
    final feedEntries = <_MixedFeedEntry>[];
    var nextExtraIndex = 0;
    for (
      var articleIndex = 0;
      articleIndex < feedState.articles.length;
      articleIndex++
    ) {
      feedEntries.add(_MixedFeedEntry.article(articleIndex));

      for (final ad in feedAds) {
        final freq = ad.displayFrequency > 0 ? ad.displayFrequency : 3;
        if ((articleIndex + 1) % freq == 0) {
          feedEntries.add(
            _MixedFeedEntry.extra(
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: AdCard(ad: ad),
              ),
            ),
          );
        }
      }

      if ((articleIndex + 1) % 3 == 0 && nextExtraIndex < extraWidgets.length) {
        feedEntries.add(_MixedFeedEntry.extra(extraWidgets[nextExtraIndex++]));
      }
    }
    // Always render content returned by the placement-zone endpoints, even
    // when the feed contains fewer than three articles.
    while (nextExtraIndex < extraWidgets.length) {
      feedEntries.add(_MixedFeedEntry.extra(extraWidgets[nextExtraIndex++]));
    }

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: widget.showAppBar
          ? AppBar(
              automaticallyImplyLeading: false,
              title: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _isLocal ? 'Local News' : 'Varadhi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: AppColors.primary,
                  ),
                ),
              ),
              actions: [
                BlocBuilder<LocationCubit, LocationState>(
                  builder: (context, locationState) {
                    final locationText =
                        (locationState.selectedLocation != null &&
                            locationState.selectedLocation!.isNotEmpty)
                        ? locationState.selectedLocation!
                        : 'Select Location';

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: InkWell(
                        onTap: () => _showLocationSelector(
                          context,
                          isDark,
                          AppLocalizations.of(context),
                        ),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4.0,
                            vertical: 4.0,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 90),
                                child: Text(
                                  locationText,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    // Navigate to Search Screen
                    Navigator.pushNamed(context, '/search');
                  },
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_none),
                      onPressed: () {
                        AuthGuard.guardAction(context, () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationsScreen(),
                            ),
                          );
                        });
                      },
                    ),
                    BlocBuilder<NotificationCubit, NotificationState>(
                      builder: (context, state) {
                        if (state.unreadCount == 0) {
                          return const SizedBox.shrink();
                        }
                        return Positioned(
                          right: 12,
                          top: 12,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.breaking,
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(width: 4),
              ],
            )
          : null,
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _handleRefresh,
            color: AppColors.primary,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Retained only for an impossible category index; live API
                // content below replaces the former hard-coded ticker.
                if (widget.showFeedControls &&
                    !_isLocal &&
                    _selectedCategoryIndex < 0)
                  SliverToBoxAdapter(
                    child: Container(
                      height: 40,
                      color: AppColors.breaking,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            color: Colors.white,
                            alignment: Alignment.center,
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.campaign,
                                  color: AppColors.breaking,
                                  size: 18,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'బ్రేకింగ్ న్యూస్',
                                  style: TextStyle(
                                    color: AppColors.breaking,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Marquee(
                              text:
                                  'రాష్ట్రంలో భారీ వర్షాలు... రానున్న 24 గంటల్లో ఐదు జిల్లాల్లో హై అలర్ట్... సహాయక చర్యలు ముమ్మరం చేసిన ప్రభుత్వం...',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              scrollAxis: Axis.horizontal,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              blankSpace: 50.0,
                              velocity: 50.0,
                              startPadding: 10.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (widget.showFeedControls &&
                    !_isLocal &&
                    _selectedCategoryIndex == 0) ...[
                  SliverToBoxAdapter(
                    child: _buildLiveUpdatesStrip(liveUpdates),
                  ),
                  SliverToBoxAdapter(
                    child: _buildBreakingVideos(breakingVideos),
                  ),
                  SliverToBoxAdapter(child: _buildLiveTv(liveUpdates)),
                ],

                // Category Tabs (shown after Live Updates, Breaking News and Live TV)
                if (widget.showFeedControls)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SliverAppBarDelegate(
                      minHeight: 56.0,
                      maxHeight: 56.0,
                      child: Container(
                        color: isDark
                            ? AppColors.backgroundDark
                            : AppColors.backgroundLight,
                        child: categoriesAsync.when(
                          data: (categories) {
                            return ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              itemCount: categories.length + 3,
                              itemBuilder: (context, index) {
                                final isAll = index == 0;
                                final isBreaking = index == 1;
                                final isBlogs = index == 2;
                                final isCategory = index > 2;
                                final category = isCategory
                                    ? categories[index - 3]
                                    : null;
                                final isSelected =
                                    index == _selectedCategoryIndex;

                                String title = '';
                                if (isAll) {
                                  title = 'All News';
                                } else if (isBreaking) {
                                  title = 'Breaking';
                                } else if (isBlogs) {
                                  title = 'Blogs';
                                } else {
                                  title = category?.name ?? '';
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        _selectedCategoryIndex = index;
                                        _selectedCategoryId = isCategory
                                            ? (category?.slug ?? category?.id)
                                            : null;
                                      });
                                      final locState = context
                                          .read<LocationCubit>()
                                          .state;
                                      ref
                                          .read(_activeFeedProvider.notifier)
                                          .fetchFirstPage(
                                            categoryId: _selectedCategoryId,
                                            stateName: locState.stateName,
                                            district: locState.district,
                                            city: locState.city,
                                            subdistrict: locState.subdistrict,
                                            village: locState.village,
                                            scope: _feedScope,
                                            breaking: isBreaking ? true : null,
                                            blog: isBlogs ? true : null,
                                          );
                                    },
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? (isBreaking
                                                  ? AppColors.breaking
                                                  : _parseColor(
                                                      category?.colorHex,
                                                      AppColors.primary,
                                                    ))
                                            : (isDark
                                                  ? AppColors.cardDark
                                                  : AppColors.cardLight),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Center(
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (category != null &&
                                                category.iconUrl != null &&
                                                category
                                                    .iconUrl!
                                                    .isNotEmpty) ...[
                                              CustomNetworkImage(
                                                imageUrl: category.iconUrl!,
                                                width: 16,
                                                height: 16,
                                              ),
                                              const SizedBox(width: 6),
                                            ],
                                            if (isBreaking) ...[
                                              Icon(
                                                Icons.whatshot,
                                                size: 16,
                                                color: isSelected
                                                    ? Colors.white
                                                    : AppColors.textSecondary,
                                              ),
                                              const SizedBox(width: 6),
                                            ],
                                            Text(
                                              title,
                                              style: TextStyle(
                                                color: isSelected
                                                    ? Colors.white
                                                    : AppColors.textSecondary,
                                                fontWeight: isSelected
                                                    ? FontWeight.bold
                                                    : FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),

                // Header and Featured Carousel (Only show on first category)
                if (!_isLocal && _selectedCategoryIndex == 0)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          _buildFeaturedCard(context),
                          const SizedBox(height: 32),
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                AppLocalizations.of(context).topNews,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),

                // Infinite News Feed List
                if (feedState.error != null && feedState.articles.isEmpty)
                  SliverFillRemaining(
                    child: CustomErrorWidget(
                      error: feedState.error!,
                      onRetry: _reloadFeed,
                    ),
                  )
                else if (feedState.isLoading && feedState.articles.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    sliver: SliverList.builder(
                      itemCount: 5,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: SkeletonLoader(
                            width: double.infinity,
                            height: 250,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        );
                      },
                    ),
                  )
                // Category-specific mixed content is meaningful only alongside
                // category articles. Do not show global ads/polls/posters or a
                // quote when this category's feed is empty.
                else if (feedState.articles.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isLocal ? Icons.location_off_outlined : Icons.newspaper_outlined,
                              size: 64,
                              color: AppColors.textSecondary.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _isLocal
                                  ? 'మీ ఎంచుకున్న ప్రాంతంలో వార్తలు అందుబాటులో లేవు'
                                  : AppLocalizations.of(context).noArticlesInCategory,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (_isLocal) ...[
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                ),
                                icon: const Icon(Icons.public, size: 18),
                                label: const Text('ముఖ్య వార్తలు చూడండి (Main News)'),
                                onPressed: () {
                                  setState(() {
                                    _isLocal = false;
                                  });
                                  ref.read(_activeFeedProvider.notifier).fetchFirstPage(
                                    scope: 'main',
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    sliver: SliverList.builder(
                      key: ValueKey(
                        'feed_list_${mixedFeed != null}',
                      ), // Force rebuild when feed finishes loading
                      itemCount:
                          feedEntries.length + (feedState.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == feedEntries.length) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: SkeletonLoader(
                              width: double.infinity,
                              height: 100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        }

                        final entry = feedEntries[index];
                        if (entry.extra != null) return entry.extra!;

                        final articleIndex = entry.articleIndex!;
                        final news = feedState.articles[articleIndex];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: _buildStandardNewsCard(
                            context: context,
                            articleData: news,
                            filteredNews: feedState.articles,
                            index: articleIndex,
                          ),
                        );
                      },
                    ),
                  ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ), // Padding for bottom nav
              ],
            ),
          ),

          // Offstage widget used strictly for rendering share images out of sight
          if (_articleToShare != null)
            Offstage(
              offstage: true,
              child: RepaintBoundary(
                key: _shareBoundaryKey,
                child: _buildShareImageWidget(_articleToShare!, isDark),
              ),
            ),

          // Loading Overlay for Share
          if (_isSharing)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLiveUpdatesStrip(List<Map<String, dynamic>> updates) {
    if (updates.isEmpty) return const SizedBox.shrink();

    final headlines = updates
        .map((item) => item['title']?.toString() ?? '')
        .where((title) => title.isNotEmpty)
        .join('     •     ');
    if (headlines.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.breaking,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.sensors, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          const Text(
            'Live Updates',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${updates.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 20,
              child: Marquee(
                text: headlines,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                blankSpace: 48,
                velocity: 28,
                startPadding: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakingVideos(List<VideoItem> videos) {
    if (videos.isEmpty) return const SizedBox.shrink();

    return VideoThumbnailCarousel(
      videos: videos,
      title: 'Breaking News',
      icon: Icons.whatshot_rounded,
      onTap: (index) => _openReels(videos, index),
    );
  }

  Widget _buildLiveTv(List<Map<String, dynamic>> liveItems) {
    if (liveItems.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Icon(Icons.live_tv, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Live TV',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: liveItems.length,
              itemBuilder: (context, index) {
                final item = liveItems[index];
                final title = item['title']?.toString() ?? 'Live TV';
                final channel = item['channel_name']?.toString() ?? 'Varadhi News';

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () {
                      final liveVideo = VideoItem.fromJson(item);
                      _openReels([liveVideo], 0);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 260,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.breaking.withValues(alpha: 0.35),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.breaking,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'LIVE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  channel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.play_circle_fill,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openReels(List<VideoItem> videos, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            StandaloneReelsScreen(reels: videos, initialIndex: initialIndex),
      ),
    );
  }



  Widget _buildFeaturedCard(BuildContext context) {
    return FutureBuilder<List<core_model.Article>>(
      future: ref.read(homeRepositoryProvider).getFeatured(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final featured = snapshot.data!.first;

        return GestureDetector(
          onTap: () {
            // We'll just push to a new ArticleDetailScreen with only this article for simplicity
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ArticleDetailScreen(
                  initialIndex: 0,
                ), // Note: need a way to pass specific article if not in feed
              ),
            );
          },
          child: Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              image: DecorationImage(
                image: NetworkImage(
                  featured.imageUrl ?? 'https://via.placeholder.com/400x200',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.8),
                    Colors.black.withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      AppLocalizations.of(context).liveUpdate,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    featured.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStandardNewsCard({
    required BuildContext context,
    required core_model.Article articleData,
    required List<core_model.Article> filteredNews,
    required int index,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        ref.read(homeRepositoryProvider).trackClick(articleData.id);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArticleDetailScreen(
              initialIndex: index,
              isLocationFeed: _isLocal,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color:
              Theme.of(context).cardTheme.color ?? Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                if (articleData.imageUrl != null)
                  CustomNetworkImage(
                    imageUrl: articleData.imageUrl!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                else
                  Container(
                    height: 200,
                    width: double.infinity,
                    color: isDark
                        ? AppColors.backgroundDark
                        : AppColors.cardLight,
                    child: const Icon(
                      Icons.image_not_supported,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (articleData.categoryName != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        articleData.categoryName!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    articleData.title,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    articleData.excerpt ?? '',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Divider(
                    height: 1,
                    color: isDark ? Colors.white10 : Colors.grey[200],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.visibility_outlined,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            '0',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (articleData.publishedAt != null)
                            Text(
                              '${articleData.publishedAt!.day}/${articleData.publishedAt!.month}/${articleData.publishedAt!.year}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.share_outlined,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _shareArticle(articleData),
                          ),
                          const SizedBox(width: 16),
                          BlocBuilder<
                            SavedArticlesCubit,
                            List<core_model.Article>
                          >(
                            builder: (context, savedArticles) {
                              final isSaved = context
                                  .read<SavedArticlesCubit>()
                                  .isSaved(articleData.id);
                              return IconButton(
                                icon: Icon(
                                  isSaved
                                      ? Icons.bookmark
                                      : Icons.bookmark_outline,
                                  size: 20,
                                  color: isSaved
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  AuthGuard.guardAction(context, () {
                                    context
                                        .read<SavedArticlesCubit>()
                                        .toggleSave(articleData);
                                    ScaffoldMessenger.of(
                                      context,
                                    ).clearSnackBars();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isSaved
                                              ? AppLocalizations.of(
                                                  context,
                                                ).removedFromSaved
                                              : AppLocalizations.of(
                                                  context,
                                                ).savedToBookmarks,
                                        ),
                                        backgroundColor: AppColors.primary,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  });
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildShareImageWidget(core_model.Article article, bool isDark) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'వారధి',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (article.publishedAt != null)
                Text(
                  '${article.publishedAt!.day}/${article.publishedAt!.month}/${article.publishedAt!.year}',
                  style: const TextStyle(color: Colors.grey),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: article.imageUrl != null
                ? CustomNetworkImage(
                    imageUrl: article.imageUrl!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            article.title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            article.excerpt ?? '',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.white70 : Colors.black87,
              height: 1.4,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.link, color: AppColors.primary),
              const SizedBox(width: 8),
              Builder(
                builder: (context) {
                  final baseUrl = AppConfig.backendBaseUrl.replaceAll(
                    'api/v1/',
                    '',
                  );
                  return Text(
                    'మరిన్ని వివరాల కోసం: ${baseUrl}articles/${article.id}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showLocationSelector(
    BuildContext context,
    bool isDark,
    AppLocalizations localizations,
  ) {
    LocationSelectionSheet.show(
      context,
      onLocationSelected: () {
        _reloadFeed();
      },
    );
  }
}





class _MixedFeedEntry {
  final int? articleIndex;
  final Widget? extra;

  const _MixedFeedEntry.article(this.articleIndex) : extra = null;
  const _MixedFeedEntry.extra(this.extra) : articleIndex = null;
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  final double minHeight;
  final double maxHeight;
  final Widget child;

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => math.max(maxHeight, minHeight);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
