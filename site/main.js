const beats = [
  { at: 0, kicker: "SCROLL", title: "the wallet", line: "Scroll down. The film moves with you.<br />Scroll up to play it back." },
  { at: 0.28, kicker: "OPEN", title: "the pockets", line: "Cards, cash, and the fold that holds them." },
  { at: 0.55, kicker: "CLOSE", title: "back together", line: "One piece of leather. Nothing extra." },
  { at: 0.8, kicker: "NEXT", title: "keep going", line: "The last frame scrolls into the piece." },
];

const video = document.querySelector("#film");
const copy = document.querySelector(".hero__copy");
const kicker = document.querySelector(".hero__kicker");
const title = document.querySelector(".hero__title");
const line = document.querySelector(".hero__line");

video.autoplay = false;
video.loop = false;
video.pause();

let duration = 12;
let wantTime = 0;
let seeking = false;
let beat = -1;

video.addEventListener("loadedmetadata", () => {
  duration = video.duration || 12;
  video.pause();
  video.currentTime = 0;
});

video.addEventListener("seeked", () => {
  seeking = false;
  if (Math.abs(video.currentTime - wantTime) > 0.04) seekTo(wantTime);
});

function seekTo(time) {
  wantTime = time;
  if (!video.duration || seeking) return;
  if (Math.abs(video.currentTime - time) < 0.04) return;
  seeking = true;
  video.pause();
  video.currentTime = time;
}

function paintBeat(progress) {
  if (progress > 0.96) {
    copy.style.opacity = "0";
    return;
  }
  copy.style.opacity = "1";
  let next = 0;
  beats.forEach((item, index) => {
    if (progress >= item.at) next = index;
  });
  if (next === beat) return;
  beat = next;
  const item = beats[next];
  kicker.textContent = item.kicker;
  title.textContent = item.title;
  line.innerHTML = item.line;
}

function boot() {
  gsap.registerPlugin(ScrollTrigger);

  const lenis = new Lenis({ lerp: 0.085, smoothWheel: true });
  lenis.on("scroll", ScrollTrigger.update);
  gsap.ticker.add((time) => lenis.raf(time * 1000));
  gsap.ticker.lagSmoothing(0);

  document.querySelectorAll('a[href^="#"]').forEach((link) => {
    link.addEventListener("click", (event) => {
      const target = document.querySelector(link.getAttribute("href"));
      if (!target) return;
      event.preventDefault();
      closeMenu();
      lenis.scrollTo(target);
    });
  });

  ScrollTrigger.create({
    trigger: ".hero",
    start: "top top",
    end: "+=320%",
    pin: true,
    anticipatePin: 1,
    scrub: 0.45,
    onUpdate(self) {
      seekTo(self.progress * duration);
      paintBeat(self.progress);
    },
  });

  gsap.utils.toArray(".piece, .card, .atelier").forEach((section) => {
    gsap.from(section, {
      y: 36,
      duration: 0.9,
      ease: "power3.out",
      scrollTrigger: {
        trigger: section,
        start: "top 86%",
        toggleActions: "play none none reverse",
      },
    });
  });
}

const menuButton = document.querySelector(".nav__menu");
const menu = document.querySelector(".menu");

function closeMenu() {
  menu.hidden = true;
  menuButton.setAttribute("aria-expanded", "false");
}

menuButton.addEventListener("click", () => {
  const open = menu.hidden;
  menu.hidden = !open;
  menuButton.setAttribute("aria-expanded", String(open));
});

document.querySelectorAll(".swatch").forEach((button) => {
  button.addEventListener("click", () => {
    document.querySelectorAll(".swatch").forEach((item) => item.classList.remove("is-on"));
    button.classList.add("is-on");
    document.querySelector("#hide").src = button.dataset.src;
    document.querySelector("#hide-name").textContent = button.dataset.name;
  });
});

document.querySelectorAll("[data-tilt]").forEach((card) => {
  card.addEventListener("mousemove", (event) => {
    const box = card.getBoundingClientRect();
    const x = (event.clientX - box.left) / box.width - 0.5;
    const y = (event.clientY - box.top) / box.height - 0.5;
    card.style.transform = `rotateX(${(-y * 7).toFixed(2)}deg) rotateY(${(x * 8).toFixed(2)}deg)`;
  });
  card.addEventListener("mouseleave", () => {
    card.style.transform = "";
  });
});

if (document.readyState === "complete") boot();
else window.addEventListener("load", boot);
