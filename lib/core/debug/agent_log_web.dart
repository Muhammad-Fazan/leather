import 'dart:convert';
import 'dart:html' as html;

void agentLog(
  String hypothesisId,
  String location,
  String message,
  Map<String, Object?> data,
) {
  // #region agent log
  html.HttpRequest.request(
    'http://127.0.0.1:7832/ingest/90b815d4-b153-410c-8b76-72bf19bf26c3',
    method: 'POST',
    requestHeaders: const {
      'Content-Type': 'application/json',
      'X-Debug-Session-Id': '070eee',
    },
    sendData: jsonEncode({
      'sessionId': '070eee',
      'runId': 'post-fix',
      'hypothesisId': hypothesisId,
      'location': location,
      'message': message,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    }),
  );
  // #endregion
}

void agentProbeVideo(String hypothesisId) {
  // #region agent log
  try {
    final videos = html.document.querySelectorAll('video');
    final items = <Map<String, Object?>>[];
    for (var i = 0; i < videos.length; i++) {
      final node = videos[i];
      if (node is! html.VideoElement) continue;
      final rect = node.getBoundingClientRect();
      final hit = html.document.elementFromPoint(
        (rect.left + rect.width / 2).round(),
        (rect.top + rect.height / 2).round(),
      );
      final buf = node.buffered;
      items.add({
        'readyState': node.readyState,
        'networkState': node.networkState,
        'seeking': node.seeking,
        'paused': node.paused,
        'currentTime': node.currentTime,
        'bufferedLen': buf.length,
        'bufferedEnd': buf.length == 0 ? 0 : buf.end(buf.length - 1),
        'videoWidth': node.videoWidth,
        'videoHeight': node.videoHeight,
        'rectW': rect.width,
        'rectH': rect.height,
        'rectL': rect.left,
        'rectT': rect.top,
        'hitTag': hit?.tagName ?? '',
        'hitId': hit?.id ?? '',
      });
    }
    final viewHit = html.document.elementFromPoint(
      ((html.window.innerWidth ?? 0) / 2).round(),
      ((html.window.innerHeight ?? 0) / 2).round(),
    );
    agentLog(hypothesisId, 'dom:video', 'video element probe', {
      'count': videos.length,
      'centerHitTag': viewHit?.tagName ?? '',
      'centerHitId': viewHit?.id ?? '',
      'videos': items,
    });
  } catch (error) {
    agentLog(hypothesisId, 'dom:video', 'probe failed', {
      'error': error.toString(),
    });
  }
  // #endregion
}
