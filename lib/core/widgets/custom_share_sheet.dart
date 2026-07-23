import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:varadhi/core/theme/app_theme.dart';

class CustomShareSheet extends StatelessWidget {
  final String text;
  final String url;
  final VoidCallback onMoreTap;

  const CustomShareSheet({
    super.key,
    required this.text,
    required this.url,
    required this.onMoreTap,
  });

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.tryParse(urlString);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _shareToWhatsApp(BuildContext context) {
    final encodedText = Uri.encodeComponent(text);
    _launchUrl('https://wa.me/?text=$encodedText');
    Navigator.pop(context);
  }

  void _shareToFacebook(BuildContext context) {
    final encodedUrl = Uri.encodeComponent(url);
    _launchUrl('https://www.facebook.com/sharer/sharer.php?u=$encodedUrl');
    Navigator.pop(context);
  }

  void _shareToTwitter(BuildContext context) {
    final encodedText = Uri.encodeComponent(text);
    _launchUrl('https://twitter.com/intent/tweet?text=$encodedText');
    Navigator.pop(context);
  }

  void _shareToThreads(BuildContext context) {
    final encodedText = Uri.encodeComponent(text);
    _launchUrl('https://www.threads.net/intent/post?text=$encodedText');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Share via',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildShareIcon(
                icon: Icons.chat,
                label: 'WhatsApp',
                color: const Color(0xFF25D366),
                onTap: () => _shareToWhatsApp(context),
              ),
              _buildShareIcon(
                icon: Icons.facebook,
                label: 'Facebook',
                color: const Color(0xFF1877F2),
                onTap: () => _shareToFacebook(context),
              ),
              _buildShareIcon(
                icon: Icons.alternate_email,
                label: 'Threads',
                color: isDark ? Colors.white : Colors.black,
                onTap: () => _shareToThreads(context),
              ),
              _buildShareIcon(
                icon: Icons.close, // Using close icon to vaguely represent X/Twitter, or we could just use an Image
                label: 'X (Twitter)',
                color: isDark ? Colors.white : Colors.black,
                onTap: () => _shareToTwitter(context),
              ),
              _buildShareIcon(
                icon: Icons.more_horiz,
                label: 'More',
                color: AppColors.primary,
                onTap: () {
                  Navigator.pop(context);
                  onMoreTap();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildShareIcon({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  static void show(BuildContext context, {required String text, required String url, required VoidCallback onMoreTap}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => CustomShareSheet(text: text, url: url, onMoreTap: onMoreTap),
    );
  }
}
