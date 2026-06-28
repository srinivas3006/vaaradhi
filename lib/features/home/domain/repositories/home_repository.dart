import '../../data/models/category_model.dart';
import '../../data/models/paginated_articles_response.dart';
import '../../data/models/article_detail_model.dart';

abstract class HomeRepository {
  Future<PaginatedArticlesResponse> fetchFeed({
    int page = 1,
    int pageSize = 20,
    String? categoryId,
    String? language,
    String? district,
    String? state,
    String? city,
  });

  Future<PaginatedArticlesResponse> fetchFeatured({
    String? state,
    String? district,
    String? city,
  });
  
  Future<PaginatedArticlesResponse> fetchLive();
  
  Future<List<CategoryModel>> fetchCategories();
  
  Future<ArticleDetailModel> fetchArticleDetail(String slug);
}
