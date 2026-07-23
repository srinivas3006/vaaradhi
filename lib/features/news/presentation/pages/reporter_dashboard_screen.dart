import 'package:flutter/material.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/providers/ugc_providers.dart';

class ReporterDashboardScreen extends ConsumerStatefulWidget {
  const ReporterDashboardScreen({super.key});

  @override
  ConsumerState<ReporterDashboardScreen> createState() => _ReporterDashboardScreenState();
}

class _ReporterDashboardScreenState extends ConsumerState<ReporterDashboardScreen> {

  bool _isLoading = true;
  Map<String, dynamic>? _dashboardData;
  List<dynamic> _submissions = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchDashboard();
  }

  Future<void> _fetchDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final ugc = ref.read(ugcRemoteProvider);
      final dashResp = await ugc.fetchReporterDashboard();
      final subsResp = await ugc.fetchReporterSubmissions();
      final dashData = dashResp.data;
      final subsData = subsResp.data;
      if (mounted) {
        setState(() {
          _dashboardData = dashData['data'];
          _submissions = subsData['data'] ?? subsData['results'] ?? [];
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

  Widget _buildStatCard(String title, int count, IconData icon, MaterialColor color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.shade100),
        boxShadow: [
          BoxShadow(color: color.shade50.withValues(alpha: 0.5), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color.shade700),
                ),
              )
            ],
          ),
          Text(
            title,
            style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w600),
          )
        ],
      ),
    );
  }

  Widget _buildStatusListItem(String title, String status, String date) {
    Color statusColor;
    Color statusBgColor;
    if (status == 'Published') {
      statusColor = Colors.green[700]!;
      statusBgColor = Colors.green[50]!;
    } else if (status == 'Pending') {
      statusColor = Colors.orange[800]!;
      statusBgColor = Colors.orange[50]!;
    } else {
      statusColor = Colors.red[700]!;
      statusBgColor = Colors.red[50]!;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                Text(date, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orangeThemeColor = const Color(0xFFFF5A00);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : Colors.grey[50],
      appBar: AppBar(
        title: const Text("Reporter Dashboard"),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF5A00)))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          "Error loading dashboard: $_error",
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _fetchDashboard,
                          style: ElevatedButton.styleFrom(backgroundColor: orangeThemeColor),
                          child: const Text("Retry", style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchDashboard,
                  color: orangeThemeColor,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Your Statistics", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                              const SizedBox(height: 12),
                              GridView.count(
                                crossAxisCount: 2,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1.5,
                                children: [
                                  _buildStatCard(
                                    "Total Submitted",
                                    _dashboardData?['total_submissions'] ?? _submissions.length,
                                    Icons.article,
                                    Colors.blue,
                                  ),
                                  _buildStatCard(
                                    "Pending",
                                    _dashboardData?['pending_count'] ?? _submissions.where((s) => s['status']?.toString().toUpperCase() == 'PENDING').length,
                                    Icons.pending_actions,
                                    Colors.orange,
                                  ),
                                  _buildStatCard(
                                    "Published",
                                    (() {
                                      int count = (_dashboardData?['approved_count'] ?? 0) + (_dashboardData?['published_count'] ?? 0);
                                      if (count == 0) {
                                        count = _submissions.where((s) {
                                          final stat = s['status']?.toString().toUpperCase();
                                          return stat == 'PUBLISHED' || stat == 'APPROVED';
                                        }).length;
                                      }
                                      return count;
                                    })(),
                                    Icons.check_circle,
                                    Colors.green,
                                  ),
                                  _buildStatCard(
                                    "Rejected",
                                    (() {
                                      int count = _dashboardData?['rejected_count'] ?? 0;
                                      if (count == 0) {
                                        count = _submissions.where((s) => s['status']?.toString().toUpperCase() == 'REJECTED').length;
                                      }
                                      if (count == 0) {
                                        int total = _dashboardData?['total_submissions'] ?? _submissions.length;
                                        int pending = _dashboardData?['pending_count'] ?? _submissions.where((s) => s['status']?.toString().toUpperCase() == 'PENDING').length;
                                        int published = (_dashboardData?['approved_count'] ?? 0) + (_dashboardData?['published_count'] ?? 0);
                                        if (published == 0) {
                                          published = _submissions.where((s) => s['status']?.toString().toUpperCase() == 'PUBLISHED' || s['status']?.toString().toUpperCase() == 'APPROVED').length;
                                        }
                                        if (total > (pending + published)) {
                                          count = total - pending - published;
                                        }
                                      }
                                      return count;
                                    })(),
                                    Icons.cancel,
                                    Colors.red,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Text("Recent Submissions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),
                      if (_submissions.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.newspaper, size: 80, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text(
                                  "You haven't submitted any news yet.",
                                  style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final sub = _submissions[index];
                              final title = sub['title'] ?? 'Untitled';
                              
                              String statusStr = sub['status']?.toString() ?? 'PENDING';
                              if (statusStr.toUpperCase() == 'PUBLISHED' || statusStr.toUpperCase() == 'APPROVED') {
                                statusStr = 'Published';
                              } else if (statusStr.toUpperCase() == 'PENDING') {
                                statusStr = 'Pending';
                              } else if (statusStr.toUpperCase() == 'REJECTED') {
                                statusStr = 'Rejected';
                              }
                              
                              final date = sub['created_at'] != null && sub['created_at'].toString().length >= 10
                                  ? sub['created_at'].toString().substring(0, 10)
                                  : (sub['created_at']?.toString() ?? '');
                                  
                              return _buildStatusListItem(title, statusStr, date);
                            },
                            childCount: _submissions.length,
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
