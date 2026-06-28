import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/models/epaper_model.dart';
import '../../data/repositories/epaper_repository_impl.dart';

final epaperRepositoryProvider = Provider<EpaperRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return EpaperRepositoryImpl(dio);
});

class EpaperState {
  final List<EpaperModel> epapers;
  final bool isLoading;
  final String? error;
  final int currentPage;
  final bool hasMore;

  EpaperState({
    this.epapers = const [],
    this.isLoading = false,
    this.error,
    this.currentPage = 1,
    this.hasMore = true,
  });

  EpaperState copyWith({
    List<EpaperModel>? epapers,
    bool? isLoading,
    String? error,
    int? currentPage,
    bool? hasMore,
  }) {
    return EpaperState(
      epapers: epapers ?? this.epapers,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class EpaperNotifier extends Notifier<EpaperState> {
  @override
  EpaperState build() {
    return EpaperState();
  }

  Future<void> fetchFirstPage() async {
    state = state.copyWith(isLoading: true, error: null, currentPage: 1, epapers: []);
    try {
      final repository = ref.read(epaperRepositoryProvider);
      final epapers = await repository.getEpapers(page: 1);
      state = state.copyWith(
        epapers: epapers,
        isLoading: false,
        currentPage: 1,
        hasMore: epapers.isNotEmpty,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.errorMessage);
    }
  }

  Future<void> fetchNextPage() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(isLoading: true, error: null);

    try {
      final nextPage = state.currentPage + 1;
      final repository = ref.read(epaperRepositoryProvider);
      final newEpapers = await repository.getEpapers(page: nextPage);
      state = state.copyWith(
        epapers: [...state.epapers, ...newEpapers],
        isLoading: false,
        currentPage: nextPage,
        hasMore: newEpapers.isNotEmpty,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.errorMessage);
    }
  }
}

final epaperNotifierProvider = NotifierProvider<EpaperNotifier, EpaperState>(() {
  return EpaperNotifier();
});
