import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/features/home/data/models.dart';
import 'package:varadhi/core/widgets/custom_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/features/news/presentation/bloc/news_bloc.dart';
import 'package:varadhi/features/news/presentation/bloc/news_event.dart';
import 'package:varadhi/features/news/presentation/bloc/news_state.dart';
import 'package:varadhi/features/news/presentation/bloc/article_detail_cubit.dart';
import 'package:varadhi/features/news/presentation/bloc/article_detail_state.dart';
import 'package:varadhi/features/news/presentation/pages/news_upload_screen.dart';
import 'package:varadhi/features/profile/presentation/pages/profile_screen.dart';
import 'package:varadhi/features/news/presentation/widgets/comments_bottom_sheet.dart';
import 'package:varadhi/core/config/app_config.dart';
import 'package:varadhi/core/utils/auth_guard.dart';

class ArticleDetailScreen extends ConsumerStatefulWidget {
  final List<Article> articles;
  final int initialIndex;

  const ArticleDetailScreen({
    super.key,
    required this.articles,
    required this.initialIndex,
  });

  @override
  ConsumerState<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  late FlutterTts flutterTts;
  late PageController _pageController;
  int _currentIndex = 0;
  double _currentPageValue = 0.0;
  bool isPlaying = false;
  
  late List<Article> _currentArticles;

  @override
  void initState() {
    super.initState();
    _currentArticles = List.from(widget.articles);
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
      if (_currentArticles.isNotEmpty) {
        context.read<ArticleDetailCubit>().fetchArticleDetail(_currentArticles[_currentIndex]);
      }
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

  Future _speak() async {
    String langCode = Localizations.localeOf(context).languageCode;
    String ttsLang = "te-IN";
    if (langCode == 'en') ttsLang = "en-US";
    if (langCode == 'hi') ttsLang = "hi-IN";
    
    await flutterTts.setLanguage(ttsLang);
    
    final currentArticle = _currentArticles[_currentIndex];
    var textToRead = "${currentArticle.title}. ${currentArticle.excerpt ?? ""}";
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

    // Pagination Trigger for Infinite Scroll
    if (index >= _currentArticles.length - 3) {
      _fetchMoreArticles();
    }
    
    // Fetch full article detail if content is empty
    _fetchFullArticle(index);
  }

  void _fetchMoreArticles() {
    context.read<NewsBloc>().add(const LoadMoreNews());
  }

  Future<void> _fetchFullArticle(int index) async {
    if (index >= 0 && index < _currentArticles.length) {
      context.read<ArticleDetailCubit>().fetchArticleDetail(_currentArticles[index]);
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
    
    return MultiBlocListener(
      listeners: [
        BlocListener<NewsBloc, NewsState>(
          listener: (context, state) {
            if (state is NewsLoaded) {
              setState(() {
                _currentArticles = List.from(state.articles);
              });
            }
          },
        ),
        BlocListener<ArticleDetailCubit, ArticleDetailState>(
          listener: (context, state) {
            if (state is ArticleDetailLoaded) {
              final updatedArticle = state.article;
              final index = _currentArticles.indexWhere((a) => a.id == updatedArticle.id);
              if (index != -1 && (updatedArticle.excerpt?.isNotEmpty ?? false) && (_currentArticles[index].excerpt?.isEmpty ?? true)) {
                setState(() {
                  _currentArticles[index] = updatedArticle;
                });
              }
            }
          },
        ),
      ],
      child: Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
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
              final authState = ref.read(authNotifierProvider);
              bool isRegistered = authState.status == AuthStatus.authenticated;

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
        itemCount: _currentArticles.length,
        itemBuilder: (context, index) {
          final article = _currentArticles[index];
          
          double delta = index - _currentPageValue;

          // Flipboard-style 3D flip around X-axis
          final double rotationAngle = delta * (3.14159 / 4); // max 45°
          final clamped = rotationAngle.clamp(-1.5708, 1.5708); // cap at ±90°

          return Transform(
            alignment: delta >= 0 ? Alignment.topCenter : Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // perspective
              ..rotateX(clamped),
            child: _buildArticlePage(context, article, isDark),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNav(isDark),
      ),
    );
  }

  Widget _buildArticlePage(BuildContext context, Article article, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 220,
          color: isDark ? Colors.black26 : const Color(0xFFE5E7EB),
          child: (article.imageUrl?.isNotEmpty ?? false)
              ? CustomNetworkImage(
                  imageUrl: article.imageUrl ?? "",
                  fit: BoxFit.cover,
                )
              : Center(
                  child: Icon(Icons.image, size: 80, color: AppColors.textSecondary),
                ),
        ),
        
        Padding(
          padding: const EdgeInsets.only(left: 20, top: 12),
          child: InkWell(
            onTap: isPlaying ? _stop : _speak,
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
        
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.primary.withValues(alpha: 0.1) : const Color(0xFFFFF0E6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        article.categoryName ?? "",
                        style: TextStyle(
                          color: isDark ? AppColors.primary : const Color(0xFFFF5A00),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      article.publishedAt?.toIso8601String().split("T")[0] ?? "",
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
                
                Expanded(
                  child: Text(
                    article.excerpt ?? "",
                    overflow: TextOverflow.fade,
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                      height: 1.61,
                      color: isDark ? AppColors.textDark : const Color(0xFF374151),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav(bool isDark) {
    final currentArticle = _currentArticles[_currentIndex];
    final loc = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    
    return BlocBuilder<ArticleDetailCubit, ArticleDetailState>(
      builder: (context, state) {
        Map<String, String> reactions = {};
        if (state is ArticleDetailLoaded) {
          reactions = state.reactions;
        }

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
                reactions[currentArticle.id] == 'like' ? Icons.thumb_up : Icons.thumb_up_alt_outlined, 
                loc.actionLike, 
                () => context.read<ArticleDetailCubit>().toggleReaction(currentArticle.id, 'like'),
                color: reactions[currentArticle.id] == 'like' ? AppColors.primary : null,
              ),
              _buildActionItem(
                reactions[currentArticle.id] == 'dislike' ? Icons.thumb_down : Icons.thumb_down_alt_outlined, 
                loc.actionDislike, 
                () => context.read<ArticleDetailCubit>().toggleReaction(currentArticle.id, 'dislike'),
                color: reactions[currentArticle.id] == 'dislike' ? Colors.red : null,
              ),
              InkWell(
                onTap: () {
                  final content = currentArticle.excerpt?.isNotEmpty == true ? '${currentArticle.excerpt}\n\n' : '';
                  final baseUrl = AppConfig.backendBaseUrl.replaceAll('api/v1/', '');
                  SharePlus.instance.share(ShareParams(text: '${currentArticle.title}\n\n$contentమరిన్ని వివరాల కోసం: ${baseUrl}articles/${currentArticle.id}'));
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
              _buildActionItem(Icons.comment_outlined, loc.actionComment, () => CommentsBottomSheet.show(context, articleSlug: currentArticle.slug)),
              BlocBuilder<SavedArticlesCubit, List<Article>>(
                builder: (context, savedArticles) {
                  final isSaved = context.read<SavedArticlesCubit>().isSaved(currentArticle.id);
                  return _buildActionItem(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    loc.actionSave,
                    () {
                      AuthGuard.guardAction(context, () {
                        context.read<SavedArticlesCubit>().toggleSave(currentArticle);
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isSaved ? loc.removedFromSaved : loc.savedToBookmarks),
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
      },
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
