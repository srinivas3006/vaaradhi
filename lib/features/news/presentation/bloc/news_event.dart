import 'package:equatable/equatable.dart';

abstract class NewsEvent extends Equatable {
  const NewsEvent();

  @override
  List<Object?> get props => [];
}

class FetchHomeNews extends NewsEvent {
  final bool isRefresh;
  final String? category;
  final String? stateName;
  final String? district;
  final String? city;
  final String? subdistrict;
  final String? village;
  final String? lang;
  final String? scope;
  final bool? breaking;
  
  const FetchHomeNews({
    this.isRefresh = false, 
    this.category,
    this.stateName,
    this.district,
    this.city,
    this.subdistrict,
    this.village,
    this.lang,
    this.scope,
    this.breaking,
  });

  @override
  List<Object?> get props => [isRefresh, category, stateName, district, city, subdistrict, village, lang, scope, breaking];
}

class LoadMoreNews extends NewsEvent {
  const LoadMoreNews();
}
