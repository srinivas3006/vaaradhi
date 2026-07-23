import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/features/search/presentation/bloc/search_cubit.dart';
import 'package:varadhi/features/search/presentation/bloc/search_state.dart';
import 'package:varadhi/features/search/presentation/widgets/search_result_card.dart';
import 'package:varadhi/providers/ads_providers.dart';
import 'package:varadhi/features/ads/data/models/ad_model.dart';
import 'package:varadhi/features/home/presentation/widgets/mixed_feed_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<AdModel> _searchAds = [];

  @override
  void initState() {
    super.initState();
    _fetchSearchAds();
  }

  Future<void> _fetchSearchAds() async {
    try {
      final ads = await ref.read(adsRepositoryProvider).getAds(placementZone: 'search');
      if (mounted) setState(() => _searchAds = ads);
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Search'),
        elevation: 0,
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.category),
                      title: const Text('Filter by Category'),
                      onTap: () async {
                        Navigator.pop(context);
                        final selected = await showDialog<String>(
                          context: context,
                          builder: (context) => SimpleDialog(
                            title: const Text('Select Category'),
                            children: ['business', 'entertainment', 'health', 'local', 'national', 'politics', 'science', 'sports', 'technology']
                                .map((c) => SimpleDialogOption(
                                      onPressed: () => Navigator.pop(context, c),
                                      child: Text(c.toUpperCase()),
                                    ))
                                .toList(),
                          ),
                        );
                        if (selected != null && context.mounted) {
                          context.read<SearchCubit>().applyFilters(category: selected);
                        }
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: const Text('Filter by Language'),
                      onTap: () async {
                        Navigator.pop(context);
                        final selected = await showDialog<String>(
                          context: context,
                          builder: (context) => SimpleDialog(
                            title: const Text('Select Language'),
                            children: ['en', 'hi', 'ta', 'te']
                                .map((l) => SimpleDialogOption(
                                      onPressed: () => Navigator.pop(context, l),
                                      child: Text(l.toUpperCase()),
                                    ))
                                .toList(),
                          ),
                        );
                        if (selected != null && context.mounted) {
                          context.read<SearchCubit>().applyFilters(lang: selected);
                        }
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.clear),
                      title: const Text('Clear Filters'),
                      onTap: () {
                        Navigator.pop(context);
                        context.read<SearchCubit>().applyFilters(category: null, lang: null);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _controller,
              onChanged: (v) => context.read<SearchCubit>().onSearchChanged(v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                hintText: 'Search for news, topics, authors',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    context.read<SearchCubit>().clearSearch();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) {
                if (state is SearchInitial) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search, size: 80, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                        const SizedBox(height: 16),
                        Text(
                          'Search News',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: isDark ? AppColors.textDark : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 32),
                        FutureBuilder<List<String>>(
                          future: context.read<SearchCubit>().repository.getTrending(),
                          builder: (context, snap) {
                            if (!snap.hasData || snap.data!.isEmpty) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Trending Searches', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: snap.data!.map((kw) => ActionChip(
                                      label: Text(kw),
                                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                      onPressed: () {
                                        _controller.text = kw;
                                        context.read<SearchCubit>().onSearchChanged(kw);
                                      },
                                    )).toList(),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }

                if (state is SearchLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }

                if (state is SearchError) {
                  return Center(child: Text('Error: ${state.message}'));
                }

                if (state is SearchLoaded) {
                  final items = state.results;
                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 80, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          Text(
                            'No results found',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: isDark ? AppColors.textDark : AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Expanded(
                            child: FutureBuilder(
                              future: context.read<SearchCubit>().repository.getZeroResultsFallback(),
                              builder: (context, snap) {
                                if (snap.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();
                                if (!snap.hasData || snap.data!.results.isEmpty) return const SizedBox.shrink();
                                final fallback = snap.data!.results;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      child: Text('You might like', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    ),
                                    Expanded(
                                      child: ListView.separated(
                                        itemCount: fallback.length,
                                        separatorBuilder: (context, index) => const Divider(height: 1),
                                        itemBuilder: (context, index) => SearchResultCard(article: fallback[index]),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n is ScrollEndNotification && n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                        context.read<SearchCubit>().fetchNextPage();
                      }
                      return false;
                    },
                    child: ListView.separated(
                      itemCount: items.length + (state.isFetchingMore ? 1 : 0),
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        if (i == items.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                          );
                        }
                        
                        Widget resultCard = SearchResultCard(article: items[i]);
                        
                        if (_searchAds.isNotEmpty) {
                          final ad = _searchAds[i % _searchAds.length];
                          final freq = ad.displayFrequency > 0 ? ad.displayFrequency : 3;
                          if ((i + 1) % freq == 0) {
                            return Column(
                              children: [
                                resultCard,
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                                  child: AdCard(ad: ad),
                                ),
                              ],
                            );
                          }
                        }
                        
                        // ArticleCard handles displaying normal articles in lists
                        return resultCard;
                      },
                    ),
                  );
                }
                
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
