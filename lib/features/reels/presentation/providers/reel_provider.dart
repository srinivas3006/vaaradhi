import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/models/reel_model.dart';
import '../../data/repositories/reel_repository_impl.dart';

final reelRepositoryProvider = Provider<ReelRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ReelRepositoryImpl(dio);
});

class ReelState {
  final List<ReelModel> reels;
  final bool isLoading;
  final String? error;
  final int currentPage;
  final bool hasMore;

  ReelState({
    this.reels = const [],
    this.isLoading = false,
    this.error,
    this.currentPage = 1,
    this.hasMore = true,
  });

  ReelState copyWith({
    List<ReelModel>? reels,
    bool? isLoading,
    String? error,
    int? currentPage,
    bool? hasMore,
  }) {
    return ReelState(
      reels: reels ?? this.reels,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class ReelNotifier extends Notifier<ReelState> {
  @override
  ReelState build() {
    return ReelState();
  }

  Future<void> fetchFirstPage() async {
    state = state.copyWith(isLoading: true, error: null, currentPage: 1, reels: []);
    try {
      final repository = ref.read(reelRepositoryProvider);
      final reels = await repository.getReels(page: 1);
      state = state.copyWith(
        reels: reels,
        isLoading: false,
        currentPage: 1,
        hasMore: reels.isNotEmpty,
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
      final repository = ref.read(reelRepositoryProvider);
      final newReels = await repository.getReels(page: nextPage);
      state = state.copyWith(
        reels: [...state.reels, ...newReels],
        isLoading: false,
        currentPage: nextPage,
        hasMore: newReels.isNotEmpty,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.errorMessage);
    }
  }
}

final reelNotifierProvider = NotifierProvider<ReelNotifier, ReelState>(() {
  return ReelNotifier();
});
