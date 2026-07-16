import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/models/ugc_submission.dart';
import 'package:varadhi/core/repositories/admin_ugc_repository.dart';

// Events
abstract class AdminUgcQueueEvent {}

class FetchUgcQueue extends AdminUgcQueueEvent {
  final bool refresh;
  FetchUgcQueue({this.refresh = false});
}

class ReviewSubmission extends AdminUgcQueueEvent {
  final String submissionId;
  final bool isApproved;
  final String? rejectReason;

  ReviewSubmission({
    required this.submissionId,
    required this.isApproved,
    this.rejectReason,
  });
}

// States
abstract class AdminUgcQueueState {}

class AdminUgcQueueInitial extends AdminUgcQueueState {}
class AdminUgcQueueLoading extends AdminUgcQueueState {}
class AdminUgcQueueLoaded extends AdminUgcQueueState {
  final List<UgcSubmission> submissions;
  AdminUgcQueueLoaded(this.submissions);
}
class AdminUgcQueueError extends AdminUgcQueueState {
  final String message;
  AdminUgcQueueError(this.message);
}

// Bloc
class AdminUgcQueueBloc extends Bloc<AdminUgcQueueEvent, AdminUgcQueueState> {
  final AdminUgcRepository repository;

  AdminUgcQueueBloc({required this.repository}) : super(AdminUgcQueueInitial()) {
    on<FetchUgcQueue>((event, emit) async {
      if (event.refresh || state is! AdminUgcQueueLoaded) {
        emit(AdminUgcQueueLoading());
      }
      try {
        final response = await repository.getModerationQueue(page: 1);
        emit(AdminUgcQueueLoaded(response.data ?? []));
      } catch (e) {
        emit(AdminUgcQueueError(e.toString()));
      }
    });

    on<ReviewSubmission>((event, emit) async {
      final currentState = state;
      if (currentState is AdminUgcQueueLoaded) {
        try {
          if (event.isApproved) {
            await repository.approveSubmission(event.submissionId);
          } else {
            await repository.rejectSubmission(event.submissionId, reason: event.rejectReason);
          }
          
          // Remove from local list
          final updatedList = currentState.submissions.where((s) => s.id != event.submissionId).toList();
          emit(AdminUgcQueueLoaded(updatedList));
          
        } catch (e) {
          // Re-emit state to reset any loading indicators in UI, handle error via side-effect typically
          emit(AdminUgcQueueError(e.toString()));
          // Restore list
          emit(currentState);
        }
      }
    });
  }
}
