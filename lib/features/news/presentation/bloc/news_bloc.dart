import 'package:flutter_bloc/flutter_bloc.dart';
import 'news_event.dart';
import 'news_state.dart';

class NewsBloc extends Bloc<NewsEvent, NewsState> {
  // In Clean Architecture, we inject UseCases here
  // final GetHomeNewsUseCase getHomeNews;

  NewsBloc() : super(NewsInitial()) {
    on<FetchHomeNews>((event, emit) async {
      emit(NewsLoading());
      try {
        // Simulate network delay
        await Future.delayed(const Duration(seconds: 1));
        emit(const NewsLoaded());
      } catch (e) {
        emit(NewsError(e.toString()));
      }
    });
  }
}
