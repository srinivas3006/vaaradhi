import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/providers/rewards_providers.dart';
import 'package:varadhi/features/rewards/data/models/reward_model.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  RewardWallet? _wallet;
  List<RewardTransaction> _transactions = [];
  List<RewardPayoutRequest> _payouts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final repo = ref.read(rewardsRepositoryProvider);
      final wallet = await repo.getWallet();
      final txns = await repo.getTransactions();
      final payouts = await repo.getPayouts();
      if (mounted) {
        setState(() {
          _wallet = wallet;
          _transactions = txns;
          _payouts = payouts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.errorMessage;
          _isLoading = false;
        });
      }
    }
  }

  void _showPayoutDialog() {
    if (_wallet == null || _wallet!.availableCoins <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No available coins to withdraw.')));
      return;
    }

    final formKey = GlobalKey<FormState>();
    int coins = _wallet!.availableCoins;
    String method = 'UPI';
    String mobile = '';
    String upiId = '';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Request Payout'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Available: ${_wallet!.availableCoins} coins (₹${_wallet!.availableValueRupees.toStringAsFixed(2)})', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: coins.toString(),
                    decoration: const InputDecoration(labelText: 'Coins to Withdraw', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    onSaved: (v) => coins = int.tryParse(v ?? '') ?? 0,
                    validator: (v) {
                      final val = int.tryParse(v ?? '') ?? 0;
                      if (val <= 0) return 'Must be > 0';
                      if (val > _wallet!.availableCoins) return 'Exceeds balance';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: method,
                    decoration: const InputDecoration(labelText: 'Method', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                      DropdownMenuItem(value: 'PHONEPE', child: Text('PhonePe')),
                      DropdownMenuItem(value: 'BANK', child: Text('Bank Transfer')),
                    ],
                    onChanged: (v) => method = v ?? 'UPI',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Mobile Number', border: OutlineInputBorder()),
                    keyboardType: TextInputType.phone,
                    onSaved: (v) => mobile = v ?? '',
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'UPI ID (optional)', border: OutlineInputBorder()),
                    onSaved: (v) => upiId = v ?? '',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  Navigator.pop(ctx);
                  _submitPayout(coins, method, mobile, upiId);
                }
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitPayout(int coins, String method, String mobile, String upiId) async {
    setState(() => _isLoading = true);
    try {
      await ref.read(rewardsRepositoryProvider).requestPayout(
        coinsRequested: coins,
        payoutMethod: method,
        payoutMobile: mobile,
        payoutUpiId: upiId.isNotEmpty ? upiId : null,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payout requested successfully!')));
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.errorMessage)));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _wallet == null) {
      return Scaffold(appBar: AppBar(title: const Text('Wallet')), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null && _wallet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Wallet')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!, style: const TextStyle(color: Colors.red)),
              ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final wallet = _wallet!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet & Rewards'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Transactions'), Tab(text: 'Payouts')],
        ),
      ),
      body: Column(
        children: [
          // Wallet Balance Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Available Balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${wallet.availableCoins} Coins', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    Text('≈ ₹${wallet.availableValueRupees.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Locked: ${wallet.lockedCoins} | Lifetime: ${wallet.lifetimeEarnedCoins}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _showPayoutDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Request Payout', style: TextStyle(fontWeight: FontWeight.bold)),
                )
              ],
            ),
          ),

          // Tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTransactionsList(),
                _buildPayoutsList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    if (_transactions.isEmpty) return const Center(child: Text('No transactions yet.'));
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _transactions.length,
        itemBuilder: (ctx, i) {
          final tx = _transactions[i];
          final isCredit = tx.transactionType.contains('EARN') || tx.transactionType.contains('CREDIT');
          return Card(
            elevation: 1,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isCredit ? Colors.green[50] : Colors.red[50],
                child: Icon(isCredit ? Icons.add : Icons.remove, color: isCredit ? Colors.green : Colors.red),
              ),
              title: Text(tx.transactionType, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(tx.createdAt?.toLocal().toString().split('.')[0] ?? ''),
              trailing: Text('${isCredit ? '+' : '-'}${tx.coins}', style: TextStyle(color: isCredit ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPayoutsList() {
    if (_payouts.isEmpty) return const Center(child: Text('No payouts requested.'));
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _payouts.length,
        itemBuilder: (ctx, i) {
          final req = _payouts[i];
          Color statusColor;
          switch (req.status.toUpperCase()) {
            case 'APPROVED': statusColor = Colors.green; break;
            case 'REJECTED': statusColor = Colors.red; break;
            case 'PAID': statusColor = Colors.blue; break;
            default: statusColor = Colors.orange;
          }
          return Card(
            elevation: 1,
            child: ListTile(
              title: Text('Requested ₹${req.amountRupees.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(req.createdAt?.toLocal().toString().split('.')[0] ?? ''),
              trailing: Chip(
                label: Text(req.status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                backgroundColor: statusColor,
              ),
            ),
          );
        },
      ),
    );
  }
}
