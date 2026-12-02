import { readFileSync } from 'node:fs';
import { runInNewContext } from 'node:vm';
import assert from 'node:assert/strict';
import test from 'node:test';

const source = readFileSync(new URL('../site/static/experience.js', import.meta.url), 'utf8');

function setup({
  reduced = false,
  desktop = false,
  viewTimeline = false,
  observers = true,
  hash = '',
  scrollY = 0,
  home = true,
  chapterRect = { top: -400, height: 1600 },
  heroRect = { top: 0, height: 800 },
} = {}) {
  const events = {};
  const mediaListeners = {};
  const observersCreated = [];
  const animations = [];
  const raf = [];
  const motion = {
    matches: reduced,
    addEventListener: (name, fn) => { (mediaListeners.motion ??= []).push(fn); events.motion = fn; },
  };
  const desktopQuery = {
    matches: desktop,
    addEventListener: (name, fn) => { (mediaListeners.desktop ??= []).push(fn); },
  };
  function element(id) {
    return {
      id, hash: `#${id}`, attributes: {}, classList: { contains: name => name === 'feature' && id.startsWith('feature-') },
      style: {
        props: {},
        setProperty(name, value) { this.props[name] = value; },
        removeProperty(name) { delete this.props[name]; },
      },
      setAttribute(key, value) { this.attributes[key] = value; },
      removeAttribute(key) { delete this.attributes[key]; },
      addEventListener(name, fn) { (events[`el-${id}-${name}:all`] ??= []).push(fn); },
      getBoundingClientRect: () => ({ top: 0, left: 0, right: 0, bottom: 0, width: 0, height: 0 }),
      animate(frames, options) {
        const animation = { frames, options, cancelled: false, finished: new Promise(() => {}), cancel() { this.cancelled = true; } };
        animations.push(animation);
        return animation;
      },
    };
  }
  const header = { classes: new Set(), inert: false, classList: { toggle(name, value) { if (value) header.classes.add(name); else header.classes.delete(name); } } };
  const features = {
    classes: new Set(),
    classList: {
      add(name) { features.classes.add(name); },
      remove(name) { features.classes.delete(name); },
      toggle(name, force) {
        if (force) features.classes.add(name);
        else features.classes.delete(name);
        return force;
      },
    },
  };
  const heroCopy = element('hero-copy');
  const hero = {
    id: 'hero',
    classes: new Set(),
    classList: {
      add(name) { hero.classes.add(name); },
      remove(name) { hero.classes.delete(name); },
      toggle(name, force) {
        if (force) hero.classes.add(name);
        else hero.classes.delete(name);
        return force;
      },
      contains(name) { return hero.classes.has(name); },
    },
    style: {
      props: {},
      setProperty(name, value) { this.props[name] = value; },
      removeProperty(name) { delete this.props[name]; },
    },
    getBoundingClientRect: () => heroRect,
  };
  const feature = element('features');
  const download = element('download');
  const featureChapter = element('feature-quran');
  featureChapter.getBoundingClientRect = () => chapterRect;
  const flipBook = {
    dataset: { frames: '8' },
    querySelectorAll: () => [],
  };
  featureChapter.querySelector = selector => {
    if (selector === '.shot-stage') return { dataset: { motion: 'flip' } };
    if (selector === '.shot-duo[data-frames]') return flipBook;
    return null;
  };
  const links = [element('features'), element('download')];
  const chapterLinks = [
    element('feature-quran'),
    element('feature-dzikir'),
    element('feature-qibla'),
  ];
  const menuScrolls = [];
  const menu = { getBoundingClientRect: () => ({ left: 20, right: 370, width: 350 }), scrollBy: options => menuScrolls.push(options) };
  for (const link of chapterLinks) {
    link.parentElement = menu;
    link.rect = { left: 28, right: 250, width: 222 };
    link.getBoundingClientRect = () => link.rect;
  }
  const chapters = {
    'feature-quran': featureChapter,
    'feature-dzikir': element('feature-dzikir'),
    'feature-qibla': element('feature-qibla'),
    'feature-fasting': element('feature-fasting'),
  };
  const countBook = {
    dataset: { frames: '4' },
    querySelectorAll: () => [],
  };
  chapters['feature-dzikir'].getBoundingClientRect = () => chapterRect;
  chapters['feature-dzikir'].querySelector = selector => {
    if (selector === '.shot-stage') return { dataset: { motion: 'count' } };
    if (selector === '.shot-count[data-frames]') return countBook;
    if (selector === '.shot-duo[data-frames]') return null;
    if (selector === '.shot-turn[data-frames]') return null;
    if (selector === '.shot-check[data-frames]') return null;
    return null;
  };
  chapters['feature-dzikir']._countBook = countBook;
  const turnBook = {
    dataset: { frames: '162' },
    querySelectorAll: () => [],
  };
  chapters['feature-qibla'].getBoundingClientRect = () => chapterRect;
  chapters['feature-qibla'].querySelector = selector => {
    if (selector === '.shot-stage') return { dataset: { motion: 'turn' } };
    if (selector === '.shot-turn[data-frames]') return turnBook;
    if (selector === '.shot-duo[data-frames]') return null;
    if (selector === '.shot-count[data-frames]') return null;
    if (selector === '.shot-check[data-frames]') return null;
    return null;
  };
  chapters['feature-qibla']._turnBook = turnBook;
  const checkBook = {
    dataset: { frames: '11' },
    querySelectorAll: () => [],
  };
  chapters['feature-fasting'].getBoundingClientRect = () => chapterRect;
  chapters['feature-fasting'].querySelector = selector => {
    if (selector === '.shot-stage') return { dataset: { motion: 'check' } };
    if (selector === '.shot-check[data-frames]') return checkBook;
    if (selector === '.shot-duo[data-frames]') return null;
    if (selector === '.shot-count[data-frames]') return null;
    if (selector === '.shot-turn[data-frames]') return null;
    return null;
  };
  chapters['feature-fasting']._checkBook = checkBook;
  const summary = { focused: false, focus() { this.focused = true; } };
  const language = { open: true, contains: target => target === summary, querySelector: () => summary };
  const document = {
    readyState: 'complete',
    querySelectorAll(selector) {
      if (selector.startsWith('.hero-copy')) return [heroCopy];
      if (selector.startsWith('.top-nav')) return links;
      if (selector.startsWith('.feature-links')) return chapterLinks;
      if (selector === '.feature') {
        return home
          ? [
            featureChapter,
            chapters['feature-dzikir'],
            chapters['feature-qibla'],
            chapters['feature-fasting'],
          ]
          : [];
      }
      return [feature];
    },
    querySelector(selector) {
      if (selector === '.top-home') return home ? header : null;
      if (selector === '.features') return home ? features : null;
      if (selector === '.hero') return home ? hero : null;
      if (selector === '.lang') return language;
      return null;
    },
    getElementById: id => ({ features: feature, download, ...chapters })[id],
    addEventListener: (name, fn) => { events[name] = fn; },
  };
  class Observer {
    constructor(callback) { this.callback = callback; this.targets = new Set(); observersCreated.push(this); }
    observe(target) { this.targets.add(target); }
    unobserve(target) { this.targets.delete(target); }
  }
  const scrolls = [];
  const window = {
    matchMedia: query => query.includes('min-width') ? desktopQuery : motion,
    location: { hash },
    history: { pushState(_state, _title, url) { window.location.hash = String(url); } },
    scrollY,
    innerHeight: 800,
    scrollTo(options) { scrolls.push(options); if (options?.top != null) window.scrollY = options.top; },
    addEventListener: (name, fn) => {
      const key = 'window-' + name;
      (events[key + ':all'] ??= []).push(fn);
      events[key] = (...args) => {
        for (const listener of events[key + ':all']) listener(...args);
      };
    },
    requestAnimationFrame: fn => { raf.push(fn); return raf.length; },
  };
  const CSS = {
    supports: (property, value) => viewTimeline && property === 'animation-timeline' && value === 'view()',
  };
  if (observers) window.IntersectionObserver = Observer;
  runInNewContext(source, { window, document, IntersectionObserver: Observer, CSS, requestAnimationFrame: window.requestAnimationFrame });
  function flushRaf() {
    while (raf.length) raf.shift()();
  }
  return {
    events, window, header, motion, desktopQuery, mediaListeners, animations, observersCreated,
    hero, heroCopy, feature, download, links, chapterLinks, chapters, featureChapter, features,
    menuScrolls, language, summary, flushRaf, chapterRect, heroRect, scrolls,
  };
}

