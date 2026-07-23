import 'package:flutter/material.dart';
import 'package:varadhi/core/utils/auth_guard.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/widgets/custom_network_image.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/features/news/presentation/pages/news_upload_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/profile_screen.dart';
import 'package:varadhi/features/news/presentation/widgets/comments_bottom_sheet.dart';
import '../providers/feed_notifier.dart';
import 'package:varadhi/providers/ads_providers.dart';
import 'package:varadhi/features/home/data/models.dart' as core_model;
import 'package:varadhi/providers/home_providers.dart';
import 'package:varadhi/core/config/app_config.dart';
import 'package:varadhi/core/widgets/custom_share_sheet.dart';
import '../../../polls/widgets/poll_card.dart';
import '../widgets/mixed_feed_widgets.dart';
import '../../../ads/data/models/ad_model.dart';

class ArticleDetailScreen extends ConsumerStatefulWidget {
  final int initialIndex;
  final bool isLocationFeed;

  const ArticleDetailScreen({
    super.key,
    required this.initialIndex,
    this.isLocationFeed = false,
  });

  @override
  ConsumerState<ArticleDetailScreen> createState() =>
      _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  late FlutterTts flutterTts;
  late PageController _pageController;
  late int _currentIndex;
  late double _currentPageValue;
  bool isPlaying = false;

  DateTime? _pageEnterTime;
  String? _currentArticleId;
  List<AdModel> _articleAds = const [];
  List<core_model.Article> _recommendations = const [];

  // No longer tracking loaded details as Article model contains all data.

