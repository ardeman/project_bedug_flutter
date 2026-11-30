// Progressive enhancement: content is visible before scripts run and when
// observers or animation APIs are unavailable. Scroll only toggles header state
// and, when needed, drives chapter scrub variables as a CSS timeline fallback.
const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
const desktop = window.matchMedia("(min-width: 900px)");
const animations = new Set();
const chapterVars = [
  "--chapter-progress",
  "--chapter-copy-opacity",
  "--chapter-copy-y",
  "--chapter-shot-opacity",
  "--chapter-shot-y",
  "--chapter-shot-scale",
];

function supportsViewTimeline() {
  return typeof CSS !== "undefined" && CSS.supports && CSS.supports("animation-timeline", "view()");
}

function reveal(element, delay = 0) {
  if (motion.matches || !element.animate) return;
  const animation = element.animate(
    [
      { opacity: 0, transform: "translateY(24px)" },
      { opacity: 1, transform: "translateY(0)" },
    ],
    { duration: 650, delay, easing: "cubic-bezier(0.2, 0.7, 0.2, 1)", fill: "backwards" },
  );
  animations.add(animation);
  animation.finished.catch(() => {}).finally(() => animations.delete(animation));
}

function clearChapterScrub(features, chapters) {
  if (features) features.classList.remove("js-chapter-scrub");
  for (const chapter of chapters) {
    for (const name of chapterVars) chapter.style.removeProperty(name);
  }
}

function chapterProgress(chapter) {
  const rect = chapter.getBoundingClientRect();
  const travel = Math.max(rect.height - window.innerHeight, 1);
  return Math.min(1, Math.max(0, -rect.top / travel));
}

function applyChapterScrub(chapter, progress) {
  const peak = 1 - Math.min(1, Math.abs(progress - 0.5) * 2.4);
  chapter.style.setProperty("--chapter-progress", progress.toFixed(4));
  chapter.style.setProperty("--chapter-copy-opacity", (0.2 + peak * 0.8).toFixed(4));
  chapter.style.setProperty("--chapter-copy-y", `${((0.5 - progress) * 40).toFixed(2)}px`);
  chapter.style.setProperty("--chapter-shot-opacity", (0.4 + peak * 0.6).toFixed(4));
  chapter.style.setProperty("--chapter-shot-y", `${((0.5 - progress) * -32).toFixed(2)}px`);
  chapter.style.setProperty("--chapter-shot-scale", (0.9 + peak * 0.12).toFixed(4));
}

function setupChapterScrub() {
  const features = document.querySelector(".features");
  const chapters = [...document.querySelectorAll(".feature")];
  if (!features || chapters.length === 0) return null;

  let frame = 0;
  function update() {
    frame = 0;
    if (motion.matches || !desktop.matches || supportsViewTimeline()) {
      clearChapterScrub(features, chapters);
      return;
    }
    features.classList.add("js-chapter-scrub");
    for (const chapter of chapters) applyChapterScrub(chapter, chapterProgress(chapter));
  }

  function schedule() {
    if (frame) return;
    frame = requestAnimationFrame(update);
  }

  update();
  motion.addEventListener("change", schedule);
  desktop.addEventListener("change", schedule);
  window.addEventListener("scroll", schedule, { passive: true });
  window.addEventListener("resize", schedule);
  return { update: schedule, clear() { clearChapterScrub(features, chapters); } };
}

motion.addEventListener("change", () => {
  if (motion.matches) {
    for (const animation of animations) animation.cancel();
    animations.clear();
  }
});

// Only animate the entrance when the visitor starts at the top of the page.
if (!window.location.hash && window.scrollY < 80) {
  document.querySelectorAll(".hero-copy > *, .hero-stage").forEach((element, i) => {
    reveal(element, Math.min(i * 70, 280));
  });
}

setupChapterScrub();

if ("IntersectionObserver" in window) {
  const reveals = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      reveal(entry.target);
      reveals.unobserve(entry.target);
    }
  }, { threshold: 0.08 });
  // Sticky desktop chapters scrub via CSS or the JS fallback above; stacked
  // mobile chapters and the sections after the dark stage still fade in once.
  const revealTargets = [".features-intro", ".facts > div", ".pledge-inner", ".stores > li", ".plan > div"];
  if (!desktop.matches) revealTargets.push(".feature-stage");
  document.querySelectorAll(revealTargets.join(", "))
    .forEach((element) => reveals.observe(element));

  function trackSections(selector, followTab = false) {
    const links = [...document.querySelectorAll(selector)];
    const visible = new Set();
    let previous;
    const sections = new IntersectionObserver((entries) => {
      for (const entry of entries) {
        if (entry.isIntersecting) visible.add(entry.target.id);
        else visible.delete(entry.target.id);
      }
      const current = links.find((link) => visible.has(link.hash.slice(1)));
      for (const link of links) {
        if (link === current) link.setAttribute("aria-current", "location");
        else link.removeAttribute("aria-current");
      }
      if (followTab && current && current !== previous) {
        const menu = current.parentElement;
        const bounds = menu.getBoundingClientRect();
        const tab = current.getBoundingClientRect();
        if (tab.left < bounds.left || tab.right > bounds.right) {
          // Scroll only the menu. scrollIntoView can also move the page;
          // physical rectangle offsets work in both LTR and RTL layouts.
          menu.scrollBy({
            left: tab.left - bounds.left - (bounds.width - tab.width) / 2,
            behavior: motion.matches ? "instant" : "smooth",
          });
        }
      }
      previous = current;
    }, { rootMargin: "-20% 0px -45% 0px", threshold: 0 });
    for (const link of links) {
      const section = document.getElementById(link.hash.slice(1));
      if (section) sections.observe(section);
    }
  }
  trackSections('.top-nav a[href^="#"]');
  trackSections('.feature-links a[href^="#"]', true);
}

const language = document.querySelector(".lang");
if (language) {
  document.addEventListener("click", (event) => {
    if (!language.contains(event.target)) language.open = false;
  });
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && language.open) {
      language.open = false;
      language.querySelector("summary").focus();
    }
  });
}

// The home hero owns the first screen; inner pages keep their regular header.
const homeHeader = document.querySelector('.top-home');
if (homeHeader) {
  function updateHeader() {
    const atTop = window.scrollY <= 16;
    homeHeader.classList.toggle('is-at-top', atTop);
    homeHeader.inert = atTop;
  }
  updateHeader();
  window.addEventListener('scroll', updateHeader, { passive: true });
}
