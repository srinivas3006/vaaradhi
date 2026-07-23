import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/features/epaper/presentation/providers/epaper_provider.dart';
import 'package:varadhi/core/widgets/location_selection_sheet.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'package:varadhi/core/state/locale_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class EpaperScreen extends ConsumerStatefulWidget {
  const EpaperScreen({super.key});

  @override
  ConsumerState<EpaperScreen> createState() => _EpaperScreenState();
}

class _EpaperScreenState extends ConsumerState<EpaperScreen> {
  int _selectedEditionIndex = 0;
  late PhotoViewController _photoViewController;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _photoViewController = PhotoViewController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(epaperNotifierProvider);
      if (state.epapers.isEmpty && !state.isLoading) {
        final locState = context.read<LocationCubit>().state;
        final lang = context.read<LocaleCubit>().state.languageCode;
        ref.read(epaperNotifierProvider.notifier).fetchFirstPage(
          stateName: locState.stateName,
          districtName: locState.district,
          lang: lang,
        );
      }
    });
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
    final state = ref.watch(epaperNotifierProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('E-Paper'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                if (!context.mounted) return;
                final dateStr = DateFormat('yyyy-MM-dd').format(date);
                final locState = context.read<LocationCubit>().state;
                final lang = context.read<LocaleCubit>().state.languageCode;
                ref.read(epaperNotifierProvider.notifier).fetchFirstPage(
                  date: dateStr,
                  stateName: locState.stateName,
                  districtName: locState.district,
                  lang: lang,
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.location_on_outlined),
            onPressed: () {
              LocationSelectionSheet.show(context, onLocationSelected: () {
                final locState = context.read<LocationCubit>().state;
                final lang = context.read<LocaleCubit>().state.languageCode;
                ref.read(epaperNotifierProvider.notifier).fetchFirstPage(
                  stateName: locState.stateName,
                  districtName: locState.district,
                  lang: lang,
                );
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Edition Filters
          if (state.epapers.isNotEmpty)
            Container(
              height: 50,
              color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: state.epapers.length,
                itemBuilder: (context, index) {
                  final epaper = state.epapers[index];
                  final isSelected = index == _selectedEditionIndex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedEditionIndex = index;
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
                            epaper.title,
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
            child: Builder(
              builder: (context) {
                if (state.isLoading && state.epapers.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                } else if (state.error != null && state.epapers.isEmpty) {
                  return Center(child: Text('Error: ${state.error}'));
                } else if (state.epapers.isNotEmpty) {
                  if (_selectedEditionIndex >= state.epapers.length) {
                    return const Center(child: Text('Invalid selection'));
                  }
                  
                  final selectedEpaper = state.epapers[_selectedEditionIndex];
                  final currentPages = [selectedEpaper.pdfUrl];
                  
                  if (currentPages.isEmpty || currentPages.first.isEmpty) {
                    return const Center(child: Text('No pages found for this edition'));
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
                              'పేజీ $_currentPage / ${currentPages.length}',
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
