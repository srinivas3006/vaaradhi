import 'package:flutter/material.dart';
import '../data/mock_news.dart';
import '../models/news_article.dart';
import '../theme/app_theme.dart';
import '../widgets/category_bar.dart';
import '../widgets/coin_badge.dart';
import '../widgets/news_feed_card.dart';
import 'news_detail_screen.dart';
import 'search_screen.dart';

class NewsFeedTab extends StatefulWidget {
  const NewsFeedTab({super.key});

  @override
  State<NewsFeedTab> createState() => _NewsFeedTabState();
}

class _NewsFeedTabState extends State<NewsFeedTab> {
  int _selectedCategory = 0;
  late List<NewsArticle> _articles;
  final PageController _pageController = PageController(viewportFraction: 1);

  @override
  void initState() {
    super.initState();
    _articles = List.of(mockArticles);
  }

  List<NewsArticle> get _filtered {
    final category = categories[_selectedCategory];
    if (category == 'For You' || category == 'Trending') return _articles;
    return _articles.where((a) => a.category == category).toList();
  }

  void _toggleLike(NewsArticle article) {
    setState(() => article.isLiked = !article.isLiked);
  }

  void _toggleBookmark(NewsArticle article) {
    setState(() => article.isBookmarked = !article.isBookmarked);
  }

  void _share(NewsArticle article) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing "${article.title}"'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feed = _filtered;
    return Column(
      children: [
        // Top app bar
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.bolt_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                const Text(
                  'DailyBuzz',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const Spacer(),
                const CoinBadge(),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.search, color: AppColors.textDark),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        CategoryBar(
          categories: categories,
          selectedIndex: _selectedCategory,
          onSelected: (index) {
            setState(() => _selectedCategory = index);
            _pageController.jumpToPage(0);
          },
        ),
        const SizedBox(height: 6),
        // Vertical snapping feed
        Expanded(
          child: feed.isEmpty
              ? const Center(
                  child: Text(
                    'No stories in this category yet.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : PageView.builder(
                  key: ValueKey(_selectedCategory),
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: feed.length,
                  itemBuilder: (context, index) {
                    final article = feed[index];
                    return NewsFeedCard(
                      article: article,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NewsDetailScreen(article: article),
                          ),
                        );
                      },
                      onLike: () => _toggleLike(article),
                      onBookmark: () => _toggleBookmark(article),
                      onShare: () => _share(article),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
