/**
 * Lenis inertial smooth scrolling, wired into rAF.
 */

export function createSmoothScroll({ onScroll } = {}) {
  if (typeof Lenis === "undefined") {
    console.warn("[LEATHER] Lenis unavailable — falling back to native scroll.");
    window.addEventListener("scroll", () => onScroll?.(), { passive: true });
    return {
      lenis: null,
      raf(time) {
        onScroll?.();
        requestAnimationFrame(raf);
      },
      start() {
        requestAnimationFrame(this.raf.bind(this));
      },
      destroy() {},
    };
  }

  const lenis = new Lenis({
    duration: 1.15,
    easing: (t) => Math.min(1, 1.001 - Math.pow(2, -10 * t)),
    smoothWheel: true,
    touchMultiplier: 1.4,
  });

  lenis.on("scroll", () => onScroll?.());

  function raf(time) {
    lenis.raf(time);
    requestAnimationFrame(raf);
  }

  return {
    lenis,
    start() {
      requestAnimationFrame(raf);
    },
    destroy() {
      lenis.destroy();
    },
  };
}
