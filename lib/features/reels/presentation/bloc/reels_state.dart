import 'package:equatable/equatable.dart';
import 'package:varadhi/features/reels/models.dart';

abstract class ReelsState extends Equatable {
  const ReelsState();

  @override
  List<Object?> get props => [];
}

class ReelsInitial extends ReelsState {}

class ReelsLoading extends ReelsState {
  final List<VideoItem> oldReels;
  const ReelsLoading(this.oldReels);

  @override
  List<Object?> get props => [oldReels];
}

class ReelsLoaded extends ReelsState {
  final List<VideoItem> reels;
  final int? page;
  final String? nextCursor;
  final bool isFetchingMore;
  final String? stateName;
  final String? district;
  final String? city;
  final String? subdistrict;
  final String? village;
  final String? lang;

  const ReelsLoaded({
    required this.reels,
    this.page = 1,
    this.nextCursor,
    this.isFetchingMore = false,
    this.stateName,
    this.district,
    this.city,
    this.subdistrict,
    this.village,
    this.lang,
  });

  ReelsLoaded copyWith({
    List<VideoItem>? reels,
    int? page,
    String? nextCursor,
    bool? isFetchingMore,
    String? stateName,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
  }) {
    return ReelsLoaded(
      reels: reels ?? this.reels,
      page: page ?? this.page,
      nextCursor: nextCursor ?? this.nextCursor,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      stateName: stateName ?? this.stateName,
      district: district ?? this.district,
      city: city ?? this.city,
      subdistrict: subdistrict ?? this.subdistrict,
      village: village ?? this.village,
      lang: lang ?? this.lang,
    );
  }

  @override
  List<Object?> get props => [reels, page, nextCursor, isFetchingMore, stateName, district, city, subdistrict, village, lang];
}

class ReelsError extends ReelsState {
  final String message;
  const ReelsError(this.message);

  @override
  List<Object?> get props => [message];
}
