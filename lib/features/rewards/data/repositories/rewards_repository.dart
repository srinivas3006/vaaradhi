import '../../../../core/network/response_parser.dart';
import '../datasources/rewards_remote_datasource.dart';
import '../models/reward_model.dart';

class RewardsRepository {
  final RewardsRemoteDataSource remote;

  RewardsRepository({required this.remote});

  Future<RewardWallet> getWallet() async {
    final resp = await remote.fetchWallet();
    final parsed = ApiResponseParser.extractMap(resp);
    return RewardWallet.fromJson(parsed);
  }

  Future<List<RewardTransaction>> getTransactions({
    String? cursor,
    int? pageSize,
  }) async {
    final resp = await remote.fetchTransactions(cursor: cursor, pageSize: pageSize);
    final parsed = ApiResponseParser.extractList(resp);
    return parsed.map((e) => RewardTransaction.fromJson(e)).toList();
  }

  Future<List<RewardPayoutRequest>> getPayouts({
    String? cursor,
    int? pageSize,
  }) async {
    final resp = await remote.fetchPayouts(cursor: cursor, pageSize: pageSize);
    final parsed = ApiResponseParser.extractList(resp);
    return parsed.map((e) => RewardPayoutRequest.fromJson(e)).toList();
  }

  Future<RewardPayoutRequest> requestPayout({
    required int coinsRequested,
    required String payoutMethod,
    required String payoutMobile,
    String? payoutUpiId,
    String? userNotes,
  }) async {
    final resp = await remote.createPayout(
      coinsRequested: coinsRequested,
      payoutMethod: payoutMethod,
      payoutMobile: payoutMobile,
      payoutUpiId: payoutUpiId,
      userNotes: userNotes,
    );
    final parsed = ApiResponseParser.extractMap(resp);
    return RewardPayoutRequest.fromJson(parsed);
  }

  Future<RewardPayoutRequest> getPayoutDetail(String payoutId) async {
    final resp = await remote.fetchPayoutDetail(payoutId);
    final parsed = ApiResponseParser.extractMap(resp);
    return RewardPayoutRequest.fromJson(parsed);
  }
}
