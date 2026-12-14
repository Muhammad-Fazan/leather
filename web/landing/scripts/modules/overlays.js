/**
 * Scroll-linked editorial beats for the scrub stage.
 * Ranges are progress fractions across the sticky track.
 */

const BEATS = [
  { id: "intro", from: 0, to: 0.28 },
  { id: "mid", from: 0.28, to: 0.68 },
  { id: "close", from: 0.68, to: 1.01 },
];

export function createOverlayController(root) {
  const nodes = new Map(
    [...root.querySelectorAll("[data-beat]")].map((el) => [
      el.dataset.beat,
      el,
    ]),
  );

  let activeId = null;

  function setActive(id) {
    if (id === activeId) return;
    activeId = id;

    for (const [key, el] of nodes) {
      el.classList.toggle("is-active", key === id);
    }
  }

  function update(progress) {
    const beat = BEATS.find((b) => progress >= b.from && progress < b.to);
    setActive(beat?.id ?? "close");
  }

  setActive("intro");

  return { update };
}
