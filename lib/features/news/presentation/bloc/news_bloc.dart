import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/features/home/data/home_repository.dart';
import 'news_event.dart';
import 'news_state.dart';

class NewsBloc extends Bloc<NewsEvent, NewsState> {
  final HomeRepository repository;
  String? currentCategory;
  String? currentStateName;
  String? currentDistrict;
  String? currentCity;
  String? currentSubdistrict;
  String? currentVillage;
  String? currentLang;
  String? currentScope;
  bool? currentBreaking;

  NewsBloc({required this.repository}) : super(NewsInitial()) {
    on<FetchHomeNews>((event, emit) async {
      currentCategory = event.category;
      currentStateName = event.stateName;
      currentDistrict = event.district;
      currentCity = event.city;
      currentSubdistrict = event.subdistrict;
      currentVillage = event.village;
      currentLang = event.lang;
      currentScope = event.scope;
      currentBreaking = event.breaking;
      
      emit(NewsLoading());
      try {
        final response = await repository.getFeed(
          category: currentCategory,
          state: currentStateName,
          district: currentDistrict,
          city: currentCity,
          subdistrict: currentSubdistrict,
          village: currentVillage,
          lang: currentLang,
          scope: currentScope,
          breaking: currentBreaking,
          cursor: "1",
          pageSize: 20,
        );
        emit(NewsLoaded(
          articles: response.results,
          nextCursor: (response.page + 1).toString(),
        ));
      } catch (e) {
        emit(NewsError(e.errorMessage));
      }
    });

    on<LoadMoreNews>((event, emit) async {
      final currentState = state;
      if (currentState is NewsLoaded && !currentState.isFetchingMore && currentState.nextCursor != null) {
        emit(currentState.copyWith(isFetchingMore: true));
        try {
          final response = await repository.getFeed(
            cursor: currentState.nextCursor ?? "2",
            category: currentCategory,
            state: currentStateName,
            district: currentDistrict,
            city: currentCity,
            subdistrict: currentSubdistrict,
            village: currentVillage,
            lang: currentLang,
            scope: currentScope,
            breaking: currentBreaking,
            pageSize: 20,
          );
          
          final newArticles = List.of(currentState.articles);
          
          for (final article in response.results) {
            if (!newArticles.any((a) => a.id == article.id)) {
              newArticles.add(article);
            }
          }
          emit(NewsLoaded(
            articles: newArticles,
            nextCursor: (response.page + 1).toString(),
            isFetchingMore: false,
          ));
        } catch (e) {
          emit(currentState.copyWith(isFetchingMore: false));
          // Optionally emit an error side-effect if your UI supports it, 
          // without destroying the existing loaded list
        }
      }
    });
  }
}
