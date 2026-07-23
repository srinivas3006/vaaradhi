import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/core_providers.dart';
import '../../../../core/utils/error_message_ext.dart';
import '../data/poll_api.dart';
import '../data/poll_repository.dart';
import '../model/poll.dart';
import '../service/poll_local_storage.dart';

final pollApiProvider = Provider<PollApi>((ref) {
  return PollApi(apiClient: ref.read(apiClientProvider));
});

final pollRepositoryProvider = Provider<PollRepository>((ref) {
  return PollRepository(api: ref.read(pollApiProvider));
});

final pollLocalStorageProvider = Provider<PollLocalStorage>((ref) {
  return PollLocalStorage();
});

class PollState {
  final bool isLoading;
  final Poll? poll;
  final bool voted;
  final String? selectedOptionId;
  final String? error;

  PollState({
    this.isLoading = false,
    this.poll,
    this.voted = false,
    this.selectedOptionId,
    this.error,
  });

  PollState copyWith({
    bool? isLoading,
    Poll? poll,
    bool? voted,
    String? selectedOptionId,
    String? error,
  }) {
    return PollState(
      isLoading: isLoading ?? this.isLoading,
      poll: poll ?? this.poll,
      voted: voted ?? this.voted,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      error: error,
    );
  }
}

class PollController extends Notifier<PollState> {
  @override
  PollState build() {
    return PollState();
  }

  Future<void> loadPoll() async {
    final repo = ref.read(pollRepositoryProvider);
    final localStorage = ref.read(pollLocalStorageProvider);
    
    state = state.copyWith(isLoading: true, error: null);
    try {
      final polls = await repo.getPolls();
      if (polls.isNotEmpty) {
        final poll = polls.first;
        final hasVotedLocal = await localStorage.hasVoted(poll.id);
        final isVoted = poll.hasVoted || hasVotedLocal;
        state = state.copyWith(
          isLoading: false,
          poll: poll,
          voted: isVoted,
          selectedOptionId: poll.userVoteOptionId,
        );
      } else {
        state = state.copyWith(isLoading: false, poll: null);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.errorMessage);
    }
  }

  void selectOption(String optionId) {
    if (state.voted || state.poll?.isExpired == true) return;
    state = state.copyWith(selectedOptionId: optionId);
  }

  Future<void> submitVote() async {
    final poll = state.poll;
    final optionId = state.selectedOptionId;

    if (poll == null || optionId == null || state.voted || poll.isExpired) return;

    final repo = ref.read(pollRepositoryProvider);
    final localStorage = ref.read(pollLocalStorageProvider);

    state = state.copyWith(isLoading: true, error: null);
    try {
      final updatedPoll = await repo.vote(pollId: poll.id, optionId: optionId);
      await localStorage.saveVotedPoll(poll.id);
      
      state = state.copyWith(
        isLoading: false,
        poll: updatedPoll,
        voted: true,
      );
    } catch (e) {
      final backendMsg = e.errorMessage;
      if (backendMsg.toLowerCase().contains('already voted')) {
        await localStorage.saveVotedPoll(poll.id);
        try {
          final polls = await repo.getPolls();
          Poll? updatedPoll;
          if (polls.isNotEmpty) {
            updatedPoll = polls.firstWhere((p) => p.id == poll.id, orElse: () => polls.first);
          }
          state = state.copyWith(
            isLoading: false,
            poll: updatedPoll ?? poll,
            voted: true,
            error: null,
          );
          return;
        } catch (_) {}

        state = state.copyWith(
          isLoading: false,
          voted: true,
          error: null,
        );
        return;
      }
      state = state.copyWith(isLoading: false, error: backendMsg);
    }
  }
}

final pollControllerProvider = NotifierProvider<PollController, PollState>(() {
  return PollController();
});