test('reduced motion skips entrances and scroll animations', () => {
  const s = setup({ reduced: true });
  s.observersCreated[0].callback([{ target: s.feature, isIntersecting: true }]);
  assert.equal(s.animations.length, 0);
  assert.equal(s.observersCreated[0].targets.size, 0);
});

test('reveals once and cancels running motion when the preference changes', () => {
  const s = setup();
  assert.equal(s.animations.length, 1);
  const observer = s.observersCreated[0];
  observer.callback([{ target: s.feature, isIntersecting: false }]);
  assert.equal(s.animations.length, 1);
  observer.callback([{ target: s.feature, isIntersecting: true }]);
  assert.equal(s.animations.length, 2);
  assert.equal(observer.targets.has(s.feature), false);
  s.motion.matches = true;
  for (const fn of s.mediaListeners.motion) fn();
  assert.ok(s.animations.every(a => a.cancelled));
});

test('section navigation follows visibility and clears stale selection', () => {
  const s = setup();
  const observer = s.observersCreated[1];
  observer.callback([{ target: s.feature, isIntersecting: true }]);
  assert.equal(s.links[0].attributes['aria-current'], 'location');
  observer.callback([{ target: s.feature, isIntersecting: false }, { target: s.download, isIntersecting: true }]);
  assert.equal(s.links[0].attributes['aria-current'], undefined);
  assert.equal(s.links[1].attributes['aria-current'], 'location');
  observer.callback([{ target: s.download, isIntersecting: false }]);
  assert.equal(s.links[1].attributes['aria-current'], undefined);
});

