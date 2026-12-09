// Web-only banner <video>. Scroll sets currentTime on a fully loaded blob.
// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';

html.VideoElement? _video;
String? _viewType;

/// Creates the banner <video> and registers it. Call [loadBannerVideo] after
/// the view is in the tree so the browser can decode frames.
void mountBannerVideo() {
  disposeBannerVideo();

  final video = html.VideoElement()
    ..muted = true
    ..autoplay = false
    ..controls = false
    ..preload = 'auto'
    ..setAttribute('playsinline', 'true')
    ..style.width = '100%'
    ..style.height = '100%'
    ..style.objectFit = 'cover'
    ..style.pointerEvents = 'none';

  final viewType = 'leather-banner-${identityHashCode(video)}';
  ui_web.platformViewRegistry.registerViewFactory(viewType, (int _) => video);
  _video = video;
  _viewType = viewType;
}

/// Points the banner at the real video file. Hosting serves byte ranges, so
/// the first frame can play before the whole file has downloaded.
Future<void> loadBannerVideo(String asset) async {
  final video = _video;
  if (video == null) return;

  video.src = ui_web.assetManager.getAssetUrl(asset);

  if (video.readyState >= 2) {
    video.pause();
    return;
  }

  final ready = Completer<void>();
  late StreamSubscription<html.Event> sub;
  sub = video.onLoadedData.listen((_) {
    if (!ready.isCompleted) ready.complete();
  });
  video.onError.listen((_) {
    if (!ready.isCompleted) {
      ready.completeError(StateError('banner video failed to load'));
    }
  });
  try {
    await ready.future.timeout(const Duration(seconds: 30));
  } finally {
    await sub.cancel();
  }
  video.pause();
  video.currentTime = 0;
}

void seekBannerVideo(double seconds) {
  final video = _video;
  if (video == null || video.readyState < 2) return;
  final duration = video.duration;
  final max = duration.isFinite && duration > 0 ? duration : seconds;
  final next = seconds.clamp(0.0, max);
  if ((video.currentTime - next).abs() < 0.02) return;
  video.pause();
  video.currentTime = next;
}

void setBannerVideoVisible(bool visible) {
  final video = _video;
  if (video == null) return;
  video.style.transform = 'none';
  video.style.visibility = visible ? 'visible' : 'hidden';
  video.style.opacity = visible ? '1' : '0';
}

Widget bannerVideoView() {
  final viewType = _viewType;
  if (viewType == null) return const SizedBox.shrink();
  return SizedBox.expand(child: HtmlElementView(viewType: viewType));
}

void disposeBannerVideo() {
  final video = _video;
  if (video != null) {
    video.pause();
    video.removeAttribute('src');
    video.load();
  }
  _video = null;
  _viewType = null;
}
