class RewardWallet {
  final int availableCoins;
  final int lockedCoins;
  final int redeemedCoins;
  final int lifetimeEarnedCoins;
  final double coinValueRupees;
  final double availableValueRupees;
  final int minimumWithdrawalCoins;

  RewardWallet({
    required this.availableCoins,
    required this.lockedCoins,
    required this.redeemedCoins,
    required this.lifetimeEarnedCoins,
    required this.coinValueRupees,
    required this.availableValueRupees,
    required this.minimumWithdrawalCoins,
  });

  factory RewardWallet.fromJson(Map<String, dynamic> json) {
    return RewardWallet(
      availableCoins: json['available_coins'] as int? ?? 0,
      lockedCoins: json['locked_coins'] as int? ?? 0,
      redeemedCoins: json['redeemed_coins'] as int? ?? 0,
      lifetimeEarnedCoins: json['lifetime_earned_coins'] as int? ?? 0,
      coinValueRupees: double.tryParse(json['coin_value_rupees']?.toString() ?? '0') ?? 0.0,
      availableValueRupees: double.tryParse(json['available_value_rupees']?.toString() ?? '0') ?? 0.0,
      minimumWithdrawalCoins: json['minimum_withdrawal_coins'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'available_coins': availableCoins,
      'locked_coins': lockedCoins,
      'redeemed_coins': redeemedCoins,
      'lifetime_earned_coins': lifetimeEarnedCoins,
      'coin_value_rupees': coinValueRupees,
      'available_value_rupees': availableValueRupees,
      'minimum_withdrawal_coins': minimumWithdrawalCoins,
    };
  }
}

class RewardTransaction {
  final String id;
  final String transactionType;
  final int coins;
  final double valueRupees;
  final String status;
  final String? sourceApp;
  final String? sourceModel;
  final String? sourceObjectId;
  final Map<String, dynamic> metadata;
  final DateTime? createdAt;

  RewardTransaction({
    required this.id,
    required this.transactionType,
    required this.coins,
    required this.valueRupees,
    required this.status,
    this.sourceApp,
    this.sourceModel,
    this.sourceObjectId,
    required this.metadata,
    this.createdAt,
  });

  factory RewardTransaction.fromJson(Map<String, dynamic> json) {
    return RewardTransaction(
      id: json['id'] as String? ?? '',
      transactionType: json['transaction_type'] as String? ?? '',
      coins: json['coins'] as int? ?? 0,
      valueRupees: double.tryParse(json['value_rupees']?.toString() ?? '0') ?? 0.0,
      status: json['status'] as String? ?? '',
      sourceApp: json['source_app'] as String?,
      sourceModel: json['source_model'] as String?,
      sourceObjectId: json['source_object_id'] as String?,
      metadata: json['metadata'] is Map ? Map<String, dynamic>.from(json['metadata'] as Map) : const <String, dynamic>{},
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_type': transactionType,
      'coins': coins,
      'value_rupees': valueRupees,
      'status': status,
      'source_app': sourceApp,
      'source_model': sourceModel,
      'source_object_id': sourceObjectId,
      'metadata': metadata,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class RewardPayoutRequest {
  final String id;
  final int coinsRequested;
  final double coinValueRupees;
  final double amountRupees;
  final String payoutMethod;
  final String payoutMobile;
  final String? payoutUpiId;
  final String? payoutAccountName;
  final String status;
  final String? userNotes;
  final String? paymentReference;
  final DateTime? requestedAt;
  final DateTime? approvedAt;
  final DateTime? paidAt;
  final DateTime? rejectedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RewardPayoutRequest({
    required this.id,
    required this.coinsRequested,
    required this.coinValueRupees,
    required this.amountRupees,
    required this.payoutMethod,
    required this.payoutMobile,
    this.payoutUpiId,
    this.payoutAccountName,
    required this.status,
    this.userNotes,
    this.paymentReference,
    this.requestedAt,
    this.approvedAt,
    this.paidAt,
    this.rejectedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory RewardPayoutRequest.fromJson(Map<String, dynamic> json) {
    return RewardPayoutRequest(
      id: json['id'] as String? ?? '',
      coinsRequested: json['coins_requested'] as int? ?? 0,
      coinValueRupees: double.tryParse(json['coin_value_rupees']?.toString() ?? '0') ?? 0.0,
      amountRupees: double.tryParse(json['amount_rupees']?.toString() ?? '0') ?? 0.0,
      payoutMethod: json['payout_method'] as String? ?? '',
      payoutMobile: json['payout_mobile'] as String? ?? '',
      payoutUpiId: json['payout_upi_id'] as String?,
      payoutAccountName: json['payout_account_name'] as String?,
      status: json['status'] as String? ?? '',
      userNotes: json['user_notes'] as String?,
      paymentReference: json['payment_reference'] as String?,
      requestedAt: json['requested_at'] != null ? DateTime.tryParse(json['requested_at'].toString()) : null,
      approvedAt: json['approved_at'] != null ? DateTime.tryParse(json['approved_at'].toString()) : null,
      paidAt: json['paid_at'] != null ? DateTime.tryParse(json['paid_at'].toString()) : null,
      rejectedAt: json['rejected_at'] != null ? DateTime.tryParse(json['rejected_at'].toString()) : null,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'coins_requested': coinsRequested,
      'coin_value_rupees': coinValueRupees,
      'amount_rupees': amountRupees,
      'payout_method': payoutMethod,
      'payout_mobile': payoutMobile,
      'payout_upi_id': payoutUpiId,
      'payout_account_name': payoutAccountName,
      'status': status,
      'user_notes': userNotes,
      'payment_reference': paymentReference,
      'requested_at': requestedAt?.toIso8601String(),
      'approved_at': approvedAt?.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
      'rejected_at': rejectedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
