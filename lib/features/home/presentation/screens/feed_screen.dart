import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marquee/marquee.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'package:varadhi/core/state/auth_cubit.dart';
import 'package:varadhi/features/auth/data/models/location_request.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:get_it/get_it.dart';
import 'package:varadhi/core/services/location_service.dart';
import 'package:varadhi/core/widgets/location_selection_sheet.dart';


import 'package:varadhi/features/news/presentation/pages/notifications_screen.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/models/article.dart' as core_model;
import 'package:varadhi/core/utils/share_helper.dart';
import 'package:varadhi/core/config/app_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:varadhi/core/widgets/custom_error_widget.dart';

import '../providers/feed_notifier.dart';
import '../providers/home_provider.dart';
import '../../data/models/article_model.dart';
import 'article_detail_screen.dart'; // We'll update this next

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final ScrollController _scrollController = ScrollController();
  int _selectedCategoryIndex = 0;
  String? _selectedCategoryId;

  // Share system variables
  final GlobalKey _shareBoundaryKey = GlobalKey();
  ArticleModel? _articleToShare;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(feedNotifierProvider.notifier).fetchFirstPage();
      _checkAndAskLocation();
    });
    
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        ref.read(feedNotifierProvider.notifier).fetchNextPage();
      }
    });
  }

  Future<void> _checkAndAskLocation({bool force = false}) async {
    // Wait slightly to ensure LocationCubit has finished loading from SharedPreferences
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    
    final locationCubit = context.read<LocationCubit>();
    if (force || locationCubit.state.selectedLocation == null || locationCubit.state.selectedLocation!.isEmpty) {
      final locStatus = await Permission.location.request();
      if (locStatus.isGranted) {
        final locService = GetIt.instance<LocationService>();
        final pos = await locService.getCurrentLocation();
        if (pos != null) {
          final locData = await locService.reverseGeocode(pos);
          if (locData != null) {
            await locService.saveManualLocation(locData);
            if (mounted && locData['city'] != null && locData['city']!.isNotEmpty) {
              locationCubit.setLocation(locData['city']!);
            }
            try {
              if (mounted) {
                final authCubit = context.read<AuthCubit>();
                if (authCubit.state.isLoggedIn) {
                  final request = LocationRequest(
                    lat: pos.latitude,
                    lon: pos.longitude,
                    city: locData['city'] ?? '',
                    state: locData['state'] ?? '',
                    country: locData['country'] ?? '',
                    district: locData['district'] ?? '',
                  );
                  await authCubit.authRepository.updateLocation(request);
                }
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
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await ref.read(feedNotifierProvider.notifier).fetchFirstPage(categoryId: _selectedCategoryId);
  }

  void _shareArticle(ArticleModel article) async {
    if (_isSharing) return; // Prevent multi-taps
    
    setState(() {
      _isSharing = true;
      _articleToShare = article;
    });

    // Wait for the UI to render the Offstage widget
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final baseUrl = AppConstants.apiBaseUrl.replaceAll('api/v1/', '');
      final fallbackText = '${article.title}\n\n${article.excerpt ?? ''}\n\n👉 పూర్తి వార్త చదవండి: ${baseUrl}articles/${article.slug}';
      
      await ShareHelper.shareRepaintBoundary(
        boundaryKey: _shareBoundaryKey,
        fallbackText: fallbackText,
      );

      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final feedState = ref.watch(feedNotifierProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Varadhi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: AppColors.primary),
        ),
        actions: [
          BlocBuilder<LocationCubit, LocationState>(
            builder: (context, locationState) {
              final locationText = (locationState.selectedLocation != null && locationState.selectedLocation!.isNotEmpty)
                  ? locationState.selectedLocation!
                  : 'Select Location';
                  
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: InkWell(
                  onTap: () => _showLocationSelector(context, isDark, AppLocalizations.of(context)),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          locationText,
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.poll_outlined),
            onPressed: () {
              // Navigate to Polls Screen
              Navigator.pushNamed(context, '/polls');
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                  );
                },
              ),
              BlocBuilder<NotificationCubit, NotificationState>(
                builder: (context, state) {
                  if (state.unreadCount == 0) return const SizedBox.shrink();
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
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _handleRefresh,
            color: AppColors.primary,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Breaking News Strip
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
                              Icon(Icons.campaign, color: AppColors.breaking, size: 18),
                              SizedBox(width: 4),
                              Text(
                                'బ్రేకింగ్ న్యూస్',
                                style: TextStyle(color: AppColors.breaking, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Marquee(
                            text: 'రాష్ట్రంలో భారీ వర్షాలు... రానున్న 24 గంటల్లో ఐదు జిల్లాల్లో హై అలర్ట్... సహాయక చర్యలు ముమ్మరం చేసిన ప్రభుత్వం...',
                            style: const TextStyle(color: Colors.white, fontSize: 14),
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

                // Category Tabs
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    minHeight: 56.0,
                    maxHeight: 56.0,
                    child: Container(
                      color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
                      child: categoriesAsync.when(
                        data: (categories) {
                          return ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            itemCount: categories.length + 1,
                            itemBuilder: (context, index) {
                              final isAll = index == 0;
                              final category = isAll ? null : categories[index - 1];
                              final isSelected = index == _selectedCategoryIndex;
                              final title = isAll ? 'All News' : (category?.name ?? '');

                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedCategoryIndex = index;
                                      _selectedCategoryId = isAll ? null : category?.id;
                                    });
                                    ref.read(feedNotifierProvider.notifier).fetchFirstPage(categoryId: _selectedCategoryId);
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.primary : (isDark ? AppColors.cardDark : AppColors.cardLight),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Center(
                                      child: Text(
                                        title,
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : AppColors.textSecondary,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (err, stack) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),

                // Header and Featured Carousel (Only show on first category)
                if (_selectedCategoryIndex == 0)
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
                              Container(width: 4, height: 24, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
                              const SizedBox(width: 8),
                              Text(
                                AppLocalizations.of(context).topNews,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 20),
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
                      onRetry: () => ref.read(feedNotifierProvider.notifier).fetchFirstPage(categoryId: _selectedCategoryId),
                    ),
                  )
                else if (feedState.isLoading && feedState.articles.isEmpty)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  )
                else if (feedState.articles.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Text(AppLocalizations.of(context).noArticlesInCategory, style: const TextStyle(color: AppColors.textSecondary)),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    sliver: SliverList.builder(
                      itemCount: feedState.articles.length + (feedState.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == feedState.articles.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                          );
                        }

                        final news = feedState.articles[index];

                        // Inject a bento-style grid block every 5 items
                        if (index % 5 == 0 && index != 0 && index + 1 < feedState.articles.length) {
                          final nextNews = feedState.articles[index + 1];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildCompactNewsCard(
                                    context: context,
                                    imageUrl: news.imageUrl ?? '',
                                    category: news.categoryName ?? '',
                                    categoryColor: Colors.amber[700]!,
                                    title: news.title,
                                    articleData: news,
                                    filteredNews: feedState.articles,
                                    index: index,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildCompactNewsCard(
                                    context: context,
                                    imageUrl: nextNews.imageUrl ?? '',
                                    category: nextNews.categoryName ?? '',
                                    categoryColor: Colors.deepOrange,
                                    title: nextNews.title,
                                    articleData: nextNews,
                                    filteredNews: feedState.articles,
                                    index: index + 1,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        // Standard card mapping
                        // Skip the element that was used in the bento grid
                        if ((index - 1) % 5 == 0 && index != 1) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: _buildStandardNewsCard(
                            context: context,
                            articleData: news,
                            filteredNews: feedState.articles,
                            index: index,
                          ),
                        );
                      },
                    ),
                  ),
                
                const SliverToBoxAdapter(child: SizedBox(height: 80)), // Padding for bottom nav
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

  Widget _buildFeaturedCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => ArticleDetailScreen(
        //       slug: 'featured-slug',
        //     ),
        //   ),
        // );
      },
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
          ],
          image: const DecorationImage(
            image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuDRzMBD-W_nKQNM5jpcHmt397a-1e0on2Bs8LoPZ3dU0ShrJsAZv5PtzUZGFst09e2tt-eZJJ5hbReJbHBdYavnjfEbtpd1i2sBS6jTVW_5TX20yeuE-mnr8tcL_8CqyExS-E3W8vTaPocmo2EkH3zzK6qLwYQfHGxW5_ZorYgFl3_G7zFZzK9QbUvP8GXznFZAL8iDkP233muPVR_IOk5pHfWd3-58UO4ScJMpPFZu4-TPxaYqbcaXC1QJ_R0VT2EVQAmf1rURCNI'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withValues(alpha: 0.8), Colors.black.withValues(alpha: 0.2), Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(4)),
                child: Text(AppLocalizations.of(context).liveUpdate, style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              const Text(
                'రాష్ట్ర రాజకీయాల్లో కీలక పరిణామం: అసెంబ్లీలో ప్రతిపక్షాల ఆందోళన',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, height: 1.3),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStandardNewsCard({
    required BuildContext context,
    required ArticleModel articleData,
    required List<ArticleModel> filteredNews,
    required int index,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArticleDetailScreen(
              initialIndex: index,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                if (articleData.imageUrl != null)
                  CachedNetworkImage(
                    imageUrl: articleData.imageUrl!, 
                    height: 200, 
                    width: double.infinity, 
                    fit: BoxFit.cover,
                    memCacheWidth: 600,
                    placeholder: (context, url) => Container(
                      height: 200,
                      width: double.infinity,
                      color: Colors.grey[300],
                    ),
                    errorWidget: (context, url, error) {
                      return Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported, color: Colors.grey),
                      );
                    },
                  )
                else
                  Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                if (articleData.categoryName != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                      child: Text(articleData.categoryName!, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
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
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? AppColors.textDark : AppColors.textPrimary, height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    articleData.excerpt ?? '',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Divider(height: 1, color: isDark ? Colors.white10 : Colors.grey[200]),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.visibility_outlined, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          const Text('0', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          const SizedBox(width: 12),
                          if (articleData.publishedAt != null)
                            Text('${articleData.publishedAt!.day}/${articleData.publishedAt!.month}/${articleData.publishedAt!.year}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.share_outlined, size: 20, color: AppColors.textSecondary),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _shareArticle(articleData),
                          ),
                          const SizedBox(width: 16),
                          BlocBuilder<SavedArticlesCubit, List<core_model.Article>>(
                            builder: (context, savedArticles) {
                              final isSaved = context.read<SavedArticlesCubit>().isSaved(articleData.slug); // Assuming ID was string, here slug
                              return IconButton(
                                icon: Icon(
                                  isSaved ? Icons.bookmark : Icons.bookmark_outline, 
                                  size: 20, 
                                  color: isSaved ? AppColors.primary : AppColors.textSecondary
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  // This expects old core model article for bloc, need to mock it or refactor cubit
                                  // For now let's just trigger snackbar
                                  ScaffoldMessenger.of(context).clearSnackBars();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(isSaved ? AppLocalizations.of(context).removedFromSaved : AppLocalizations.of(context).savedToBookmarks),
                                      backgroundColor: AppColors.primary,
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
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

  Widget _buildCompactNewsCard({
    required BuildContext context,
    required String imageUrl,
    required String category,
    required Color categoryColor,
    required String title,
    required ArticleModel articleData,
    required List<ArticleModel> filteredNews,
    required int index,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArticleDetailScreen(
              initialIndex: index,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedNetworkImage(
              imageUrl: imageUrl, 
              height: 100, 
              width: double.infinity, 
              fit: BoxFit.cover,
              memCacheWidth: 300,
              placeholder: (context, url) => Container(
                height: 100,
                width: double.infinity,
                color: Colors.grey[300],
              ),
              errorWidget: (context, url, error) {
                return Container(
                  height: 100,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, color: Colors.grey),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category, style: TextStyle(color: categoryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? AppColors.textDark : AppColors.textPrimary, height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareImageWidget(ArticleModel article, bool isDark) {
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('వారధి', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              if (article.publishedAt != null)
                Text('${article.publishedAt!.day}/${article.publishedAt!.month}/${article.publishedAt!.year}', style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: article.imageUrl != null 
              ? CachedNetworkImage(
                  imageUrl: article.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  memCacheWidth: 600,
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                )
              : Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, color: Colors.grey),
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
              Text(
                'పూర్తి వార్త చదవండి: ${AppConstants.apiBaseUrl.replaceAll('api/v1/', '')}articles/${article.slug}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showLocationSelector(BuildContext context, bool isDark, AppLocalizations localizations) {
    LocationSelectionSheet.show(context);
  }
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
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
