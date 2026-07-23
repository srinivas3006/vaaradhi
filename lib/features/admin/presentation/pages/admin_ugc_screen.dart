import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/core_providers.dart';
import '../../../../core/utils/error_message_ext.dart';

class AdminUgcScreen extends ConsumerStatefulWidget {
  const AdminUgcScreen({super.key});

  @override
  ConsumerState<AdminUgcScreen> createState() => _AdminUgcScreenState();
}

class _AdminUgcScreenState extends ConsumerState<AdminUgcScreen> {
  List<dynamic> items = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _fetchQueue());
  }

  Future<void> _fetchQueue() async {
    setState(() => isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.dio.get('/admin/api/ugc/queue/');
      
      dynamic data = res.data;
      List<dynamic> newItems = [];
      if (data is Map<String, dynamic>) {
        if (data['data'] is Map<String, dynamic> && data['data']['results'] is List) {
          newItems = data['data']['results'];
        } else if (data['data'] is List) {
          newItems = data['data'];
        } else if (data['results'] is List) {
          newItems = data['results'];
        }
      }
      
      setState(() {
        items = newItems;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.errorMessage)));
      }
    }
  }

  Future<void> _action(String id, String action) async {
    try {
      final client = ref.read(apiClientProvider);
      await client.dio.post('/admin/api/ugc/submissions/$id/$action/');
      _fetchQueue();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.errorMessage)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin UGC Approve'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchQueue,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(child: Text("No submissions in queue."))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final id = item['id']?.toString() ?? '';
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(item['title']?.toString() ?? 'No Title'),
                        subtitle: Text(item['description']?.toString() ?? 'No description'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check, color: Colors.green),
                              tooltip: 'Approve',
                              onPressed: () => _action(id, 'approve'),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              tooltip: 'Reject',
                              onPressed: () => _action(id, 'reject'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
