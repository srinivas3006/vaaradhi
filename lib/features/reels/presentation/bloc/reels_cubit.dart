import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/features/reels/data/video_repository.dart';
import 'package:varadhi/features/reels/models.dart';
import 'reels_state.dart';

class ReelsCubit extends Cubit<ReelsState> {
  final VideoRepository repository;

  ReelsCubit({required this.repository}) : super(ReelsInitial());

  Future<void> fetchReels({
    String? stateName,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
  }) async {
    emit(const ReelsLoading([]));
    try {
      final response = await repository.fetchShorts(
        page: 1,
        state: stateName,
        district: district,
        city: city,
        subdistrict: subdistrict,
        village: village,
        lang: lang,
      );
      emit(ReelsLoaded(
        reels: response.items,
        page: 1,
        nextCursor: response.nextCursor,
        stateName: stateName,
        district: district,
        city: city,
        subdistrict: subdistrict,
        village: village,
        lang: lang,
      ));
    } catch (e) {
      emit(ReelsError(e.errorMessage));
    }
  }

  Future<void> fetchMoreReels() async {
    if (state is ReelsLoaded) {
      final currentState = state as ReelsLoaded;
      if (currentState.isFetchingMore) return;
      if (currentState.reels.isNotEmpty && currentState.nextCursor == null) return; // No more data

      emit(currentState.copyWith(isFetchingMore: true));
      try {
        final nextPage = (currentState.page ?? 1) + 1;
        final response = await repository.fetchShorts(
          page: nextPage,
          cursor: currentState.nextCursor,
          state: currentState.stateName,
          district: currentState.district,
          city: currentState.city,
          subdistrict: currentState.subdistrict,
          village: currentState.village,
          lang: currentState.lang,
        );
        final newReels = List<VideoItem>.from(currentState.reels)..addAll(response.items);
        emit(currentState.copyWith(
          reels: newReels,
          page: nextPage,
          nextCursor: response.nextCursor,
          isFetchingMore: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(isFetchingMore: false));
      }
    }
  }
}
