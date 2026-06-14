import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:marquee/marquee.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';
import 'package:varadhi/core/state/preferences_cubit.dart';
import '../widgets/custom_search_delegate.dart';
import 'article_detail_screen.dart';
import 'notifications_screen.dart';
import '../../../profile/presentation/pages/profile_screen.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/models/article.dart';
import 'package:varadhi/core/utils/share_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategoryIndex = 0;

  // Generate Dummy News Data
  late List<Article> _allDummyNews = [];

  // Share system variables
  final GlobalKey _shareBoundaryKey = GlobalKey();
  Article? _articleToShare;
  bool _isSharing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _generateDummyData();
  }

  void _generateDummyData() {
    final categories = AppLocalizations.of(context).newsCategories;
    final titlesTe = [
      'రాష్ట్రంలో భారీ వర్షాలు: ఐదు జిల్లాల్లో హై అలర్ట్ జారీ చేసిన వాతావరణ శాఖ',
      'కొత్త విద్యా పథకం: విద్యార్థులకు ఉచిత ల్యాప్‌టాప్‌ల పంపిణీకి శ్రీకారం',
      'టెక్నాలజీ: సరికొత్త ఫీచర్లతో మార్కెట్లోకి వచ్చిన బడ్జెట్ స్మార్ట్‌ఫోన్',
      'క్రీడలు: ఫైనల్స్‌లో అద్భుత విజయం సాధించిన భారత జట్టు',
      'ఆర్థికం: ఈ ఆర్థిక సంవత్సరంలో ఊపందుకున్న వ్యాపార వృద్ధి రేటు',
    ];
    final titlesEn = [
      'Heavy Rains in State: Meteorological Dept issues High Alert in 5 districts',
      'New Education Scheme: Free laptops distribution for students starts',
      'Technology: Budget smartphone launched with brand new features',
      'Sports: Indian team secures a spectacular victory in finals',
      'Economy: Business growth rate accelerates in this fiscal year',
    ];
    final titlesHi = [
      'राज्य में भारी बारिश: मौसम विभाग ने 5 जिलों में जारी किया हाई अलर्ट',
      'नई शिक्षा योजना: छात्रों के लिए मुफ्त लैपटॉप वितरण शुरू',
      'तकनीकी: नए फीचर्स के साथ बजट स्मार्टफोन हुआ लॉन्च',
      'खेल: भारतीय टीम ने फाइनल में दर्ज की शानदार जीत',
      'अर्थव्यवस्था: इस वित्तीय वर्ष में व्यापार वृद्धि दर में तेजी',
    ];

    _allDummyNews = List.generate(50, (index) {
      final r = index % categories.length;
      final tIndex = index % 5;
      final lang = AppLocalizations.of(context).locale.languageCode;
      final title = lang == 'te' ? titlesTe[tIndex] : (lang == 'hi' ? titlesHi[tIndex] : titlesEn[tIndex]);
      final summary = lang == 'te' 
        ? 'తాజా పరిణామాల గురించి పూర్తి సమాచారం తెలుసుకోవడానికి ఈ ఆర్టికల్‌ను చదవండి. రాష్ట్ర ప్రభుత్వం తీసుకున్న ఈ నిర్ణయం ప్రజలకు ఎంతో ప్రయోజనకరం...'
        : (lang == 'hi' 
            ? 'नवीनतम विकास के बारे में पूरी जानकारी प्राप्त करने के लिए इस लेख को पढ़ें। राज्य सरकार द्वारा लिया गया यह निर्णय...'
            : 'Read this article to get full information about the latest developments. This decision taken by the state government...');

      return Article(
        id: index.toString(),
        imageUrl: 'https://picsum.photos/seed/$index/600/400',
        category: categories[r],
        title: title,
        summary: summary,
        views: '${(math.Random().nextDouble() * 50).toStringAsFixed(1)}k',
        timeAgo: '${(index % 12) + 1} ${lang == 'te' ? 'గంటల క్రితం' : (lang == 'hi' ? 'घंटे पहले' : 'hours ago')}',
      );
    });
  }

  Future<void> _handleRefresh() async {
    // Simulate network request
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _generateDummyData();
      _allDummyNews.shuffle();
    });
  }

  void _shareArticle(Article article) async {
    if (_isSharing) return; // Prevent multi-taps
    
    setState(() {
      _isSharing = true;
      _articleToShare = article;
    });

    // Wait for the UI to render the Offstage widget
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final fallbackText = '${article.title}\n\n${article.summary}\n\n👉 పూర్తి వార్త చదవండి: www.varadhi.app/news/${article.id}';
      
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
    final categories = AppLocalizations.of(context).newsCategories;
    final userPrefs = context.watch<PreferencesCubit>().state;

    // Filter news based on category and preferences
    final preferredNews = userPrefs.isEmpty 
        ? _allDummyNews 
        : _allDummyNews.where((news) => userPrefs.contains(news.category)).toList();

    final filteredNews = _selectedCategoryIndex == 0
        ? preferredNews
        : preferredNews.where((news) => news.category == categories[_selectedCategoryIndex]).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Varadhi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: AppColors.primary),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context, 
                delegate: CustomSearchDelegate(
                  newsList: _allDummyNews,
                  searchLabel: AppLocalizations.of(context).searchNews,
                )
              );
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
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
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
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isSelected = index == _selectedCategoryIndex;
                          return _buildCategoryTab(context, category, isSelected, index);
                        },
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
                filteredNews.isEmpty 
                  ? SliverFillRemaining(
                      child: Center(
                        child: Text(AppLocalizations.of(context).noArticlesInCategory, style: const TextStyle(color: AppColors.textSecondary)),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      sliver: SliverList.builder(
                        itemCount: filteredNews.length,
                        itemBuilder: (context, index) {
                          final news = filteredNews[index];

                          // Inject a bento-style grid block every 5 items
                          if (index % 5 == 0 && index != 0 && index + 1 < filteredNews.length) {
                            final nextNews = filteredNews[index + 1];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _buildCompactNewsCard(
                                      context: context,
                                      imageUrl: news.imageUrl,
                                      category: news.category,
                                      categoryColor: Colors.amber[700]!,
                                      title: news.title,
                                      articleData: news,
                                      filteredNews: filteredNews,
                                      index: index,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _buildCompactNewsCard(
                                      context: context,
                                      imageUrl: nextNews.imageUrl,
                                      category: nextNews.category,
                                      categoryColor: Colors.deepOrange,
                                      title: nextNews.title,
                                      articleData: nextNews,
                                      filteredNews: filteredNews,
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
                              filteredNews: filteredNews,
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

  Widget _buildCategoryTab(BuildContext context, String title, bool isSelected, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedCategoryIndex = index;
          });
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
  }

  Widget _buildFeaturedCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArticleDetailScreen(
              articles: [
                Article(
                  id: 'featured',
                  title: 'రాష్ట్ర రాజకీయాల్లో కీలక పరిణామం: అసెంబ్లీలో ప్రతిపక్షాల ఆందోళన',
                  summary: 'ఇది ఒక ప్రధాన లైవ్ అప్డేట్. మరింత సమాచారం ఇక్కడ ఉంటుంది...',
                  category: 'రాజకీయాలు',
                  timeAgo: 'ఇప్పుడే',
                  imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDRzMBD-W_nKQNM5jpcHmt397a-1e0on2Bs8LoPZ3dU0ShrJsAZv5PtzUZGFst09e2tt-eZJJ5hbReJbHBdYavnjfEbtpd1i2sBS6jTVW_5TX20yeuE-mnr8tcL_8CqyExS-E3W8vTaPocmo2EkH3zzK6qLwYQfHGxW5_ZorYgFl3_G7zFZzK9QbUvP8GXznFZAL8iDkP233muPVR_IOk5pHfWd3-58UO4ScJMpPFZu4-TPxaYqbcaXC1QJ_R0VT2EVQAmf1rURCNI',
                  views: '0',
                ),
              ],
              initialIndex: 0,
            ),
          ),
        );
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
    required Article articleData,
    required List<Article> filteredNews,
    required int index,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArticleDetailScreen(
              articles: filteredNews,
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
                CachedNetworkImage(
                  imageUrl: articleData.imageUrl, 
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
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                    child: Text(articleData.category, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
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
                    articleData.summary,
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
                          Text(articleData.views, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          const SizedBox(width: 12),
                          Text(articleData.timeAgo, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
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
                          BlocBuilder<SavedArticlesCubit, List<Article>>(
                            builder: (context, savedArticles) {
                              final isSaved = context.read<SavedArticlesCubit>().isSaved(articleData.id);
                              return IconButton(
                                icon: Icon(
                                  isSaved ? Icons.bookmark : Icons.bookmark_outline, 
                                  size: 20, 
                                  color: isSaved ? AppColors.primary : AppColors.textSecondary
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  context.read<SavedArticlesCubit>().toggleSave(articleData);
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
    required Article articleData,
    required List<Article> filteredNews,
    required int index,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArticleDetailScreen(
              articles: filteredNews,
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

  Widget _buildShareImageWidget(Article article, bool isDark) {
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
              Text(article.timeAgo, style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: article.imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              memCacheWidth: 600,
              errorWidget: (context, url, error) => Container(
                height: 200,
                color: Colors.grey[300],
                child: const Icon(Icons.image_not_supported, color: Colors.grey),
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
            article.summary,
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.link, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'పూర్తి వార్త చదవండి: www.varadhi.app',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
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
