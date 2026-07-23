import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';

class RewardsRemoteDataSource {
  final ApiClient apiClient;

  RewardsRemoteDataSource({required this.apiClient});

  Future<Response> fetchWallet() async {
    return apiClient.dio.get('rewards/wallet/');
  }

  Future<Response> fetchTransactions({
    String? cursor,
    int? pageSize,
  }) async {
    final Map<String, dynamic> params = {};
    if (cursor != null && cursor.isNotEmpty) params['cursor'] = cursor;
    if (pageSize != null) params['page_size'] = pageSize;
    return apiClient.dio.get('rewards/transactions/', queryParameters: params);
  }

  Future<Response> fetchPayouts({
    String? cursor,
    int? pageSize,
  }) async {
    final Map<String, dynamic> params = {};
    if (cursor != null && cursor.isNotEmpty) params['cursor'] = cursor;
    if (pageSize != null) params['page_size'] = pageSize;
    return apiClient.dio.get('rewards/payouts/', queryParameters: params);
  }

  Future<Response> createPayout({
    required int coinsRequested,
    required String payoutMethod,
    required String payoutMobile,
    String? payoutUpiId,
    String? userNotes,
  }) async {
    final rawMethod = payoutMethod.trim().toUpperCase();
    final validMethod = rawMethod == 'BANK_TRANSFER' ? 'BANK' : rawMethod;
    return apiClient.dio.post(
      'rewards/payouts/',
      data: {
        'coins_requested': coinsRequested,
        'payout_method': validMethod,
        'payout_mobile': payoutMobile,
        'payout_upi_id': payoutUpiId ?? '',
        'user_notes': userNotes ?? '',
      },
    );
  }

  Future<Response> fetchPayoutDetail(String payoutId) async {
    return apiClient.dio.get('rewards/payouts/$payoutId/');
  }
}
