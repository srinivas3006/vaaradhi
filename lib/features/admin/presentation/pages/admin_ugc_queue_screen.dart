import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:varadhi/core/di/injection.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/features/admin/presentation/bloc/admin_ugc_queue_bloc.dart';
import 'package:varadhi/features/admin/presentation/pages/admin_ugc_review_screen.dart';

class AdminUgcQueueScreen extends StatelessWidget {
  const AdminUgcQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminUgcQueueBloc(repository: sl())..add(FetchUgcQueue()),
      child: const _AdminUgcQueueView(),
    );
  }
}

class _AdminUgcQueueView extends StatelessWidget {
  const _AdminUgcQueueView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moderation Queue'),
      ),
      body: BlocConsumer<AdminUgcQueueBloc, AdminUgcQueueState>(
        listener: (context, state) {
          if (state is AdminUgcQueueError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state is AdminUgcQueueLoading || state is AdminUgcQueueInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (state is AdminUgcQueueLoaded) {
            if (state.submissions.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
                    SizedBox(height: 16),
                    Text('Queue is empty!', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  ],
                ),
              );
            }
            
            return RefreshIndicator(
              onRefresh: () async {
                context.read<AdminUgcQueueBloc>().add(FetchUgcQueue(refresh: true));
              },
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: state.submissions.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final submission = state.submissions[index];
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: submission.thumbnailUrl.isNotEmpty 
                              ? submission.thumbnailUrl 
                              : submission.mediaUrl, // fallback
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey[300]),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[300],
                            width: 60, height: 60,
                            child: Icon(submission.type == 'video' ? Icons.videocam : Icons.image, color: Colors.grey),
                          ),
                        ),
                      ),
                      title: Text(submission.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('By: ${submission.submitterName}', maxLines: 1, style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(submission.type.toUpperCase(), style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (ctx) => BlocProvider.value(
                              value: context.read<AdminUgcQueueBloc>(),
                              child: AdminUgcReviewScreen(submission: submission),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            );
          }
          
          return const Center(child: Text('Failed to load queue'));
        },
      ),
    );
  }
}
