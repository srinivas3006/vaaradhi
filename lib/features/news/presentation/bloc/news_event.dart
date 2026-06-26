import 'package:equatable/equatable.dart';

abstract class NewsEvent extends Equatable {
  const NewsEvent();

  @override
  List<Object?> get props => [];
}

class FetchHomeNews extends NewsEvent {
  final bool isRefresh;
  final String? category;
  
  const FetchHomeNews({this.isRefresh = false, this.category});

  @override
  List<Object?> get props => [isRefresh, category];
}

class LoadMoreNews extends NewsEvent {
  const LoadMoreNews();
}
