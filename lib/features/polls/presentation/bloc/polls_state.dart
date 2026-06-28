import 'package:equatable/equatable.dart';
import 'package:varadhi/features/polls/data/models/poll_model.dart';

abstract class PollsState extends Equatable {
  const PollsState();

  @override
  List<Object?> get props => [];
}

class PollsInitial extends PollsState {}

class PollsLoading extends PollsState {}

class PollsLoaded extends PollsState {
  final List<Poll> polls;
  final Set<String> votingPollIds; // To track which polls are currently casting votes

  const PollsLoaded({required this.polls, this.votingPollIds = const {}});

  PollsLoaded copyWith({List<Poll>? polls, Set<String>? votingPollIds}) {
    return PollsLoaded(
      polls: polls ?? this.polls,
      votingPollIds: votingPollIds ?? this.votingPollIds,
    );
  }

  @override
  List<Object?> get props => [polls, votingPollIds];
}

class PollsError extends PollsState {
  final String message;
  const PollsError(this.message);

  @override
  List<Object?> get props => [message];
}