test('language menu dismisses outside or with Escape and restores keyboard focus', () => {
  const s = setup();
  s.events.click({ target: s.summary });
  assert.equal(s.language.open, true);
  s.events.click({ target: {} });
  assert.equal(s.language.open, false);
  s.language.open = true;
  s.events.keydown({ key: 'Escape' });
  assert.equal(s.language.open, false);
  assert.equal(s.summary.focused, true);
});

test('older browsers and deep links retain navigation without entrance motion', () => {
  const s = setup({ observers: false, hash: '#download' });
  assert.equal(s.animations.length, 0);
  assert.equal(s.observersCreated.length, 0);
  s.events.keydown({ key: 'Escape' });
  assert.equal(s.language.open, false);
});


test('chapter navigation tracks the visible app screen independently of main navigation', () => {
  const s = setup();
  s.observersCreated[1].callback([{ target: s.feature, isIntersecting: true }]);
  const observer = s.observersCreated[2];
  const quran = s.chapters['feature-quran'];
  const dzikir = s.chapters['feature-dzikir'];
  assert.equal(observer.targets.size, 3);
  observer.callback([{ target: quran, isIntersecting: true }]);
  assert.equal(s.chapterLinks[0].attributes['aria-current'], 'location');
  observer.callback([{ target: quran, isIntersecting: false }, { target: dzikir, isIntersecting: true }]);
  assert.equal(s.chapterLinks[0].attributes['aria-current'], undefined);
  assert.equal(s.chapterLinks[1].attributes['aria-current'], 'location');
  assert.equal(s.links[0].attributes['aria-current'], 'location');
  observer.callback([{ target: dzikir, isIntersecting: false }]);
  assert.equal(s.chapterLinks[1].attributes['aria-current'], undefined);
});

