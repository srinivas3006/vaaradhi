import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:varadhi/core/models/article.dart';
import 'package:varadhi/features/news/presentation/pages/article_detail_screen.dart';

class SearchResultCard extends StatelessWidget {
  final Article article;
  const SearchResultCard({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: article.imageUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: article.imageUrl,
              width: 72,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(width: 72, color: Theme.of(context).colorScheme.surfaceContainerHighest),
              errorWidget: (context, url, error) => Container(width: 72, color: Theme.of(context).colorScheme.surfaceContainerHighest),
            )
          : null,
      title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Row(children: [if (article.category.isNotEmpty) Text(article.category), const SizedBox(width: 8), if (article.timeAgo.isNotEmpty) Text(article.timeAgo)]),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ArticleDetailScreen(articles: [article], initialIndex: 0))),
    );
  }
}
