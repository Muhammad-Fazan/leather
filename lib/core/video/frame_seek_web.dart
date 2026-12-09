import 'dart:html' as html;

/// Sets the HTML video time only when the browser is not already seeking.
/// Flutter's controller seek updates its own position immediately, so calling
/// it every frame keeps the element stuck at currentTime 0.
bool trySeekHtmlVideo(double seconds) {
  final node = html.document.querySelector('video');
  if (node is! html.VideoElement) return false;
  if (node.seeking) return false;
  if (node.readyState < 1) return false;
  final duration = node.duration;
  final max = duration.isFinite ? duration : seconds;
  final next = seconds.clamp(0.0, max);
  if ((node.currentTime - next).abs() < 0.04) return false;
  node.currentTime = next;
  return true;
}
