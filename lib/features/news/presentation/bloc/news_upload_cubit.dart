import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/features/ugc/data/ugc_repository.dart';
import 'news_upload_state.dart';

class NewsUploadCubit extends Cubit<NewsUploadState> {
  final UGCRepository repository;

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
      // 1. Submit the base news data first to obtain a submission ID
      final submission = await repository.submit(
        mobile: mobile,
        title: title,
        description: description,
        category: category,
        contentType: contentType,
        locationLat: locationLat.toString(),
        locationLon: locationLon.toString(),
        district: district,
        mediaIds: [], // Media is attached via the upload endpoint
      );
      
      // 2. Upload media if present, using the new submission ID
      if (mediaPath != null && mediaPath.isNotEmpty) {
        // Map contentType (like "image/jpeg" or "video/mp4") to backend expected mediaType ("IMAGE" or "VIDEO")
        final mediaType = contentType.toLowerCase().contains('video') ? 'VIDEO' : 'IMAGE';
        
        await repository.uploadMedia(
          submissionId: submission.id,
          mobile: mobile,
          mediaType: mediaType,
          filePath: mediaPath,
        );
      }
      
      emit(NewsUploadSuccess());
    } catch (e) {
      emit(NewsUploadError(e.errorMessage));
    }
  }
}
