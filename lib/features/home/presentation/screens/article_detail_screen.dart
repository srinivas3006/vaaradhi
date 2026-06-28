import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:varadhi/core/state/auth_cubit.dart';
import 'package:varadhi/features/news/presentation/pages/news_upload_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/profile_screen.dart';
import 'package:varadhi/features/news/presentation/widgets/comments_bottom_sheet.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import '../providers/feed_notifier.dart';
import '../providers/home_provider.dart';
import '../../data/models/article_model.dart';
import '../../data/models/article_detail_model.dart';

class ArticleDetailScreen extends ConsumerStatefulWidget {
  final int initialIndex;
  final bool isLocationFeed;

  const ArticleDetailScreen({
    super.key,
    required this.initialIndex,
    this.isLocationFeed = false,
  });

  @override
  ConsumerState<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  late FlutterTts flutterTts;
  late PageController _pageController;
  late int _currentIndex;
  late double _currentPageValue;
  bool isPlaying = false;
  
  // Track loaded details by slug
  final Map<String, ArticleDetailModel> _loadedDetails = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _currentPageValue = widget.initialIndex.toDouble();
    _pageController.addListener(() {
      if (mounted) {
        setState(() {
          _currentPageValue = _pageController.page ?? widget.initialIndex.toDouble();
        });
      }
    });
    initTts();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchFullArticle(_currentIndex);
    });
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

  Future _speak(ArticleModel article, ArticleDetailModel? detail) async {
    String langCode = Localizations.localeOf(context).languageCode;
    String ttsLang = "te-IN";
    if (langCode == 'en') ttsLang = "en-US";
    if (langCode == 'hi') ttsLang = "hi-IN";
    
    await flutterTts.setLanguage(ttsLang);
    
    // strip HTML for text to speech if content exists
    var textToRead = "${article.title}. ${detail?.content ?? article.excerpt ?? ''}";
    textToRead = textToRead.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ' '); // Basic HTML stripping
    
    await flutterTts.speak(textToRead);
  }

  Future _stop() async {
    await flutterTts.stop();
    if (mounted) setState(() => isPlaying = false);
  }

  void _onPageChanged(int index) async {
    await _stop(); // Stop ghost audio
    setState(() {
      _currentIndex = index;
    });

    final feedState = ref.read(widget.isLocationFeed ? locationFeedNotifierProvider : feedNotifierProvider);
    
    // Pagination Trigger for Infinite Scroll
    if (index >= feedState.articles.length - 3 && feedState.hasMore) {
      ref.read(widget.isLocationFeed ? locationFeedNotifierProvider.notifier : feedNotifierProvider.notifier).fetchNextPage();
    }
    
    _fetchFullArticle(index);
  }

  void _fetchFullArticle(int index) {
    final feedState = ref.read(widget.isLocationFeed ? locationFeedNotifierProvider : feedNotifierProvider);
    if (index >= feedState.articles.length) return;
    
    final article = feedState.articles[index];
    if (!_loadedDetails.containsKey(article.slug)) {
      ref.read(articleDetailProvider(article.slug).future).then((detail) {
        if (mounted) {
          setState(() {
            _loadedDetails[article.slug] = detail;
          });
        }
      }).catchError((e) {
        debugPrint("Failed to fetch detail for ${article.slug}: $e");
      });
    }
  }

  @override
  void dispose() {
    _stop();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final feedState = ref.watch(widget.isLocationFeed ? locationFeedNotifierProvider : feedNotifierProvider);
    
    if (feedState.articles.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    return Scaffold(
      backgroundColor: Colors.black, // Dark background stops 3D seam flickering
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : const Color(0xFF374151)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: isDark ? Colors.white : Colors.black, size: 28),
            onPressed: () {
              bool isRegistered = context.read<AuthCubit>().state.isLoggedIn; 

              if (!isRegistered) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NewsUploadScreen()),
                );
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        controller: _pageController,
        allowImplicitScrolling: true,
        onPageChanged: _onPageChanged,
        itemCount: feedState.articles.length,
        itemBuilder: (context, index) {
          final article = feedState.articles[index];
          final detail = _loadedDetails[article.slug];
          
          double delta = index - _currentPageValue;
          Matrix4 matrix = Matrix4.identity()..setEntry(3, 2, 0.0015);
          double rotationAngle = delta * (math.pi / 2);
          matrix.rotateX(rotationAngle);
          double translationY = delta * MediaQuery.of(context).size.height;
          // ignore: deprecated_member_use
          matrix.translate(0.0, translationY);

          return Transform(
            transform: matrix,
            alignment: delta >= 0 ? Alignment.topCenter : Alignment.bottomCenter,
            child: _buildArticlePage(context, article, detail, isDark),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNav(isDark, feedState.articles),
    );
  }

  Widget _buildArticlePage(BuildContext context, ArticleModel article, ArticleDetailModel? detail, bool isDark) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(), // Static Way2News fit
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 220,
            color: isDark ? Colors.black26 : const Color(0xFFE5E7EB),
            child: article.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: article.imageUrl!,
                    fit: BoxFit.cover,
                    memCacheWidth: 600, // RAM protection
                    placeholder: (context, url) => Container(color: Colors.grey[300]),
                    errorWidget: (context, url, error) => Center(
                      child: Icon(Icons.image_not_supported, size: 80, color: AppColors.textSecondary),
                    ),
                  )
                : Center(
                    child: Icon(Icons.image, size: 80, color: AppColors.textSecondary),
                  ),
          ),
          
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 12),
            child: InkWell(
              onTap: () {
                if (isPlaying) {
                  _stop();
                } else {
                  _speak(article, detail);
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(20),
                  color: isDark ? AppColors.primary.withValues(alpha: 0.1) : const Color(0xFFFF5A00).withValues(alpha: 0.08),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: AppColors.primary, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      isPlaying ? AppLocalizations.of(context).readingArticle : AppLocalizations.of(context).listenToArticle,
                      style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (article.categoryName != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.primary.withValues(alpha: 0.1) : const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          article.categoryName!,
                          style: TextStyle(
                            color: isDark ? AppColors.primary : const Color(0xFFFF5A00),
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
                          color: isDark ? AppColors.textSecondary : const Color(0xFF6B7280),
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
                    color: isDark ? AppColors.textDark : const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 16),
                
                if (detail != null && detail.content != null)
                  HtmlWidget(
                    detail.content!,
                    textStyle: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                      height: 1.61,
                      color: isDark ? AppColors.textDark : const Color(0xFF374151),
                    ),
                  )
                else
                  Text(
                    article.excerpt ?? 'Loading...',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                      height: 1.61,
                      color: isDark ? AppColors.textDark : const Color(0xFF374151),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(bool isDark, List<ArticleModel> articles) {
    if (_currentIndex >= articles.length) return const SizedBox.shrink();
    
    final currentArticle = articles[_currentIndex];
    final loc = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    
    // We mock reactions for now until Riverpod reaction implementation is ready
    Map<String, String> reactions = {};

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
            reactions[currentArticle.slug] == 'like' ? Icons.thumb_up : Icons.thumb_up_alt_outlined, 
            loc.actionLike, 
            () {
              // Context toggle logic goes here
            },
            color: reactions[currentArticle.slug] == 'like' ? AppColors.primary : null,
          ),
          _buildActionItem(
            reactions[currentArticle.slug] == 'dislike' ? Icons.thumb_down : Icons.thumb_down_alt_outlined, 
            loc.actionDislike, 
            () {},
            color: reactions[currentArticle.slug] == 'dislike' ? Colors.red : null,
          ),
          InkWell(
            onTap: () {
              SharePlus.instance.share(ShareParams(text: '${currentArticle.title}\n\n${currentArticle.excerpt ?? ''}\n\nRead more at Varadhi App.'));
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.share_outlined, color: AppColors.primary, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    loc.actionShare,
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          _buildActionItem(Icons.comment_outlined, loc.actionComment, () => CommentsBottomSheet.show(context)),
          
          // Using dummy bloc for saved articles right now to preserve logic as requested
          BlocBuilder<SavedArticlesCubit, dynamic>(
            builder: (context, savedArticles) {
              final isSaved = context.read<SavedArticlesCubit>().isSaved(currentArticle.slug);
              return _buildActionItem(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                loc.actionSave,
                () {
                  // Muted due to model mismatch. Snackbar shown only
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isSaved ? loc.removedFromSaved : loc.savedToBookmarks),
                      backgroundColor: AppColors.primary,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                color: isSaved ? AppColors.primary : null,
              );
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionItem(IconData icon, String label, VoidCallback onTap, {Color? color}) {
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
            Text(label, style: TextStyle(fontSize: 10, color: color ?? const Color(0xFF4B5563))),
          ],
        ),
      ),
    );
  }
}
