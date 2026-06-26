import 'package:equatable/equatable.dart';
import 'package:varadhi/core/models/article.dart';

abstract class ReelsState extends Equatable {
  const ReelsState();

  @override
  List<Object?> get props => [];
}

class ReelsInitial extends ReelsState {}

class ReelsLoading extends ReelsState {
  final List<Article> oldReels;
  const ReelsLoading(this.oldReels);

  @override
  List<Object?> get props => [oldReels];
}

class ReelsLoaded extends ReelsState {
  final List<Article> reels;
  final String? nextCursor;
  final bool isFetchingMore;

  const ReelsLoaded({
    required this.reels,
    this.nextCursor,
    this.isFetchingMore = false,
  });

  ReelsLoaded copyWith({
    List<Article>? reels,
    String? nextCursor,
    bool? isFetchingMore,
  }) {
    return ReelsLoaded(
      reels: reels ?? this.reels,
      nextCursor: nextCursor ?? this.nextCursor,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
    );
  }

  @override
  List<Object?> get props => [reels, nextCursor, isFetchingMore];
}

class ReelsError extends ReelsState {
  final String message;
  const ReelsError(this.message);

  @override
  List<Object?> get props => [message];
}
