import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_provider.dart';
import '../../domain/repositories/home_repository.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../data/models/article_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/article_detail_model.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return HomeRepositoryImpl(dio);
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  final repository = ref.watch(homeRepositoryProvider);
  return repository.fetchCategories();
});



final featuredProvider = FutureProvider<List<ArticleModel>>((ref) async {
  final repository = ref.watch(homeRepositoryProvider);
  final response = await repository.fetchFeatured();
  return response.results;
});

final articleDetailProvider = FutureProvider.family<ArticleDetailModel, String>((ref, slug) async {
  final repository = ref.watch(homeRepositoryProvider);
  return repository.fetchArticleDetail(slug);
});
