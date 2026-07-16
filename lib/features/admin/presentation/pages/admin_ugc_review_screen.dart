import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:varadhi/core/models/ugc_submission.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/features/admin/presentation/bloc/admin_ugc_queue_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class AdminUgcReviewScreen extends StatefulWidget {
  final UgcSubmission submission;
  
  const AdminUgcReviewScreen({super.key, required this.submission});

  @override
  State<AdminUgcReviewScreen> createState() => _AdminUgcReviewScreenState();
}

class _AdminUgcReviewScreenState extends State<AdminUgcReviewScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  final TextEditingController _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.submission.type == 'video' && widget.submission.mediaUrl.isNotEmpty) {
      _initVideoPlayer();
    }
  }

  Future<void> _initVideoPlayer() async {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.submission.mediaUrl));
    await _videoPlayerController!.initialize();
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController!,
      autoPlay: true,
      looping: true,
    );
    setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _onApprove() {
    context.read<AdminUgcQueueBloc>().add(
      ReviewSubmission(submissionId: widget.submission.id, isApproved: true)
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Approved submission'), backgroundColor: Colors.green));
  }

  void _onReject() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Submission'),
        content: TextField(
          controller: _reasonController,
          decoration: const InputDecoration(hintText: 'Enter reason (optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          TextButton(
            onPressed: () {
              context.read<AdminUgcQueueBloc>().add(
                ReviewSubmission(
                  submissionId: widget.submission.id, 
                  isApproved: false,
                  rejectReason: _reasonController.text.isNotEmpty ? _reasonController.text : null,
                )
              );
              Navigator.pop(ctx); // Close dialog
              Navigator.pop(context); // Close screen
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rejected submission'), backgroundColor: Colors.red));
            }, 
            child: const Text('REJECT', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review Submission')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Media Preview
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: _buildMediaPreview(),
            ),
            const SizedBox(height: 24),
            
            // Metadata
            Text(widget.submission.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(widget.submission.submitterName, style: const TextStyle(color: Colors.grey)),
                const Spacer(),
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(widget.submission.createdAt, style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const Divider(height: 32),
            
            // Description
            const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(widget.submission.description, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 48),
            
            // Actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _onReject, 
                    icon: const Icon(Icons.close),
                    label: const Text('REJECT'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _onApprove, 
                    icon: const Icon(Icons.check),
                    label: const Text('APPROVE'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaPreview() {
    if (widget.submission.type == 'video') {
      if (_chewieController != null && _chewieController!.videoPlayerController.value.isInitialized) {
        return Chewie(controller: _chewieController!);
      } else {
        return const Center(child: CircularProgressIndicator(color: Colors.white));
      }
    } else {
      // Image or fallback
      return CachedNetworkImage(
        imageUrl: widget.submission.mediaUrl.isNotEmpty ? widget.submission.mediaUrl : widget.submission.thumbnailUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Colors.white)),
        errorWidget: (context, url, error) => const Center(child: Icon(Icons.broken_image, color: Colors.white, size: 48)),
      );
    }
  }
}
