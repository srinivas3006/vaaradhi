import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:varadhi/core/theme/app_theme.dart';

class EpaperScreen extends StatefulWidget {
  const EpaperScreen({super.key});

  @override
  State<EpaperScreen> createState() => _EpaperScreenState();
}

class _EpaperScreenState extends State<EpaperScreen> {
  final List<String> _editions = ['Main Edition', 'District Edition', 'Sunday Special', 'Magazine'];
  String _selectedEdition = 'Main Edition';

  // Mock high-definition broadsheet pages mapped by edition
  final Map<String, List<String>> _ePaperData = {
    'Main Edition': [
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDRzMBD-W_nKQNM5jpcHmt397a-1e0on2Bs8LoPZ3dU0ShrJsAZv5PtzUZGFst09e2tt-eZJJ5hbReJbHBdYavnjfEbtpd1i2sBS6jTVW_5TX20yeuE-mnr8tcL_8CqyExS-E3W8vTaPocmo2EkH3zzK6qLwYQfHGxW5_ZorYgFl3_G7zFZzK9QbUvP8GXznFZAL8iDkP233muPVR_IOk5pHfWd3-58UO4ScJMpPFZu4-TPxaYqbcaXC1QJ_R0VT2EVQAmf1rURCNI',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCb6ZO8_1_E2sz3q3YI29-u9j7kKmSH8qSUd6tA6iLq-dDqpnZU9Ad83mgxl9DthXW1jjzYoWwgLE7XqpEDV96IQQJczSJej_GPChbpVHJb4S27yb0BtIjeopNxxKX12ux2NKg7m1Evt8patd3shpYCMIqAP769Y_b9WShrMDFZqBbVpr6st0jrV_6Gb1yhoEomYkktMWjdVyqJU9U759DuqFzmNLZdXVnNxw0EEKQglWrGQ4pBpIZRJVpNBh0uRMvK6VCM7P5Q9iM',
    ],
    'District Edition': [
      'https://picsum.photos/seed/district1/800/1200',
      'https://picsum.photos/seed/district2/800/1200',
    ],
    'Sunday Special': [
      'https://picsum.photos/seed/sunday1/800/1200',
    ],
    'Magazine': [
      'https://picsum.photos/seed/mag1/800/1200',
      'https://picsum.photos/seed/mag2/800/1200',
    ],
  };

  late PhotoViewController _photoViewController;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _photoViewController = PhotoViewController();
  }

  @override
  void dispose() {
    _photoViewController.dispose();
    super.dispose();
  }

  void _zoomIn() {
    if (_photoViewController.scale != null) {
      _photoViewController.scale = (_photoViewController.scale! + 0.5).clamp(0.5, 3.0);
    }
  }

  void _zoomOut() {
    if (_photoViewController.scale != null) {
      _photoViewController.scale = (_photoViewController.scale! - 0.5).clamp(0.5, 3.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentPages = _ePaperData[_selectedEdition] ?? [];

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('E-Paper'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () {
              // Open date picker
            },
          ),
          IconButton(
            icon: const Icon(Icons.location_on_outlined),
            onPressed: () {
              // Open district selector
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Edition Filters
          Container(
            height: 50,
            color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _editions.length,
              itemBuilder: (context, index) {
                final edition = _editions[index];
                final isSelected = edition == _selectedEdition;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedEdition = edition;
                        _currentPage = 1; // reset page
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : (isDark ? AppColors.cardDark : AppColors.cardLight),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : (isDark ? Colors.white24 : Colors.black12),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          edition,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // E-Paper Viewer
          Expanded(
            child: Stack(
              children: [
                PhotoViewGallery.builder(
                  itemCount: currentPages.length,
                  builder: (context, index) {
                    return PhotoViewGalleryPageOptions(
                      imageProvider: NetworkImage(currentPages[index]),
                      initialScale: PhotoViewComputedScale.contained,
                      minScale: PhotoViewComputedScale.contained,
                      maxScale: PhotoViewComputedScale.covered * 3.0,
                      heroAttributes: PhotoViewHeroAttributes(tag: currentPages[index]),
                      controller: _photoViewController,
                    );
                  },
                  scrollPhysics: const BouncingScrollPhysics(),
                  backgroundDecoration: BoxDecoration(
                    color: isDark ? Colors.black87 : Colors.grey[200],
                  ),
                  pageController: PageController(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index + 1;
                    });
                  },
                  loadingBuilder: (context, event) => Center(
                    child: CircularProgressIndicator(
                      value: event == null
                          ? 0
                          : event.expectedTotalBytes != null
                              ? event.cumulativeBytesLoaded / (event.expectedTotalBytes ?? 1)
                              : null,
                    ),
                  ),
                ),

                // Manual Zoom Controls
                Positioned(
                  right: 16,
                  bottom: 80,
                  child: Column(
                    children: [
                      FloatingActionButton(
                        heroTag: 'zoomInBtn',
                        mini: true,
                        backgroundColor: isDark ? AppColors.cardDark : Colors.white,
                        onPressed: _zoomIn,
                        child: Icon(Icons.zoom_in, color: isDark ? Colors.white : Colors.black87),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton(
                        heroTag: 'zoomOutBtn',
                        mini: true,
                        backgroundColor: isDark ? AppColors.cardDark : Colors.white,
                        onPressed: _zoomOut,
                        child: Icon(Icons.zoom_out, color: isDark ? Colors.white : Colors.black87),
                      ),
                    ],
                  ),
                ),

                // Page Indicator overlay
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'పేజీ $_currentPage / ${currentPages.length}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
