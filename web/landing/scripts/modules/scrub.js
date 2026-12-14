/**
 * Sticky scroll → video.currentTime scrubbing with rAF + lerp.
 * Progress 0→1 across the tall track maps to 0→duration seconds.
 */

const DURATION = 12;
const LERP = 0.16;
const SEEK_EPS = 0.012;

function clamp(n, min, max) {
  return Math.min(max, Math.max(min, n));
}

export function createScrubController({
  video,
  track,
  onProgress,
}) {
  let targetTime = 0;
  let currentTime = 0;
  let rafId = 0;
  let running = false;

  function scrollProgress() {
    const rect = track.getBoundingClientRect();
    const trackHeight = track.offsetHeight;
    const viewport = window.innerHeight;
    const scrolled = clamp(-rect.top, 0, trackHeight - viewport);
    return scrolled / Math.max(1, trackHeight - viewport);
  }

  function syncFromScroll() {
    const progress = scrollProgress();
    targetTime = progress * DURATION;
    onProgress?.(progress, targetTime);
  }

  function tick() {
    currentTime += (targetTime - currentTime) * LERP;
    if (Math.abs(targetTime - currentTime) < 0.001) {
      currentTime = targetTime;
    }

    if (video.readyState >= 1) {
      const max = Math.min(DURATION, video.duration || DURATION);
      const next = clamp(currentTime, 0, max);
      if (Math.abs(video.currentTime - next) > SEEK_EPS) {
        video.currentTime = next;
      }
      if (!video.paused) video.pause();
    }

    rafId = requestAnimationFrame(tick);
  }

  function start() {
    if (running) return;
    running = true;
    video.pause();
    syncFromScroll();
    rafId = requestAnimationFrame(tick);
  }

  function stop() {
    running = false;
    cancelAnimationFrame(rafId);
  }

  video.addEventListener("loadedmetadata", () => {
    video.pause();
    video.currentTime = 0;
    syncFromScroll();
  });

  return {
    start,
    stop,
    syncFromScroll,
    getProgress: scrollProgress,
    duration: DURATION,
  };
}
