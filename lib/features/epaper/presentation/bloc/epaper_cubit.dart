import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/features/epaper/data/epaper_repository.dart';
import 'epaper_state.dart';

class EpaperCubit extends Cubit<EpaperState> {
  final EpaperRepository repository;

  EpaperCubit({required this.repository}) : super(EpaperInitial());

  Future<void> fetchEpaper(String edition) async {
    emit(EpaperLoading());
    try {
      final response = await repository.detail(edition);
      if (response != null) {
        final currentPages = [response.pdfUrl];
        emit(EpaperLoaded(currentPages));
      } else {
        emit(const EpaperLoaded([]));
      }
    } catch (e) {
      emit(EpaperError(e.errorMessage));
    }
  }
}
