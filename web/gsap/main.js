const HERO_SRC = "/assets/videos/wallet-12s.mp4";

const beats = [
  {
    at: 0,
    kicker: "SCROLL",
    title: "the wallet",
    line: "Scroll down. The film moves with you.<br />Scroll up to play it back.",
  },
  {
    at: 0.26,
    kicker: "OPEN",
    title: "the pockets",
    line: "Cards, cash, and the fold that holds them.",
  },
  {
    at: 0.52,
    kicker: "CLOSE",
    title: "back together",
    line: "One piece of leather. Nothing extra.",
  },
  {
    at: 0.76,
    kicker: "NEXT",
    title: "keep going",
    line: "The last frame scrolls into the piece.",
  },
];

const video = document.querySelector(".film__video");
const copy = document.querySelector(".film__copy");
const kicker = document.querySelector(".film__kicker");
const title = document.querySelector(".film__title");
const line = document.querySelector(".film__line");

let duration = 12;
let wantTime = 0;
let seeking = false;
let beatIndex = -1;

function paintBeat(progress) {
  if (progress > 0.96) {
    copy.style.opacity = "0";
    return;
  }
  copy.style.opacity = "1";
  let next = 0;
  for (let i = 0; i < beats.length; i += 1) {
    if (progress >= beats[i].at) next = i;
  }
  if (next === beatIndex) return;
  beatIndex = next;
  const beat = beats[next];
  gsap.fromTo(
    copy,
    { y: 16, opacity: 0.2 },
    { y: 0, opacity: 1, duration: 0.45, ease: "power2.out", overwrite: true }
  );
  kicker.textContent = beat.kicker;
  title.textContent = beat.title;
  line.innerHTML = beat.line;
}

function seekTo(time) {
  wantTime = time;
  if (!video.duration || seeking) return;
  if (Math.abs(video.currentTime - time) < 0.03) return;
  seeking = true;
  video.currentTime = time;
}

video.addEventListener("seeked", () => {
  seeking = false;
  if (Math.abs(video.currentTime - wantTime) > 0.03) seekTo(wantTime);
});

async function mountFilm() {
  const response = await fetch(HERO_SRC);
  const blob = await response.blob();
  video.src = URL.createObjectURL(blob);
  await new Promise((resolve, reject) => {
    video.addEventListener("loadedmetadata", resolve, { once: true });
    video.addEventListener("error", reject, { once: true });
  });
  duration = video.duration || 12;
  video.pause();
}

function setupScroll() {
  gsap.registerPlugin(ScrollTrigger);

  const lenis = new Lenis({
    lerp: 0.085,
    smoothWheel: true,
  });
  lenis.on("scroll", ScrollTrigger.update);
  gsap.ticker.add((time) => {
    lenis.raf(time * 1000);
  });
  gsap.ticker.lagSmoothing(0);

  document.querySelectorAll('a[href^="#"]').forEach((link) => {
    link.addEventListener("click", (event) => {
      const id = link.getAttribute("href");
      const target = document.querySelector(id);
      if (!target) return;
      event.preventDefault();
      closeMenu();
      lenis.scrollTo(target, { offset: 0 });
    });
  });

  // Pin the film while the scroll scrubs it. When the pin ends, this same
  // frame is a normal page section and scrolls up into the next chapter.
  ScrollTrigger.create({
    trigger: ".film",
    start: "top top",
    end: "+=400%",
    pin: true,
    pinSpacing: true,
    anticipatePin: 1,
    scrub: 0.35,
    onUpdate(self) {
      seekTo(self.progress * duration);
      paintBeat(self.progress);
    },
  });

  gsap.utils.toArray(".chapter").forEach((chapter) => {
    gsap.from(chapter.querySelector(".chapter__copy"), {
      y: 28,
      duration: 0.9,
      ease: "power3.out",
      scrollTrigger: {
        trigger: chapter,
        start: "top 78%",
        toggleActions: "play none none reverse",
      },
    });
    gsap.from(chapter.querySelector(".chapter__figure"), {
      y: 40,
      duration: 1.05,
      ease: "power3.out",
      scrollTrigger: {
        trigger: chapter,
        start: "top 82%",
        toggleActions: "play none none reverse",
      },
    });
  });

  const carry = document.querySelector(".chapter__clip");
  ScrollTrigger.create({
    trigger: "#bags",
    start: "top 70%",
    end: "bottom 30%",
    onEnter: () => carry.play().catch(() => {}),
    onEnterBack: () => carry.play().catch(() => {}),
    onLeave: () => carry.pause(),
    onLeaveBack: () => carry.pause(),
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
  menuButton.setAttribute("aria-expanded", open ? "true" : "false");
});

mountFilm()
  .then(setupScroll)
  .catch(() => {
    video.src = HERO_SRC;
    setupScroll();
  });
