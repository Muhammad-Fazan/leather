import { createScrubController } from "./modules/scrub.js";
import { createOverlayController } from "./modules/overlays.js";
import { createSmoothScroll } from "./modules/smooth-scroll.js";

function initHeader() {
  const header = document.querySelector("[data-component='site-header']");
  if (!header) return;

  const sync = () => {
    header.classList.toggle("is-scrolled", window.scrollY > 24);
  };

  sync();
  return sync;
}

function init() {
  const video = document.getElementById("scrub-video");
  const track = document.querySelector("[data-component='scrub-track']");
  const overlaysRoot = document.querySelector("[data-component='scrub-overlays']");
  const bar = document.getElementById("progress-bar");
  const label = document.getElementById("progress-label");

  if (!video || !track || !overlaysRoot) return;

  const overlays = createOverlayController(overlaysRoot);
  const syncHeader = initHeader();

  const scrub = createScrubController({
    video,
    track,
    onProgress(progress, time) {
      if (bar) bar.style.width = `${progress * 100}%`;
      if (label) label.textContent = `${time.toFixed(1)}s`;
      overlays.update(progress);
    },
  });

  const smooth = createSmoothScroll({
    onScroll() {
      scrub.syncFromScroll();
      syncHeader?.();
    },
  });

  scrub.start();
  smooth.start();

  window.addEventListener("resize", () => scrub.syncFromScroll());
}

document.addEventListener("DOMContentLoaded", init);
