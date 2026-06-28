import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/core/repositories/article_repository.dart';
import 'epaper_state.dart';

class EpaperCubit extends Cubit<EpaperState> {
  final ArticleRepository repository;

  EpaperCubit({required this.repository}) : super(EpaperInitial());

  Future<void> fetchEpaper(String edition) async {
    emit(EpaperLoading());
    try {
      final response = await repository.getEpaper(edition: edition);
      if (response.data != null) {
        final pagesList = response.data!['pages'] as List<dynamic>? ?? [];
        final currentPages = pagesList.map((p) => p['image_url'].toString()).toList();
        emit(EpaperLoaded(currentPages));
      } else {
        emit(const EpaperLoaded([]));
      }
    } catch (e) {
      emit(EpaperError(e.errorMessage));
    }
  }
}
