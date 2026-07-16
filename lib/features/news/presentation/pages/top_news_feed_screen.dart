import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:varadhi/core/models/article.dart';
import 'package:varadhi/core/models/unified_feed_item.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/features/news/presentation/bloc/news_bloc.dart';
import 'package:varadhi/features/news/presentation/bloc/news_event.dart';
import 'package:varadhi/features/news/presentation/bloc/news_state.dart';
import 'package:varadhi/features/news/presentation/bloc/article_detail_cubit.dart';
import 'package:varadhi/features/news/presentation/bloc/article_detail_state.dart';
import 'package:varadhi/core/navigation/main_navigation.dart';
import 'package:varadhi/features/news/presentation/widgets/comments_bottom_sheet.dart';
import 'package:share_plus/share_plus.dart';
import 'package:varadhi/core/di/injection.dart';
import 'package:varadhi/core/repositories/article_repository.dart';

class TopNewsFeedScreen extends StatefulWidget {
  const TopNewsFeedScreen({super.key});

  @override
  State<TopNewsFeedScreen> createState() => _TopNewsFeedScreenState();
}

class _TopNewsFeedScreenState extends State<TopNewsFeedScreen> {
  late FlutterTts flutterTts;
  late PageController _pageController;
  int _currentIndex = 0;
  bool isPlaying = false;
  bool _showOverlay = false;
  
  // Analytics Tracking
  DateTime _pageEntryTime = DateTime.now();

