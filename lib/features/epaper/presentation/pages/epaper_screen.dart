import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/features/epaper/presentation/bloc/epaper_cubit.dart';
import 'package:varadhi/features/epaper/presentation/bloc/epaper_state.dart';

class EpaperScreen extends StatefulWidget {
  const EpaperScreen({super.key});

  @override
  State<EpaperScreen> createState() => _EpaperScreenState();
}

class _EpaperScreenState extends State<EpaperScreen> {
  final List<String> _editions = ['Main Edition', 'District Edition', 'Sunday Special', 'Magazine'];
  String _selectedEdition = 'Main Edition';

  late PhotoViewController _photoViewController;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _photoViewController = PhotoViewController();
    context.read<EpaperCubit>().fetchEpaper(_selectedEdition);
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

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).epaperTitle),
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
                      context.read<EpaperCubit>().fetchEpaper(edition);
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
            child: BlocBuilder<EpaperCubit, EpaperState>(
              builder: (context, state) {
                if (state is EpaperLoading || state is EpaperInitial) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                } else if (state is EpaperError) {
                  return Center(child: Text('Error: ${state.message}'));
                } else if (state is EpaperLoaded) {
                  final currentPages = state.pages;
                  if (currentPages.isEmpty) {
                    return Center(child: Text(AppLocalizations.of(context).noPagesFound));
                  }
                  
                  return Stack(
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
                              '${AppLocalizations.of(context).pageText} $_currentPage / ${currentPages.length}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}
