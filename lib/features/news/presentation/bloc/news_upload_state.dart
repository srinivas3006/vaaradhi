import 'package:equatable/equatable.dart';

abstract class NewsUploadState extends Equatable {
  const NewsUploadState();

  @override
  List<Object?> get props => [];
}

class NewsUploadInitial extends NewsUploadState {}

class NewsUploadSubmitting extends NewsUploadState {}

class NewsUploadSuccess extends NewsUploadState {}

class NewsUploadError extends NewsUploadState {
  final String message;

  const NewsUploadError(this.message);

  @override
  List<Object?> get props => [message];
}