  void _toggleOverlay() {
    if (mounted) {
      setState(() {
        _showOverlay = !_showOverlay;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    initTts();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsBloc>().add(const FetchHomeNews());
    });
  }

  initTts() async {
    flutterTts = FlutterTts();
    await flutterTts.setVolume(1.0);
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setPitch(1.0);

    flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          isPlaying = false;
        });
      }
    });
  }

  Future _speak(Article article) async {
    if (!mounted) return;
    setState(() => isPlaying = true);

    String langCode = Localizations.localeOf(context).languageCode;
    String ttsLang = "te-IN";
    if (langCode == 'en') ttsLang = "en-US";
    if (langCode == 'hi') ttsLang = "hi-IN";

    await flutterTts.setLanguage(ttsLang);
    var textToRead = "${article.title}. ${article.summary}";
    await flutterTts.speak(textToRead);
  }

  Future _stop() async {
    await flutterTts.stop();
    if (mounted) setState(() => isPlaying = false);
  }
  
  void _recordDwell(UnifiedFeedItem oldItem) {
    if (oldItem.type != FeedItemType.ad) {
      final seconds = DateTime.now().difference(_pageEntryTime).inSeconds;
      if (seconds >= 2) {
        sl<ArticleRepository>().recordDwell(oldItem.id, seconds);
      }
    }
  }

  void _onPageChanged(int index, List<UnifiedFeedItem> items) async {
    await _stop();
    if (!mounted) return;
    
    // Record dwell for the previous item
    if (_currentIndex < items.length) {
      _recordDwell(items[_currentIndex]);
    }
    
    _pageEntryTime = DateTime.now();
    
    setState(() {
      _currentIndex = index;
    });
    
    final currentItem = items[index];
    
    // Record impression for new item
    if (currentItem.type != FeedItemType.ad) {
      sl<ArticleRepository>().recordImpression(currentItem.id);
    }

    if (index >= items.length - 3) {
      context.read<NewsBloc>().add(const LoadMoreNews());
    }
    
    // Fetch details/reactions for the current article if it's an article/video
    if (currentItem.articleData != null) {
      context.read<ArticleDetailCubit>().fetchArticleDetail(currentItem.articleData!);
    }
  }

  void _navigateToMain() {
    _stop();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainNavigation()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _navigateToMain();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: BlocBuilder<NewsBloc, NewsState>(
          builder: (context, state) {
            if (state is NewsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            List<UnifiedFeedItem> displayItems = [];
            if (state is NewsLoaded) {
               displayItems = state.articles;
            } else if (state is NewsError) {
               return Center(child: Text(state.message, style: const TextStyle(color: Colors.grey)));
            }

            if (displayItems.isEmpty) {
               return Center(child: Text(AppLocalizations.of(context).noArticlesFound, style: const TextStyle(color: Colors.grey)));
            }

            // Record first impression and prefetch
            if (_currentIndex == 0 && state is NewsLoaded && displayItems.isNotEmpty) {
               final firstItem = displayItems[0];
               if (firstItem.articleData != null) {
                 context.read<ArticleDetailCubit>().fetchArticleDetail(firstItem.articleData!);
               }
               // Fire impression if not already fired
               sl<ArticleRepository>().recordImpression(firstItem.id);
            }

            return Stack(
              children: [
                GestureDetector(
                  onTap: _toggleOverlay,
                  child: PageView.builder(
                    controller: _pageController,
                    scrollDirection: Axis.vertical,
                    physics: const PageScrollPhysics(), 
                    itemCount: displayItems.length,
                    onPageChanged: (index) => _onPageChanged(index, displayItems),
                    itemBuilder: (context, index) {
                      final item = displayItems[index];
                      final isActive = index == _currentIndex;
                      return _buildFeedCard(item, isActive, context);
                    }
                  ),
                ),
                _buildTopOverlay(),
                _buildBottomOverlay(),
              ],
            );
          },
        ),
      )
    );
  }

  Widget _buildTopOverlay() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        opacity: _showOverlay ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white38, width: 1),
                    ),
                    child: const Icon(Icons.person_outline, color: Colors.white, size: 24),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white38, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2), 
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(AppLocalizations.of(context).topNewsMain, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: Text(AppLocalizations.of(context).topNewsLocal, style: const TextStyle(color: Colors.white70)),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white38, width: 1),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomOverlay() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        opacity: _showOverlay ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom, top: 12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.85),
            border: const Border(top: BorderSide(color: Colors.white24, width: 0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(Icons.home_outlined, AppLocalizations.of(context).bottomNavHome, false),
              _buildBottomNavItem(Icons.article_outlined, AppLocalizations.of(context).bottomNavNews, true),
              _buildBottomNavItem(Icons.refresh_outlined, AppLocalizations.of(context).bottomNavReload, false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, bool isActive) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? Colors.white : Colors.white60, size: 26),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.white60,
              fontSize: 12,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedCard(UnifiedFeedItem item, bool isActive, BuildContext context) {
    if (item.type == FeedItemType.ad) {
      return _buildAdCard(item, isActive, context);
    } else {
      return _buildSwipeCard(item.articleData!, item.type, isActive, context);
    }
  }

  Widget _buildAdCard(UnifiedFeedItem item, bool isActive, BuildContext context) {
    final adData = item.rawData ?? {};
    final title = adData['title'] ?? 'Sponsored';
    final imageUrl = adData['image_url'] ?? adData['thumbnail_url'] ?? '';
    final destUrl = adData['destination_url'] ?? '';

    return Container(
      margin: const EdgeInsets.only(left: 12, right: 12, top: 76, bottom: 84),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isNotEmpty)
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
            ),
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('ADVERTISEMENT', style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.2)),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (destUrl.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        onPressed: () => launchUrl(Uri.parse(destUrl)),
                        child: const Text('LEARN MORE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSwipeCard(Article article, FeedItemType type, bool isActive, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loc = AppLocalizations.of(context);
    
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white70 : Colors.black87;
    final titleColor = isDark ? Colors.white : Colors.black;

    final isVideo = type == FeedItemType.video;

    return Container(
      margin: const EdgeInsets.only(left: 12, right: 12, top: 76, bottom: 84),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black54 : Colors.black12,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: article.imageUrl.isNotEmpty ? article.imageUrl : '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: isDark ? const Color(0xFF2C2C2E) : Colors.grey[300]),
                  errorWidget: (context, url, error) => Container(
                    color: isDark ? const Color(0xFF2C2C2E) : Colors.grey[300],
                    child: const Icon(Icons.broken_image, color: Colors.grey, size: 50),
                  ),
                ),
                Positioned(
                  top: 0, left: 0, right: 0, height: 80,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black54, Colors.transparent],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0, left: 0, right: 0, height: 80,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black87, Colors.transparent],
                      ),
                    ),
                  ),
                ),
                if (isVideo)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.play_arrow, color: Colors.white, size: 40),
                    ),
                  ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: _navigateToMain,
                          child: _circleIcon(Icons.arrow_back),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.access_time, size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              article.timeAgo,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          if (isPlaying) {
                            _stop();
                          } else {
                            _speak(article);
                          }
                        },
                        child: _circleIcon(isPlaying ? Icons.stop : Icons.volume_up, iconColor: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (article.sourceName.isNotEmpty) ...[
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.primary.withOpacity(0.2),
                          child: Text(
                            article.sourceName[0].toUpperCase(),
                            style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          article.sourceName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: titleColor,
                          ),
                        ),
                      ],
                      const Spacer(),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      article.summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: textColor,
                      ),
                    ),
                  ),
                  const Divider(height: 16),
                  _buildActionRow(article, isDark, loc),
                  Center(
                    child: AnimatedOpacity(
                      opacity: isActive ? 0.6 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(Icons.keyboard_arrow_up_rounded, size: 20, color: isDark ? Colors.white54 : Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIcon(IconData icon, {Color iconColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: iconColor, size: 24),
    );
  }

  Widget _buildActionRow(Article article, bool isDark, AppLocalizations loc) {
    return BlocBuilder<ArticleDetailCubit, ArticleDetailState>(
      builder: (context, state) {
        Map<String, String> reactions = {};
        if (state is ArticleDetailLoaded) {
          reactions = state.reactions;
        }
        final actionIconColor = isDark ? Colors.white70 : Colors.grey[700];

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _actionItem(
              Icons.share_outlined, 
              loc.actionShare,
              actionIconColor!,
              () {
                SharePlus.instance.share(ShareParams(
                  text: '${article.title}\n\n${article.summary}\n\nRead more at Varadhi App.'
                ));
              },
            ),
            _actionItem(
              Icons.bookmark_border, 
              loc.actionSave,
              actionIconColor,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(loc.savedToBookmarks),
                    backgroundColor: AppColors.primary,
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
            _actionItem(
              Icons.mode_comment_outlined, 
              loc.actionComment,
              actionIconColor,
              () {
                CommentsBottomSheet.show(context);
              },
            ),
            _actionItem(
              reactions[article.id] == 'like' ? Icons.thumb_up : Icons.thumb_up_outlined, 
              loc.actionLike,
              reactions[article.id] == 'like' ? AppColors.primary : actionIconColor,
              () => context.read<ArticleDetailCubit>().toggleReaction(article.id, 'like'),
            ),
          ],
        );
      },
    );
  }

  Widget _actionItem(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Column(
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