test('feature pills pin sticky chapters flush to the viewport on desktop', () => {
  const s = setup({ desktop: true, scrollY: 200 });
  s.featureChapter.getBoundingClientRect = () => ({ top: 400, left: 0, right: 0, bottom: 0, width: 0, height: 0 });
  const prevented = { prevented: false, preventDefault() { this.prevented = true; } };
  s.events['el-feature-quran-click:all'][0](prevented);
  assert.equal(prevented.prevented, true);
  assert.equal(s.scrolls.at(-1).top, 600);
  assert.equal(s.window.location.hash, '#feature-quran');
});

test('feature pills clear header chrome when chapters are stacked on mobile', () => {
  const s = setup({ desktop: false, scrollY: 50 });
  s.featureChapter.getBoundingClientRect = () => ({ top: 400, left: 0, right: 0, bottom: 0, width: 0, height: 0 });
  const prevented = { prevented: false, preventDefault() { this.prevented = true; } };
  s.events['el-feature-quran-click:all'][0](prevented);
  assert.equal(s.scrolls.at(-1).top, 314);
});

test('home navigation appears after scrolling and hides again at the top', () => {
  const s = setup();
  assert.equal(s.header.inert, true);
  assert.equal(s.header.classes.has('is-at-top'), true);
  s.window.scrollY = 80;
  s.events['window-scroll']();
  assert.equal(s.header.inert, false);
  assert.equal(s.header.classes.has('is-at-top'), false);
  s.window.scrollY = 0;
  s.events['window-scroll']();
  assert.equal(s.header.inert, true);
});

test('restored scroll positions show the header and inner pages retain regular navigation', () => {
  assert.equal(setup({ scrollY: 500 }).header.inert, false);
  assert.equal(setup({ home: false }).events['window-scroll'], undefined);
});


test('active clipped chapters scroll only the menu, in both text directions', () => {
  for (const [left, right] of [[300, 550], [-180, 70]]) {
    const s = setup();
    s.chapterLinks[1].rect = { left, right, width: right - left };
    const observer = s.observersCreated[2];
    const entry = { target: s.chapters['feature-dzikir'], isIntersecting: true };
    observer.callback([entry]);
    assert.equal(s.menuScrolls.length, 1);
    assert.equal(s.menuScrolls[0].left, left - 20 - (350 - (right - left)) / 2);
    assert.equal(s.menuScrolls[0].behavior, 'smooth');
    assert.equal(s.menuScrolls[0].top, undefined);
    observer.callback([entry]);
    assert.equal(s.menuScrolls.length, 1);
  }
});

test('visible tabs stay put and reduced motion scrolls clipped tabs immediately', () => {
  const s = setup({ reduced: true });
  const observer = s.observersCreated[2];
  observer.callback([{ target: s.chapters['feature-quran'], isIntersecting: true }]);
  assert.equal(s.menuScrolls.length, 0);
  s.chapterLinks[1].rect = { left: 300, right: 550, width: 250 };
  observer.callback([
    { target: s.chapters['feature-quran'], isIntersecting: false },
    { target: s.chapters['feature-dzikir'], isIntersecting: true },
  ]);
  assert.equal(s.menuScrolls[0].behavior, 'instant');
});

test('desktop without view timelines scrubs chapter progress from scroll', () => {
  const s = setup({ desktop: true, viewTimeline: false, chapterRect: { top: -400, height: 1600 } });
  assert.equal(s.features.classes.has('js-chapter-scrub'), true);
  assert.equal(s.featureChapter.style.props['--chapter-progress'], '0.5000');
  assert.equal(s.featureChapter.style.props['--chapter-copy-opacity'], '1.0000');
  assert.equal(s.featureChapter.style.props['--chapter-shot-scale'], '1.0200');
  s.chapterRect.top = 0;
  s.events['window-scroll']();
  s.flushRaf();
  assert.equal(s.featureChapter.style.props['--chapter-progress'], '0.0000');
  assert.equal(s.featureChapter.style.props['--chapter-copy-y'], '20.00px');
});

