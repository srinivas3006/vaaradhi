import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:varadhi/core/models/article.dart';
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

  void _onPageChanged(int index, List<Article> articles) async {
    await _stop();
    if (!mounted) return;
    setState(() {
      _currentIndex = index;
    });

    if (index >= articles.length - 3) {
      context.read<NewsBloc>().add(const LoadMoreNews());
    }
    
    // Fetch details/reactions for the current article
    context.read<ArticleDetailCubit>().fetchArticleDetail(articles[index]);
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
        backgroundColor: Colors.black, // Immersive full screen
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
            onPressed: _navigateToMain,
          ),
        ),
        body: BlocBuilder<NewsBloc, NewsState>(
          builder: (context, state) {
            List<Article> displayArticles = [];
            if (state is NewsLoaded && state.articles.isNotEmpty) {
               displayArticles = state.articles;
             } else {
               // DUMMY DATA FOR TESTING
               displayArticles = [
                  Article(id: 'dummy1', title: 'ట్రంప్ ఒక్కడు పోతే అంత సెట్... (Trump goes, everything sets)', summary: 'This is a mocked news article for testing the Top News Feed screen. ఈ వార్త కేవలం టెస్టింగ్ కోసం మాత్రమే సృష్టించబడింది. (This news is created only for testing.) यह समाचार केवल परीक्षण के लिए बनाया गया है।', content: '', category: 'రాజకీయాలు', timeAgo: 'Just now', imageUrl: 'https://images.unsplash.com/photo-1515694346937-94d85e41e6f0?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80', views: '1.2k'),
                  Article(id: 'dummy2', title: 'ప్రత్యేక ఇంటర్వ్యూ: తాజా రాజకీయ పరిణామాలపై చర్చ', summary: 'ముఖ్యమంత్రి తాజా నిర్ణయాలపై విపక్షాల స్పందన. మరిన్ని వివరాలు ఈ ప్రత్యేక కథనంలో చదవండి.', content: '', category: 'జాతీయం', timeAgo: '1 hour ago', imageUrl: 'https://images.unsplash.com/photo-1611162617474-5b21e879e113?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80', views: '3.4k'),
                  Article(id: 'dummy3', title: 'వారధి ఎక్స్‌క్లూజివ్: కొత్త ప్రభుత్వ పథకాలు', summary: 'నిరుద్యోగ యువత కోసం కొత్త పథకాలను ప్రకటించిన ప్రభుత్వం. దరఖాస్తు చేసుకోవడం ఎలాగో తెలుసుకోండి.', content: '', category: 'విద్య', timeAgo: '3 hours ago', imageUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80', views: '5k'),
               ];
             }

            // Ensure we fetch reactions for the first item
            if (_currentIndex == 0 && state is NewsLoaded && state.articles.isNotEmpty) {
               context.read<ArticleDetailCubit>().fetchArticleDetail(displayArticles[0]);
            }

            return PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: displayArticles.length,
              onPageChanged: (index) => _onPageChanged(index, displayArticles),
              itemBuilder: (context, index) {
                final article = displayArticles[index];
                return Column(
                  children: [
                    // 1. TOP HALF: Image block
                    Expanded(
                      flex: 40,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: displayArticles.isEmpty ? '' : displayArticles[index].imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(color: const Color(0xFF1E1E1E)),
                            errorWidget: (context, url, error) => Container(
                              color: const Color(0xFF1E1E1E),
                              child: const Icon(Icons.broken_image, color: Colors.white54, size: 50),
                            ),
                          ),
                          Positioned(
                            top: 0, left: 0, right: 0, height: 100,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.black87, Colors.transparent],
                                ),
                              ),
                            ),
                          ),
                        ]
                      )
                    ),
                    // 2. BOTTOM HALF: Text Content
                    Expanded(
                      flex: 60,
                      child: _buildNewsCard(article, context)
                    )
                  ]
                );
              }
            );
          },
        ),
      )
    );
  }

  Widget _buildNewsCard(Article article, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loc = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    // Design system colors matching the image
    final backgroundColor = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE2E2E2);
    final textColor = isDark ? Colors.white70 : Colors.black87;
    final titleColor = isDark ? Colors.white : Colors.black;

    return Container(
      color: backgroundColor,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row: TTS Button & Time Ago
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // TTS Button
                      InkWell(
                        onTap: () {
                          if (isPlaying) {
                            _stop();
                          } else {
                            _speak(article);
                          }
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary, width: 1.5),
                            color: isDark ? Colors.black26 : Colors.transparent,
                          ),
                          child: Icon(
                            isPlaying ? Icons.stop : Icons.volume_up,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                      ),
                      // Time Ago
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 16, color: titleColor),
                          const SizedBox(width: 4),
                          Text(article.timeAgo, style: TextStyle(fontSize: 14, color: titleColor, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Headline
                  Text(
                    article.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Description
                  Text(
                    article.summary,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          // Bottom Section: Action Bar
          _buildBottomActionBar(article, isDark, loc, bottomPadding),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(Article article, bool isDark, AppLocalizations loc, double bottomPadding) {
    return Container(
      margin: EdgeInsets.only(left: 12, right: 12, bottom: bottomPadding > 0 ? bottomPadding : 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade400, width: 1),
      ),
      child: BlocBuilder<ArticleDetailCubit, ArticleDetailState>(
        builder: (context, state) {
          Map<String, String> reactions = {};
          if (state is ArticleDetailLoaded) {
            reactions = state.reactions;
          }

          final actionIconColor = isDark ? Colors.white : Colors.black;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Like
              _buildActionIcon(
                reactions[article.id] == 'like' ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
                () => context.read<ArticleDetailCubit>().toggleReaction(article.id, 'like'),
                color: reactions[article.id] == 'like' ? AppColors.primary : actionIconColor,
              ),
              // Dislike
              _buildActionIcon(
                reactions[article.id] == 'dislike' ? Icons.thumb_down : Icons.thumb_down_alt_outlined,
                () => context.read<ArticleDetailCubit>().toggleReaction(article.id, 'dislike'),
                color: reactions[article.id] == 'dislike' ? Colors.red : actionIconColor,
              ),
              // Central Share Button
              InkWell(
                onTap: () {
                  SharePlus.instance.share(ShareParams(
                    text: '${article.title}\n\n${article.summary}\n\nRead more at Varadhi App.'
                  ));
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.share, color: Colors.black, size: 22),
                ),
              ),
              // Comment
              _buildActionIcon(
                Icons.chat_bubble_outline, 
                () {
                  CommentsBottomSheet.show(context);
                },
                color: actionIconColor,
              ),
              // Bookmark
              _buildActionIcon(
                Icons.bookmark_border,
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(loc.savedToBookmarks),
                      backgroundColor: AppColors.primary,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                color: actionIconColor,
              ),
              // More Options (3 dots)
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: actionIconColor, size: 26),
                color: isDark ? const Color(0xFF2C2C2E) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$value option selected'),
                      backgroundColor: AppColors.primary,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'Report',
                    child: Row(
                      children: [
                        const Icon(Icons.report_problem_outlined, color: Colors.red, size: 20),
                        const SizedBox(width: 12),
                        const Text('Report', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Not Interested',
                    child: Row(
                      children: [
                        Icon(Icons.visibility_off_outlined, color: isDark ? Colors.grey[400] : Colors.grey[700], size: 20),
                        const SizedBox(width: 12),
                        Text('Not Interested', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Copy Link',
                    child: Row(
                      children: [
                        Icon(Icons.link, color: isDark ? Colors.grey[400] : Colors.grey[700], size: 20),
                        const SizedBox(width: 12),
                        Text('Copy Link', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, VoidCallback onTap, {Color color = Colors.white}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Icon(icon, color: color, size: 26),
      ),
    );
  }
}
