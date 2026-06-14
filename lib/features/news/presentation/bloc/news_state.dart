import 'package:equatable/equatable.dart';

abstract class NewsState extends Equatable {
  const NewsState();
  
  @override
  List<Object> get props => [];
}

class NewsInitial extends NewsState {}

class NewsLoading extends NewsState {}

class NewsLoaded extends NewsState {
  // In a real app, this would hold Entities
  // final List<Article> breakingNews;
  // final List<Article> topNews;

  const NewsLoaded();
}

class NewsError extends NewsState {
  final String message;
  const NewsError(this.message);

  @override
  List<Object> get props => [message];
}
