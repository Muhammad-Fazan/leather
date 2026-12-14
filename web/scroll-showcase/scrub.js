(() => {
  const video = document.getElementById("scrub-video");
  const track = document.querySelector(".scroll-track");
  const bar = document.getElementById("progress-bar");
  const label = document.getElementById("progress-label");
  const outlineEl = document.getElementById("copy-outline");
  const titleEl = document.getElementById("copy-title");
  const bodyEl = document.getElementById("copy-body");

  const DURATION = 12; // seconds
  const LERP = 0.18;

  let targetTime = 0;
  let currentTime = 0;
  let rafId = 0;

  const phases = [
    {
      until: 0.25,
      outline: "SCROLL",
      title: "the REVEAL",
      body: "Frame by frame.\nCraft in motion.",
    },
    {
      until: 0.5,
      outline: "OPEN",
      title: "the LAYERS",
      body: "Parts separate.\nStory unfolds.",
    },
    {
      until: 0.75,
      outline: "RETURN",
      title: "the FORM",
      body: "Assembled again.\nReady to carry.",
    },
    {
      until: 1.01,
      outline: "TAKE",
      title: "it WITH YOU",
      body: "Into the pocket.\nInto the day.",
    },
  ];

  function clamp(n, min, max) {
    return Math.min(max, Math.max(min, n));
  }

  function scrollProgress() {
    const rect = track.getBoundingClientRect();
    const trackHeight = track.offsetHeight;
    const viewport = window.innerHeight;
    // Progress across sticky travel (track - one viewport).
    const scrolled = clamp(-rect.top, 0, trackHeight - viewport);
    return scrolled / Math.max(1, trackHeight - viewport);
  }

  function updateCopy(progress) {
    const phase = phases.find((p) => progress < p.until) || phases.at(-1);
    if (outlineEl.textContent !== phase.outline) {
      outlineEl.textContent = phase.outline;
      titleEl.textContent = phase.title;
      bodyEl.textContent = phase.body;
    }
  }

  function onScroll() {
    const progress = scrollProgress();
    targetTime = progress * DURATION;
    bar.style.width = `${progress * 100}%`;
    label.textContent = `${(progress * DURATION).toFixed(1)}s / 12s`;
    updateCopy(progress);
  }

  function tick() {
    currentTime += (targetTime - currentTime) * LERP;
    if (Math.abs(targetTime - currentTime) < 0.001) {
      currentTime = targetTime;
    }

    if (video.readyState >= 1) {
      const max = Math.min(DURATION, video.duration || DURATION);
      const next = clamp(currentTime, 0, max);
      if (Math.abs(video.currentTime - next) > 0.01) {
        video.currentTime = next;
      }
      if (!video.paused) video.pause();
    }

    rafId = requestAnimationFrame(tick);
  }

  video.addEventListener("loadedmetadata", () => {
    video.pause();
    video.currentTime = 0;
    onScroll();
  });

  window.addEventListener("scroll", onScroll, { passive: true });
  window.addEventListener("resize", onScroll);

  onScroll();
  rafId = requestAnimationFrame(tick);

  window.addEventListener("beforeunload", () => cancelAnimationFrame(rafId));
})();
