import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/core/repositories/article_repository.dart';
import 'package:varadhi/core/models/article.dart';
import 'reels_state.dart';

class ReelsCubit extends Cubit<ReelsState> {
  final ArticleRepository repository;

  ReelsCubit({required this.repository}) : super(ReelsInitial());

  Future<void> fetchReels() async {
    emit(const ReelsLoading([]));
    try {
      final response = await repository.getShortsFeed();
      emit(ReelsLoaded(
        reels: response.data ?? [],
        nextCursor: response.meta?.next,
      ));
    } catch (e) {
      emit(ReelsError(e.errorMessage));
    }
  }

  Future<void> fetchMoreReels() async {
    if (state is ReelsLoaded) {
      final currentState = state as ReelsLoaded;
      if (currentState.isFetchingMore || currentState.nextCursor == null) return;

      emit(currentState.copyWith(isFetchingMore: true));
      try {
        final response = await repository.getShortsFeed(cursor: currentState.nextCursor);
        final newReels = List<Article>.from(currentState.reels)..addAll(response.data ?? []);
        emit(ReelsLoaded(
          reels: newReels,
          nextCursor: response.meta?.next,
          isFetchingMore: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(isFetchingMore: false));
      }
    }
  }
}
