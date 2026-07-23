import 'dart:async';
import 'package:flutter/material.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/features/home/data/models.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import '../pages/article_detail_screen.dart';

class CustomSearchDelegate extends SearchDelegate<String> {
  final List<Article> newsList;
  final String searchLabel;
  Timer? _debounce;
  List<Article> _searchResults = [];
  bool _isLoading = false;

  CustomSearchDelegate({required this.newsList, required this.searchLabel}) 
    : super(searchFieldLabel: searchLabel);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            _searchResults.clear();
          },
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  void _onSearchChanged(VoidCallback updateUI) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    if (query.trim().isEmpty) {
      _searchResults.clear();
      _isLoading = false;
      updateUI();
      return;
    }

    _isLoading = true;
    updateUI();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      final safeQuery = query.trim().toLowerCase();
      _searchResults = newsList.where((article) {
        return article.title.toLowerCase().contains(safeQuery) ||
               (article.excerpt ?? '').toLowerCase().contains(safeQuery) ||
               (article.categoryName ?? '').toLowerCase().contains(safeQuery);
      }).toList();
      
      _isLoading = false;
      updateUI();
    });
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) {
        _onSearchChanged(() => setState(() {}));
        return _buildSearchResults(context);
      },
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loc = AppLocalizations.of(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (query.trim().isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 80, color: AppColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              loc.searchNews,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: isDark ? AppColors.textDark : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80, color: AppColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              loc.noResultsFound,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: isDark ? AppColors.textDark : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(loc.noResultsMatchedQuery, style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: _searchResults.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final article = _searchResults[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.newspaper, color: AppColors.primary),
          ),
          title: Text(
            article.title,
            style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppColors.textDark : AppColors.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                article.excerpt ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                '${article.categoryName ?? ''} • ${article.publishedAt != null ? article.publishedAt!.toIso8601String().split('T').first : ''}',
                style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ArticleDetailScreen(
                  articles: _searchResults,
                  initialIndex: index,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
