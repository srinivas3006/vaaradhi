import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:varadhi/features/reels/presentation/bloc/reels_cubit.dart';
import 'package:varadhi/features/reels/presentation/bloc/reels_state.dart';
import 'package:varadhi/features/reels/models.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'package:varadhi/core/state/locale_cubit.dart';
import 'package:varadhi/features/reels/presentation/manager/reels_controller_manager.dart';
import 'package:varadhi/features/reels/presentation/manager/reels_visibility_manager.dart';
import '../widgets/reel_page.dart';
import '../widgets/reel_loading.dart';
import '../widgets/reel_error.dart';

/// Full-screen vertical shorts feed — Way2News style.
///
/// Uses [ReelsControllerManager] (id-keyed, 5-window) for player lifecycle
/// and [ReelsVisibilityManager] for visibility + app-lifecycle pause/resume.
class ReelsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ReelsScreen({super.key, this.onBack});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  late final PageController _pageController;
  late final ReelsControllerManager _controllerManager;
  late final ReelsVisibilityManager _visibilityManager;

  int _currentIndex = 0;
  bool _didInitWindow = false;

  /// The id of the currently playing reel — used for play/pause calls.
  String _currentReelId = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController();
    _controllerManager = ReelsControllerManager();
    _visibilityManager = ReelsVisibilityManager();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<ReelsCubit>().state;
      if (state is ReelsLoaded) {
        _initWindow(state.reels);
      } else {
        final locState = context.read<LocationCubit>().state;
        final lang = context.read<LocaleCubit>().state.languageCode;
        context.read<ReelsCubit>().fetchReels(
          stateName: locState.stateName,
          district: locState.district,
          city: locState.city,
          subdistrict: locState.subdistrict,
          village: locState.village,
          lang: lang,
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visibilityManager.onLifecycleChanged(
      state,
      () => _controllerManager.play(_currentReelId),
      () => _controllerManager.pauseAll(),
    );
  }

  // ---------------------------------------------------------------------------
  // Window helpers
  // ---------------------------------------------------------------------------

  void _initWindow(List<VideoItem> reels) {
    if (reels.isEmpty || _didInitWindow) return;
    _didInitWindow = true;
    _currentReelId = reels[_currentIndex].id;
    _controllerManager.updateWindow(
      _currentIndex,
      reels,
      onControllerReady: _rebuild,
    );
  }

  void _onPageChanged(int index, List<VideoItem> reels) {
    // Pause the reel we're leaving.
    _controllerManager.pause(_currentReelId);

    _currentIndex = index;
    _currentReelId = reels[index].id;

    // Slide the window & auto-play the landed reel.
    _controllerManager.updateWindow(index, reels, onControllerReady: _rebuild);

    if (_visibilityManager.shouldPlay) {
      _controllerManager.play(_currentReelId);
    }

    // Infinite scroll: fetch next page when near the end.
    final cubitState = context.read<ReelsCubit>().state;
    if (cubitState is ReelsLoaded && index >= cubitState.reels.length - 3) {
      context.read<ReelsCubit>().fetchMoreReels();
    }
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _controllerManager.disposeAll();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: VisibilityDetector(
        key: const Key('reels-visibility-detector'),
        onVisibilityChanged: (info) {
          _visibilityManager.onVisibilityChanged(
            info,
            () => _controllerManager.play(_currentReelId),
            () => _controllerManager.pause(_currentReelId),
          );
        },
        child: BlocConsumer<ReelsCubit, ReelsState>(
          listener: (context, state) {
            if (state is ReelsLoaded &&
                state.reels.isNotEmpty &&
                !_didInitWindow) {
              _initWindow(state.reels);
            }
          },
          builder: (context, state) {
            if (state is ReelsInitial || (state is ReelsLoading && state.oldReels.isEmpty)) {
              return const ReelLoading();
            }

            if (state is ReelsError) {
              return ReelError(
                message: state.message,
                onRetry: () {
                  final locState = context.read<LocationCubit>().state;
                  final lang = context.read<LocaleCubit>().state.languageCode;
                  context.read<ReelsCubit>().fetchReels(
                    stateName: locState.stateName,
                    district: locState.district,
                    city: locState.city,
                    subdistrict: locState.subdistrict,
                    village: locState.village,
                    lang: lang,
                  );
                },
              );
            }

            final reels = state is ReelsLoaded
                ? state.reels
                : (state as ReelsLoading).oldReels;
            final isFetchingMore = state is ReelsLoaded && state.isFetchingMore;

            if (reels.isEmpty) {
              return ReelError(
                message: 'No shorts available.',
                onRetry: () {
                  final locState = context.read<LocationCubit>().state;
                  final lang = context.read<LocaleCubit>().state.languageCode;
                  context.read<ReelsCubit>().fetchReels(
                    stateName: locState.stateName,
                    district: locState.district,
                    city: locState.city,
                    subdistrict: locState.subdistrict,
                    village: locState.village,
                    lang: lang,
                  );
                },
              );
            }

            return _buildReelsFeed(reels, isFetchingMore);
          },
        ),
      ),
    );
  }

  Widget _buildReelsFeed(List<VideoItem> reels, bool isFetchingMore) {
    return Stack(
      children: [
        PageView.builder(
          scrollDirection: Axis.vertical,
          controller: _pageController,
          pageSnapping: true,
          physics: const ClampingScrollPhysics(), // Fast, low-friction curve
          onPageChanged: (idx) => _onPageChanged(idx, reels),
          itemCount: reels.length,
          itemBuilder: (context, index) {
            final reel = reels[index];
            return ReelPage(
              key: ValueKey(reel.id),
              reel: reel,
              controller: _controllerManager.getController(reel.id),
              manager: _controllerManager,
            );
          },
        ),
        if (isFetchingMore)
          const Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white54,
                  strokeWidth: 2,
                ),
              ),
            ),
          ),
        if (widget.onBack != null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, shadows: [Shadow(color: Colors.black54, blurRadius: 4)]),
              onPressed: widget.onBack,
            ),
          ),
      ],
    );
  }
}
