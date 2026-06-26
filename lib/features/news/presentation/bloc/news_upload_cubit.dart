import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/repositories/ugc_repository.dart';
import 'news_upload_state.dart';

class NewsUploadCubit extends Cubit<NewsUploadState> {
  final UgcRepository repository;

  NewsUploadCubit({required this.repository}) : super(NewsUploadInitial());

  Future<void> submitNews({
    required String mobile,
    required String title,
    required String description,
    required String category,
    required String contentType,
    required String district,
  }) async {
    emit(NewsUploadSubmitting());
    try {
      // MOCK DELAY FOR TESTING
      await Future.delayed(const Duration(seconds: 2));
      emit(NewsUploadSuccess());
    } catch (e) {
      emit(NewsUploadError(e.toString()));
    }
  }
}