test('view timelines still scrub quran flip while skipping copy fallback vars', () => {
  const s = setup({ desktop: true, viewTimeline: true, chapterRect: { top: -400, height: 1600 } });
  assert.equal(s.features.classes.has('js-chapter-scrub'), false);
  assert.equal(s.featureChapter.style.props['--chapter-progress'], '0.5000');
  assert.equal(s.featureChapter.style.props['--chapter-copy-opacity'], undefined);
  // Mid-chapter progress maps into an interior flip frame index.
  assert.match(s.featureChapter.querySelector('.shot-duo[data-frames]').dataset.activeFrame, /^\d+$/);
  assert.notEqual(s.featureChapter.querySelector('.shot-duo[data-frames]').dataset.activeFrame, '0');
  s.chapterRect.top = 0;
  s.events['window-scroll']();
  s.flushRaf();
  assert.equal(s.featureChapter.querySelector('.shot-duo[data-frames]').dataset.activeFrame, '0');
});

test('view timelines scrub dzikir counter frames while skipping copy fallback vars', () => {
  const s = setup({ desktop: true, viewTimeline: true, chapterRect: { top: -400, height: 1600 } });
  const book = s.chapters['feature-dzikir']._countBook;
  assert.match(book.dataset.activeFrame, /^\d+$/);
  assert.notEqual(book.dataset.activeFrame, '0');
  s.chapterRect.top = 0;
  s.events['window-scroll']();
  s.flushRaf();
  assert.equal(book.dataset.activeFrame, '0');
});

test('view timelines scrub qibla turn frames while skipping copy fallback vars', () => {
  const s = setup({ desktop: true, viewTimeline: true, chapterRect: { top: -400, height: 1600 } });
  const book = s.chapters['feature-qibla']._turnBook;
  assert.match(book.dataset.activeFrame, /^\d+$/);
  assert.notEqual(book.dataset.activeFrame, '0');
  s.chapterRect.top = 0;
  s.events['window-scroll']();
  s.flushRaf();
  assert.equal(book.dataset.activeFrame, '0');
});

test('view timelines scrub fasting check frames while skipping copy fallback vars', () => {
  const s = setup({ desktop: true, viewTimeline: true, chapterRect: { top: -400, height: 1600 } });
  const book = s.chapters['feature-fasting']._checkBook;
  assert.match(book.dataset.activeFrame, /^\d+$/);
  assert.notEqual(book.dataset.activeFrame, '0');
  s.chapterRect.top = 0;
  s.events['window-scroll']();
  s.flushRaf();
  assert.equal(book.dataset.activeFrame, '0');
});

test('reduced motion leaves chapter scrub variables alone', () => {
  const reduced = setup({ desktop: true, viewTimeline: false, reduced: true });
  assert.equal(reduced.features.classes.has('js-chapter-scrub'), false);
  assert.deepEqual(reduced.featureChapter.style.props, {});
});

test('desktop without view timelines scrubs hero exit from scroll', () => {
  const s = setup({
    desktop: true,
    viewTimeline: false,
    heroRect: { top: -400, height: 800 },
  });
  assert.equal(s.hero.classes.has('js-hero-exit'), true);
  assert.equal(s.hero.style.props['--hero-exit'], '0.5000');
  s.heroRect.top = 0;
  s.events['window-scroll']();
  s.flushRaf();
  assert.equal(s.hero.style.props['--hero-exit'], '0.0000');
});

test('view timelines and reduced motion skip hero exit fallback vars', () => {
  const withTimeline = setup({
    desktop: true,
    viewTimeline: true,
    heroRect: { top: -400, height: 800 },
  });
  assert.equal(withTimeline.hero.classes.has('js-hero-exit'), false);
  assert.deepEqual(withTimeline.hero.style.props, {});

  const reduced = setup({
    desktop: true,
    viewTimeline: false,
    reduced: true,
    heroRect: { top: -400, height: 800 },
  });
  assert.equal(reduced.hero.classes.has('js-hero-exit'), false);
  assert.deepEqual(reduced.hero.style.props, {});
});
