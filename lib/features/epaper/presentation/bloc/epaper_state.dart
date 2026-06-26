import 'package:equatable/equatable.dart';

abstract class EpaperState extends Equatable {
  const EpaperState();

  @override
  List<Object?> get props => [];
}

class EpaperInitial extends EpaperState {}

class EpaperLoading extends EpaperState {}

class EpaperLoaded extends EpaperState {
  final List<String> pages;

  const EpaperLoaded(this.pages);

  @override
  List<Object?> get props => [pages];
}

class EpaperError extends EpaperState {
  final String message;

  const EpaperError(this.message);

  @override
  List<Object?> get props => [message];
}
