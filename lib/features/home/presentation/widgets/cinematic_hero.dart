import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/bloc/bloc.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/home_scroll_cubit.dart';
import 'banner_video.dart';

/// Sticky full-viewport video stage. Scroll progress is lerped onto currentTime.
class CinematicHero extends StatefulWidget {
  const CinematicHero({super.key, required this.height});

  final double height;

  @override
  State<CinematicHero> createState() => _CinematicHeroState();
}

class _CinematicHeroState extends State<CinematicHero>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _video;
  Ticker? _ticker;
  StreamSubscription<HomeScrollState>? _scrollSub;
  var _viewReady = false;
  var _ready = false;

  /// Scroll position mapped to seconds. Down increases it, up decreases it.
  double _targetSeconds = 0;

  static const _seekEpsilon = 0.02;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    _initVideo();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<HomeScrollCubit>();
      _targetSeconds = cubit.state.videoSeconds;
      _scrollSub = cubit.stream.listen((state) {
        _targetSeconds = state.videoSeconds;
      });
    });
  }

  Future<void> _initVideo() async {
    if (kIsWeb) {
      mountBannerVideo();
      if (!mounted) return;
      setState(() => _viewReady = true);
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await loadBannerVideo(AppAssets.heroVideo);
          if (!mounted) return;
          setState(() => _ready = true);
          seekBannerVideo(_targetSeconds);
        } catch (_) {
          if (!mounted) return;
          setState(() => _ready = false);
        }
      });
      return;
    }

    final controller = VideoPlayerController.asset(
      AppAssets.heroVideo,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _video = controller;
    try {
      await controller.initialize();
      await controller.setLooping(false);
      await controller.setVolume(0);
      await controller.pause();
      await controller.seekTo(Duration.zero);
      if (!mounted) return;
      setState(() => _ready = true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _ready = false);
    }
  }

  void _onTick(Duration _) {
    if (!_ready) return;
    // Snap hard to the final frame once scrub reaches the end.
    final clamped = _targetSeconds >= HomeScrollCubit.scrubSeconds - 0.05
        ? HomeScrollCubit.scrubSeconds
        : _targetSeconds.clamp(0.0, HomeScrollCubit.scrubSeconds);

    if (kIsWeb) {
      seekBannerVideo(clamped);
      return;
    }

    final video = _video;
    if (video == null || !video.value.isInitialized) return;
    final pos = video.value.position.inMilliseconds / 1000.0;
    if ((pos - clamped).abs() < _seekEpsilon) return;
    video.seekTo(Duration(milliseconds: (clamped * 1000).round()));
    if (video.value.isPlaying) {
      video.pause();
    }
  }

  @override
  void dispose() {
    _scrollSub?.cancel();
    _ticker?.dispose();
    _video?.dispose();
    if (kIsWeb) disposeBannerVideo();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: BlocBuilder<HomeScrollCubit, HomeScrollState>(
        builder: (context, state) {
          return Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.background),
                if (_viewReady && kIsWeb) bannerVideoView(),
                if (!_ready)
                  Image.asset(
                    AppAssets.wallet02,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                if (_ready && !kIsWeb && _video != null)
                  FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _video!.value.size.width,
                      height: _video!.value.size.height,
                      child: VideoPlayer(_video!),
                    ),
                  ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.4),
                          Colors.transparent,
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                        stops: const [0, 0.2, 0.75, 1],
                      ),
                    ),
                  ),
                ),
                // Hide copy on the final held frame so the last shot stays clean.
                if (state.progress < 0.98)
                  Positioned(
                    left: 24,
                    top: MediaQuery.paddingOf(context).top + 88,
                    child: _HeroCopy(progress: state.progress),
                  ),
              ],
          );
        },
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    late final String outline;
    late final String title;
    late final String body;

    if (progress < 0.22) {
      outline = 'SCROLL';
      title = 'the wallet';
      body = 'Scroll down. The film moves with you.\nScroll up to play it back.';
    } else if (progress < 0.5) {
      outline = 'OPEN';
      title = 'the pockets';
      body = 'Cards, cash, and the stitch\nbetween them.';
    } else if (progress < 0.78) {
      outline = 'CLOSE';
      title = 'back together';
      body = 'It settles in the hand,\nready to carry.';
    } else {
      outline = 'NEXT';
      title = 'keep going';
      body = 'Bags and jackets are\njust below the film.';
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: Column(
        key: ValueKey(outline),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            outline,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w300,
                  letterSpacing: 6,
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 1.1
                    ..color = AppColors.cream.withValues(alpha: 0.8),
                ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.cream,
                  height: 1.05,
                ),
          ),
          const SizedBox(height: 14),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                  height: 1.45,
                ),
          ),
        ],
      ),
    );
  }
}