  @override
  void initState() {
    super.initState();
    int initialPage = widget.initialIndex + (widget.initialIndex ~/ 4);
    _currentIndex = initialPage;
    _pageController = PageController(initialPage: initialPage);
    _currentPageValue = initialPage.toDouble();
    _pageController.addListener(() {
      if (mounted) {
        setState(() {
          _currentPageValue = _pageController.page ?? initialPage.toDouble();
        });
      }
    });
    initTts();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTrackingCurrentArticle();
      _fetchArticleAds();
      _fetchRecommendations();
    });
  }

  Future<void> _fetchRecommendations() async {
    try {
      final recs = await ref.read(homeRepositoryProvider).getRecommendations();
      if (mounted) setState(() => _recommendations = recs);
    } catch (_) {}
  }

  Future<void> _fetchArticleAds() async {
    try {
      final ads = await ref.read(adsRepositoryProvider).getAds(placementZone: 'article');
      if (mounted) setState(() => _articleAds = ads);
    } catch (_) {}
  }

  void _startTrackingCurrentArticle() async {
    if ((_currentIndex + 1) % 5 == 0) return; // Don't track extra items
    int articleIndex = _currentIndex - (_currentIndex ~/ 5);
    final feedNotifier = ref.read(
      widget.isLocationFeed
          ? locationFeedNotifierProvider.notifier
          : feedNotifierProvider.notifier,
    );
    final feedState = ref.read(
      widget.isLocationFeed
          ? locationFeedNotifierProvider
          : feedNotifierProvider,
    );
    if (feedState.articles.isNotEmpty &&
        articleIndex < feedState.articles.length) {
      final article = feedState.articles[articleIndex];
      _currentArticleId = article.id;
      _pageEnterTime = DateTime.now();

      // Fire impression
      ref.read(homeRepositoryProvider).trackImpression(article.id);

      // Fetch full article detail from GET /api/v1/articles/{slug}/
      try {
        final fullArticle = await ref
            .read(homeRepositoryProvider)
            .getArticleDetail(article.slug);
        if (mounted) {
          feedNotifier.updateArticle(fullArticle);
        }
      } catch (_) {}
    }
  }

  void _recordDwellTime() {
    if (_currentArticleId != null && _pageEnterTime != null) {
      final seconds = DateTime.now().difference(_pageEnterTime!).inSeconds;
      if (seconds > 0) {
        ref
            .read(homeRepositoryProvider)
            .trackDwell(_currentArticleId!, seconds);
      }
    }
  }

  Future<void> initTts() async {
    flutterTts = FlutterTts();
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);

    flutterTts.setStartHandler(() {
      if (mounted) setState(() => isPlaying = true);
    });

    flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => isPlaying = false);
    });

    flutterTts.setErrorHandler((msg) {
      if (mounted) setState(() => isPlaying = false);
      debugPrint("TTS Error: $msg");
    });
  }

  Future _speak(core_model.Article article) async {
    String langCode = Localizations.localeOf(context).languageCode;
    String ttsLang = "te-IN";
    if (langCode == 'en') ttsLang = "en-US";
    if (langCode == 'hi') ttsLang = "hi-IN";

    await flutterTts.setLanguage(ttsLang);

    // strip HTML for text to speech if content exists
    var textToRead = "${article.title}. ${article.excerpt ?? ''}";
    textToRead = textToRead.replaceAll(
      RegExp(r'<[^>]*>|&[^;]+;'),
      ' ',
    ); // Basic HTML stripping

    await flutterTts.speak(textToRead);
  }

  Future _stop() async {
    await flutterTts.stop();
    if (mounted) setState(() => isPlaying = false);
  }

  void _onPageChanged(int index) async {
    await _stop(); // Stop ghost audio
    _recordDwellTime(); // Record dwell for previous article

    setState(() {
      _currentIndex = index;
    });

    _startTrackingCurrentArticle(); // Start tracking new article

    final feedState = ref.read(
      widget.isLocationFeed
          ? locationFeedNotifierProvider
          : feedNotifierProvider,
    );

    // Pagination Trigger for Infinite Scroll
    int articleIndex = index - (index ~/ 5);
    if (articleIndex >= feedState.articles.length - 3 && feedState.hasMore) {
      ref
          .read(
            widget.isLocationFeed
                ? locationFeedNotifierProvider.notifier
                : feedNotifierProvider.notifier,
          )
          .fetchNextPage();
    }

    if ((index + 1) % 5 != 0) {
      _fetchFullArticle(articleIndex);
    }
  }

  void _fetchFullArticle(int articleIndex) {
    // ponytail: intentionally skipping GET /api/v1/articles/{slug}/ here.
    // The feed already supplies the excerpt, and we use native flutter_tts
    // instead of remote tts_url. Fetching detail per swipe would ruin the instant UX.
  }

  @override
  void dispose() {
    _recordDwellTime(); // Record dwell for the last viewed article
    _stop();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final feedState = ref.watch(
      widget.isLocationFeed
          ? locationFeedNotifierProvider
          : feedNotifierProvider,
    );
    final mixedFeed = ref.watch(mixedFeedProvider).value;
    final ads = (mixedFeed?['ads'] as List?)?.cast<AdModel>() ?? [];
    final posters =
        (mixedFeed?['posters'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final quote = mixedFeed?['quote'] as Map<String, dynamic>?;

    if (feedState.articles.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: isDark
            ? AppColors.backgroundDark
            : AppColors.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : const Color(0xFF374151),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add_circle_outline,
              color: isDark ? Colors.white : Colors.black,
              size: 28,
            ),
            onPressed: () {
              final authState = ref.read(authNotifierProvider);
              bool isRegistered = authState.status == AuthStatus.authenticated;

              if (!isRegistered) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NewsUploadScreen(),
                  ),
                );
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Dismissible(
        key: const Key('article_detail_dismissible'),
        direction: DismissDirection.down,
        onDismissed: (_) => Navigator.of(context).pop(),
        child: PageView.builder(
          scrollDirection: Axis.vertical,
          controller: _pageController,
          allowImplicitScrolling: true,
          onPageChanged: _onPageChanged,
          itemCount:
              feedState.articles.length + (feedState.articles.length ~/ 4),
          itemBuilder: (context, index) {
            double delta = index - _currentPageValue;
            double scale = 1.0 - (delta.abs() * 0.04).clamp(0.0, 0.04);
            double opacity = 1.0 - (delta.abs() * 0.8).clamp(0.0, 1.0);

            Widget pageContent;

            // Inject extra item after every 4 articles
            if ((index + 1) % 5 == 0) {
              int extraCycle = ((index + 1) ~/ 5) % 4; // 1, 2, 3, 0

              if (extraCycle == 1) {
                pageContent = const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: PollCard(),
                  ),
                );
              } else if (extraCycle == 2) {
                if (ads.isNotEmpty) {
                  int adIndex = ((index ~/ 5) ~/ 4) % ads.length;
                  pageContent = Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: AdCard(ad: ads[adIndex]),
                    ),
                  );
                } else {
                  pageContent = const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: PollCard(),
                    ),
                  );
                }
              } else if (extraCycle == 3) {
                if (posters.isNotEmpty) {
                  int posterIndex = ((index ~/ 5) ~/ 4) % posters.length;
                  pageContent = Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: PosterCard(poster: posters[posterIndex]),
                    ),
                  );
                } else {
                  pageContent = const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: PollCard(),
                    ),
                  );
                }
              } else if (extraCycle == 0) {
                if (quote != null) {
                  pageContent = Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: QuoteCard(quote: quote),
                    ),
                  );
                } else {
                  pageContent = const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: PollCard(),
                    ),
                  );
                }
              } else {
                pageContent = const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: PollCard(),
                  ),
                );
              }
            } else {
              int articleIndex = index - (index ~/ 5);
              final article = feedState.articles[articleIndex];
              pageContent = _buildArticlePage(context, article, isDark, articleIndex);
            }

            return Opacity(
              opacity: opacity,
              child: Transform.scale(scale: scale, child: pageContent),
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNav(isDark, feedState.articles),
    );
  }

  Widget _buildArticlePage(
    BuildContext context,
    core_model.Article article,
    bool isDark,
    int articleIndex,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 220,
          color: isDark ? Colors.black26 : const Color(0xFFE5E7EB),
          child: article.imageUrl != null
              ? CustomNetworkImage(
                  imageUrl: article.imageUrl!,
                  fit: BoxFit.cover,
                )
              : Center(
                  child: Icon(
                    Icons.image,
                    size: 80,
                    color: AppColors.textSecondary,
                  ),
                ),
        ),

        Padding(
          padding: const EdgeInsets.only(left: 20, top: 12),
          child: InkWell(
            onTap: () {
              if (isPlaying) {
                _stop();
              } else {
                _speak(article);
              }
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(20),
                color: isDark
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : const Color(0xFFFF5A00).withValues(alpha: 0.08),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isPlaying
                        ? AppLocalizations.of(context).readingArticle
                        : AppLocalizations.of(context).listenToArticle,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (article.categoryName != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          article.categoryName!,
                          style: TextStyle(
                            color: isDark
                                ? AppColors.primary
                                : const Color(0xFFFF5A00),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    if (article.publishedAt != null)
                      Text(
                        '${article.publishedAt!.day}/${article.publishedAt!.month}/${article.publishedAt!.year}',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textSecondary
                              : const Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  article.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    height: 1.25,
                    color: isDark
                        ? AppColors.textDark
                        : const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      article.content != null && article.content!.isNotEmpty
                          ? article.content!
                          : (article.excerpt ?? ''),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 18,
                        height: 1.61,
                        color: isDark
                            ? AppColors.textDark
                            : const Color(0xFF374151),
                      ),
                    ),
                  ),
                ),
                
                if (_articleAds.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: AdCard(
                      ad: _articleAds[articleIndex % _articleAds.length],
                    ),
                  ),

                if (_recommendations.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24.0, bottom: 24.0),
                    child: RecommendationsCarousel(recommendations: _recommendations),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleReaction(core_model.Article article, String action) {
    return AuthGuard.guardAction(context, () async {
      final notifier = ref.read(
        widget.isLocationFeed ? locationFeedNotifierProvider.notifier : feedNotifierProvider.notifier
      );
      final currentReaction = article.userReaction;
      final isSameReaction = currentReaction == action;

      // Optimistic calculation
      String? newReaction;
      int newLikes = article.likesCount;
      int newDislikes = article.dislikesCount;

      if (isSameReaction) {
        newReaction = null;
        if (action == 'like') {
          newLikes = (newLikes - 1).clamp(0, 999999);
        } else {
          newDislikes = (newDislikes - 1).clamp(0, 999999);
        }
      } else {
        newReaction = action;
        if (currentReaction == 'like') {
          newLikes = (newLikes - 1).clamp(0, 999999);
        } else if (currentReaction == 'dislike') {
          newDislikes = (newDislikes - 1).clamp(0, 999999);
        }
        
        if (action == 'like') {
          newLikes++;
        } else {
          newDislikes++;
        }
      }

      // Optimistic update
      final updatedArticle = article.copyWith(
        userReaction: newReaction,
        likesCount: newLikes,
        dislikesCount: newDislikes,
      );
      notifier.updateArticle(updatedArticle);

      try {
        final homeRepo = ref.read(homeRepositoryProvider);
        await homeRepo.reactToArticle(article.slug, action);
      } catch (e) {
        // Revert on failure
        notifier.updateArticle(article);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.errorMessage)),
          );
        }
      }
    });
  }

  Widget _buildBottomNav(bool isDark, List<core_model.Article> articles) {
    if ((_currentIndex + 1) % 5 == 0) {
      return const SizedBox.shrink(); // hide bottom nav for extra items
    }

    int articleIndex = _currentIndex - (_currentIndex ~/ 5);
    if (articleIndex >= articles.length) return const SizedBox.shrink();

    final currentArticle = articles[articleIndex];
    final loc = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      height: 64 + bottomPadding,
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      padding: EdgeInsets.only(left: 16, right: 16, bottom: bottomPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionItem(
            currentArticle.userReaction == 'like'
                ? Icons.thumb_up
                : Icons.thumb_up_alt_outlined,
            '${currentArticle.likesCount > 0 ? currentArticle.likesCount : loc.actionLike}',
            () => _handleReaction(currentArticle, 'like'),
            color: currentArticle.userReaction == 'like'
                ? AppColors.primary
                : null,
          ),
          _buildActionItem(
            currentArticle.userReaction == 'dislike'
                ? Icons.thumb_down
                : Icons.thumb_down_alt_outlined,
            loc.actionDislike,
            () => _handleReaction(currentArticle, 'dislike'),
            color: currentArticle.userReaction == 'dislike'
                ? Colors.red
                : null,
          ),
          InkWell(
            onTap: () {
              final content = currentArticle.excerpt?.isNotEmpty == true
                  ? '${currentArticle.excerpt}\n\n'
                  : '';
              final baseUrl = AppConfig.backendBaseUrl.replaceAll(
                'api/v1/',
                '',
              );
              final link = '${baseUrl}articles/${currentArticle.id}';
              final fallbackText =
                  '${currentArticle.title}\n\n$contentమరిన్ని వివరాల కోసం: $link';

              CustomShareSheet.show(
                context,
                text: fallbackText,
                url: link,
                onMoreTap: () {
                  SharePlus.instance.share(ShareParams(text: fallbackText));
                },
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.share_outlined,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    loc.actionShare,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildActionItem(
            Icons.comment_outlined,
            '${currentArticle.commentsCount > 0 ? currentArticle.commentsCount : loc.actionComment}',
            () => CommentsBottomSheet.show(
              context, 
              articleSlug: currentArticle.slug, 
              commentsCount: currentArticle.commentsCount
            ),
          ),

          BlocBuilder<SavedArticlesCubit, List<core_model.Article>>(
            builder: (context, savedArticles) {
              final isSaved = context.read<SavedArticlesCubit>().isSaved(
                currentArticle.id,
              );
              return _buildActionItem(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                loc.actionSave,
                () {
                  AuthGuard.guardAction(context, () {
                    context.read<SavedArticlesCubit>().toggleSave(
                      currentArticle,
                    );
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isSaved ? loc.removedFromSaved : loc.savedToBookmarks,
                        ),
                        backgroundColor: AppColors.primary,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  });
                },
                color: isSaved ? AppColors.primary : null,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color ?? const Color(0xFF4B5563), size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color ?? const Color(0xFF4B5563),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
