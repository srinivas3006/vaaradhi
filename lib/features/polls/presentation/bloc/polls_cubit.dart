import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';

import 'package:varadhi/features/polls/data/polls_repository.dart';
import 'polls_state.dart';

class PollsCubit extends Cubit<PollsState> {
  final PollsRepository repository;

  PollsCubit({required this.repository}) : super(PollsInitial()) {
    fetchPolls();
  }

  Future<void> fetchPolls() async {
    emit(PollsLoading());
    try {
      final polls = await repository.getPolls();
      emit(PollsLoaded(polls: polls));
    } catch (e) {
      emit(PollsError(e.errorMessage));
    }
  }

  Future<void> vote(String pollId, String optionId) async {
    if (state is PollsLoaded) {
      final currentState = state as PollsLoaded;
      
      // Optimistic update
      final newVotingSet = Set<String>.from(currentState.votingPollIds)..add(pollId);
      final updatedPolls = currentState.polls.map((p) {
        if (p.id == pollId) return p.copyWithIncrement(optionId);
        return p;
      }).toList();
      
      emit(currentState.copyWith(polls: updatedPolls, votingPollIds: newVotingSet));

      try {
        final updatedPoll = await repository.vote(pollId, optionId);
        // Replace with server truth if valid, otherwise keep optimistic update
        if (state is PollsLoaded) {
          final s = state as PollsLoaded;
          final resolvedPolls = s.polls.map((p) => (p.id == pollId && updatedPoll.id.isNotEmpty) ? updatedPoll : p).toList();
          final resolvedVoting = Set<String>.from(s.votingPollIds)..remove(pollId);
          emit(s.copyWith(polls: resolvedPolls, votingPollIds: resolvedVoting));
        }
      } catch (e) {
        // Revert on failure
        if (state is PollsLoaded) {
          final s = state as PollsLoaded;
          final revertedPolls = s.polls.map((p) {
            if (p.id == pollId) {
              return currentState.polls.firstWhere((oldP) => oldP.id == pollId);
            }
            return p;
          }).toList();
          final resolvedVoting = Set<String>.from(s.votingPollIds)..remove(pollId);
          emit(s.copyWith(polls: revertedPolls, votingPollIds: resolvedVoting));
        }
      }
    }
  }
}
