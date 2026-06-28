import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/core/repositories/ugc_repository.dart';
import 'news_upload_state.dart';

class NewsUploadCubit extends Cubit<NewsUploadState> {
  final UgcRepository repository;

  NewsUploadCubit({required this.repository}) : super(NewsUploadInitial());

  Future<void> sendOtp(String phone) async {
    try {
      await repository.sendOtp(phone: phone);
    } catch (e) {
      emit(NewsUploadError(e.errorMessage));
    }
  }

  Future<void> verifyOtp(String phone, String otp) async {
    try {
      await repository.verifyOtp(phone: phone, otp: otp);
      // Can emit a specific state if needed, or keep it silent for UI to handle
    } catch (e) {
      emit(NewsUploadError(e.errorMessage));
      rethrow;
    }
  }

  Future<void> submitNews({
    required String mobile,
    required String title,
    required String description,
    required String category,
    required String contentType,
    required String district,
    required double locationLat,
    required double locationLon,
    String? mediaPath,
  }) async {
    emit(NewsUploadSubmitting());
    try {
      String mediaUrl = '';
      if (mediaPath != null && mediaPath.isNotEmpty) {
        mediaUrl = await repository.uploadMedia(mediaPath, contentType, mobile);
      }

      await repository.submitNews(
        mobile: mobile,
        title: title,
        description: description,
        category: category,
        contentType: contentType,
        district: district,
        locationLat: locationLat,
        locationLon: locationLon,
        mediaUrl: mediaUrl,
      );
      
      emit(NewsUploadSuccess());
    } catch (e) {
      emit(NewsUploadError(e.errorMessage));
    }
  }
}
