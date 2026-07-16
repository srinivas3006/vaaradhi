import 'package:flutter/material.dart';

/// Way2News-style vertical news feed:
/// - Full-bleed image on top half
/// - White rounded "card" with headline, source, time
/// - Snap-to-page vertical swipe (one full article per swipe)
/// - Action row: share / bookmark / comment counts
///
/// Drop NewsFeedScreen(articles: yourList) into your app.

class NewsArticle {
  final String headline;
  final String source;
  final String sourceLogoUrl;
  final String imageUrl;
  final String timeAgo;
  final int shareCount;
  final int commentCount;

  NewsArticle({
    required this.headline,
    required this.source,
    required this.sourceLogoUrl,
    required this.imageUrl,
    required this.timeAgo,
    this.shareCount = 0,
    this.commentCount = 0,
  });
}

class NewsFeedScreen extends StatefulWidget {
  final List<NewsArticle> articles;

  const NewsFeedScreen({super.key, required this.articles});

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: PageView.builder(
        controller: _controller,
        scrollDirection: Axis.vertical,
        // Snap exactly one article per swipe, no partial pages.
        physics: const PageScrollPhysics(),
        itemCount: widget.articles.length,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemBuilder: (context, index) => _ArticleCard(
          article: widget.articles[index],
          isActive: index == _currentIndex,
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final NewsArticle article;
  final bool isActive;

  const _ArticleCard({required this.article, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      height: screenHeight,
      child: Column(
        children: [
          // Top image section
          Expanded(
            flex: 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  article.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: Colors.grey[300]),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _circleIcon(Icons.arrow_back),
                        _circleIcon(Icons.more_vert),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom white card
          Expanded(
            flex: 11,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundImage: NetworkImage(article.sourceLogoUrl),
                        backgroundColor: Colors.grey[200],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        article.source,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• ${article.timeAgo}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: Text(
                      article.headline,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const Divider(height: 1),
                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _actionItem(Icons.share_outlined, 'Share'),
                      _actionItem(Icons.bookmark_border, 'Save'),
                      _actionItem(Icons.mode_comment_outlined,
                          '${article.commentCount}'),
                      _actionItem(Icons.thumb_up_outlined,
                          '${article.shareCount}'),
                    ],
                  ),

                  const SizedBox(height: 6),
                  Center(
                    child: AnimatedOpacity(
                      opacity: isActive ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: const Icon(Icons.keyboard_arrow_up_rounded,
                          size: 22),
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

  Widget _circleIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _actionItem(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey[700]),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[700])),
      ],
    );
  }
}

// ----------------------------------------------------------------
// Example usage — replace with your real API data
// ----------------------------------------------------------------
class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final articles = [
      NewsArticle(
        headline: 'Tech industry sees major shift toward on-device AI models',
        source: 'TechDaily',
        sourceLogoUrl: 'https://picsum.photos/id/237/100/100',
        imageUrl: 'https://picsum.photos/id/1018/900/1200',
        timeAgo: '2h ago',
        shareCount: 134,
        commentCount: 28,
      ),
      NewsArticle(
        headline: 'City announces new metro line connecting eastern suburbs',
        source: 'CityNews',
        sourceLogoUrl: 'https://picsum.photos/id/238/100/100',
        imageUrl: 'https://picsum.photos/id/1015/900/1200',
        timeAgo: '4h ago',
        shareCount: 56,
        commentCount: 9,
      ),
      NewsArticle(
        headline: 'Local cricket team advances to regional finals after thriller',
        source: 'SportsHub',
        sourceLogoUrl: 'https://picsum.photos/id/239/100/100',
        imageUrl: 'https://picsum.photos/id/1025/900/1200',
        timeAgo: '6h ago',
        shareCount: 210,
        commentCount: 47,
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NewsFeedScreen(articles: articles),
    );
  }
}

void main() {
  runApp(const DemoApp());
}
