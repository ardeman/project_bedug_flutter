"""Generated page contracts; run from the repository root with unittest."""
import importlib.util
import json
import tempfile
import unittest
from html.parser import HTMLParser
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("bedug_site", ROOT / "site/build.py")
BUILD = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(BUILD)


class Page(HTMLParser):
    def __init__(self, source):
        super().__init__()
        self.elements = []
        self.feed(source)

    def handle_starttag(self, tag, attrs):
        self.elements.append((tag, dict(attrs)))


class LandingPageTest(unittest.TestCase):
    def setUp(self):
        self.site = BUILD.Site()
        self.site.css_name = "style.test.css"

    def test_prayer_icons_use_bedtime_for_fajr_and_sunset_for_maghrib(self):
        self.assertEqual(BUILD.PRAYER_ICONS["fajr"], "bedtime_outlined")
        self.assertEqual(BUILD.PRAYER_ICONS["maghrib"], "wb_twilight")

    def test_phone_preview_uses_app_material_icons(self):
        expected = {
            "bedtime_outlined", "wb_sunny_outlined", "wb_cloudy_outlined",
            "wb_twilight", "dark_mode_outlined", "access_time_filled",
            "mosque_outlined", "menu_book_outlined", "settings_outlined",
            "location_on_outlined", "refresh", "timer_outlined",
        }
        app_sources = "\n".join(
            (ROOT / path).read_text() for path in (
                "lib/features/prayer_times/prayer_times_screen.dart",
                "lib/home/home_screen.dart",
            )
        )
        for name in expected:
            self.assertIn("Icons." + name, app_sources)
            self.assertTrue(BUILD.MATERIAL_ICONS[name].startswith("M"))
        for locale in self.site.locales:
            page = Page(self.site.home(locale))
            glyphs = [attrs for tag, attrs in page.elements
                      if tag == "svg" and "data-material-icon" in attrs]
            self.assertEqual({item["data-material-icon"] for item in glyphs}, expected)
            self.assertEqual(len(glyphs), len(expected))
            self.assertTrue(all(item["fill"] == "currentColor" for item in glyphs))

    def test_templates_substitute_once_and_reject_missing_values(self):
        with tempfile.TemporaryDirectory() as directory:
            templates = Path(directory)
            (templates / "example.html").write_text(
                '<p title="${label}">${body}</p>', encoding="utf-8"
            )
            with patch.object(BUILD, "TEMPLATES", templates):
                self.assertEqual(
                    BUILD.render_template(
                        "example.html", label=BUILD.attr('A "quote"'),
                        body="<strong>${label} — العربية</strong>",
                    ),
                    '<p title="A &quot;quote&quot;">'
                    '<strong>${label} — العربية</strong></p>',
                )
                with self.assertRaises(KeyError):
                    BUILD.render_template("example.html", label="missing body")

    def test_inner_page_templates_render_for_every_locale(self):
        for locale in self.site.locales:
            for name in ("privacy", "terms", "changelog"):
                with self.subTest(locale=locale, page=name):
                    source = getattr(self.site, name)(locale)
                    page = Page(source)
                    self.assertIn(self.site.strings[locale][name]["title"], source)
                    self.assertEqual(sum(tag == "h1" for tag, _ in page.elements), 1)
                    self.assertNotIn("${", source)
                    self.assertTrue(source.endswith("</html>\n"))
        missing = self.site.not_found()
        for locale in self.site.locales:
            self.assertIn(self.site.strings[locale]["not_found"]["title"], missing)
        self.assertNotIn("${", missing)

    def test_changelog_plain_text_stays_escaped_in_templates(self):
        change = self.site.releases[0]["changes"][0]
        change["text"]["en"] = '<script>alert("test")</script> & text'
        source = self.site.changelog("en")
        self.assertIn('&lt;script&gt;alert("test")&lt;/script&gt; &amp; text', source)
        self.assertNotIn('<script>alert("test")</script>', source)

    def test_every_language_has_matching_keys(self):
        def keys(value, prefix=""):
            result = set()
            if isinstance(value, dict):
                for key, child in value.items():
                    result.add(prefix + key)
                    result.update(keys(child, prefix + key + "."))
            return result
        expected = keys(self.site.strings["en"])
        for locale, strings in self.site.strings.items():
            self.assertEqual(keys(strings), expected, locale)

    def test_localized_pages_work_without_scripts(self):
        for locale in self.site.locales:
            with self.subTest(locale=locale):
                source = self.site.home(locale)
                page = Page(source)
                ids = [a["id"] for _, a in page.elements if "id" in a]
                self.assertEqual(len(ids), len(set(ids)))
                for tag, attrs in page.elements:
                    if tag == "a" and attrs.get("href", "").startswith("#"):
                        self.assertIn(attrs["href"][1:], ids)
                    self.assertNotIn("style", attrs)
                    self.assertFalse(any(key.startswith("on") for key in attrs))
                    if "shot" in attrs.get("class", "").split():
                        # Decorative flip frames stay empty + aria-hidden;
                        # the active frame carries the alt text.
                        if attrs.get("aria-hidden") != "true":
                            self.assertTrue(attrs["alt"])
                        self.assertTrue((BUILD.SITE / "static" / attrs["src"].removeprefix("/assets/")).is_file())
                self.assertIn(self.site.strings[locale]["hero"]["eyebrow"], source)
                html = next(a for tag, a in page.elements if tag == "html")
                self.assertEqual(html["dir"], "rtl" if locale == "ar" else "ltr")
                self.assertEqual(sum(tag == "h1" for tag, _ in page.elements), 1)
                self.assertEqual(sum(tag == "script" for tag, _ in page.elements), 1)

    def test_social_previews_use_the_landscape_open_graph_card(self):
        card = BUILD.SITE / "static" / "og.png"
        header = card.read_bytes()
        self.assertEqual(header[:8], b"\x89PNG\r\n\x1a\n")
        width = int.from_bytes(header[16:20], "big")
        height = int.from_bytes(header[20:24], "big")
        self.assertEqual((width, height), (1200, 630))
        for locale in self.site.locales:
            for render in (self.site.home, self.site.privacy, self.site.terms, self.site.changelog):
                with self.subTest(locale=locale, page=render.__name__):
                    source = render(locale)
                    page = Page(source)
                    metas = {
                        attrs.get("property") or attrs.get("name"): attrs.get("content")
                        for tag, attrs in page.elements
                        if tag == "meta"
                    }
                    image = f"{self.site.config['site_url']}/assets/og.png"
                    self.assertEqual(metas["og:image"], image)
                    self.assertEqual(metas["og:image:width"], "1200")
                    self.assertEqual(metas["og:image:height"], "630")
                    self.assertEqual(metas["twitter:card"], "summary_large_image")
                    self.assertEqual(metas["twitter:image"], image)
                    self.assertNotIn("/assets/icon.png", metas["og:image"])

    def test_hero_shows_the_existing_app_icon_before_the_headline(self):
        for locale in self.site.locales:
            with self.subTest(locale=locale):
                source = self.site.home(locale)
                hero = source.split('<div class="hero-copy">', 1)[1].split('<h1>', 1)[0]
                icons = [attrs for tag, attrs in Page(hero).elements
                         if tag == 'img' and attrs.get('class') == 'hero-icon']
                self.assertEqual(len(icons), 1)
                self.assertEqual(icons[0]['src'], '/assets/icon.svg')
                self.assertEqual(icons[0]['alt'], 'Bedug')

    def test_feature_menu_has_an_accessible_link_to_every_chapter(self):
        for locale in self.site.locales:
            with self.subTest(locale=locale):
                source = self.site.home(locale)
                menu = source.split('<nav class="feature-links"', 1)[1].split('</nav>', 1)[0]
                page = Page('<nav' + menu + '</nav>')
                nav = next(attrs for tag, attrs in page.elements if tag == 'nav')
                self.assertEqual(nav['aria-label'], self.site.strings[locale]['nav']['features'])
                targets = [attrs['href'] for tag, attrs in page.elements if tag == 'a']
                self.assertEqual(targets, [
                    '#feature-' + feature['screen']
                    for feature in self.site.strings[locale]['features']['showcase']
                ])

    def test_feature_chapters_use_sticky_stage_markup(self):
        motions = {
            'quran': 'flip',
            'dzikir': 'count',
            'qibla': 'turn',
            'fasting': 'check',
            'car': 'still',
        }
        for locale in self.site.locales:
            with self.subTest(locale=locale):
                source = self.site.home(locale)
                self.assertIn('class="features-chapters"', source)
                for feature in self.site.strings[locale]['features']['showcase']:
                    chapter = source.split(f'id="feature-{feature["screen"]}"', 1)[1]
                    stage = chapter.split('<div class="feature-stage">', 1)[1].split('</article>', 1)[0]
                    motion = motions[feature['screen']]
                    self.assertIn('class="feature-copy"', stage)
                    self.assertIn(f'data-motion="{motion}"', stage)
                    self.assertIn('class="shot-float"', stage)
                    if motion == 'flip':
                        self.assertIn('class="shot-book shot-duo"', stage)
                        self.assertIn('class="shot-flip-stack shot-pad"', stage)
                        self.assertIn('class="shot-flip-stack shot-phone"', stage)
                        self.assertNotIn('class="device device-', stage)
                        self.assertIn('data-frames="81"', stage)
                        self.assertIn('/assets/screens/quran-flip-0', stage)
                        self.assertIn('/assets/screens/quran-ipad-flip-0', stage)
                        self.assertIn('/assets/screens/quran-flip-80', stage)
                        self.assertNotIn('class="shot-leaf"', stage)
                    elif feature['screen'] == 'dzikir':
                        self.assertIn('class="shot-book shot-framed shot-count"', stage)
                        self.assertIn('data-frames="4"', stage)
                        self.assertIn('/assets/screens/dzikir-count-0', stage)
                        self.assertIn('/assets/screens/dzikir-count-3', stage)
                        self.assertIn('width="420"', stage)
                        self.assertIn('height="859"', stage)
                        self.assertNotIn('class="shot-duo"', stage)
                        self.assertNotIn('class="shot-leaf"', stage)
                    elif feature['screen'] == 'qibla':
                        self.assertIn('class="shot-book shot-framed shot-turn"', stage)
                        self.assertIn('data-frames="162"', stage)
                        self.assertIn('/assets/screens/qibla-turn-0', stage)
                        self.assertIn('/assets/screens/qibla-turn-161', stage)
                        self.assertIn('width="420"', stage)
                        self.assertIn('height="859"', stage)
                        self.assertNotIn('class="shot-duo"', stage)
                        self.assertNotIn('class="shot-leaf"', stage)
                    elif feature['screen'] == 'fasting':
                        self.assertIn('class="shot-book shot-framed shot-check"', stage)
                        self.assertIn('data-frames="11"', stage)
                        self.assertIn('/assets/screens/fasting-check-0', stage)
                        self.assertIn('/assets/screens/fasting-check-10', stage)
                        self.assertIn('width="420"', stage)
                        self.assertIn('height="859"', stage)
                        self.assertNotIn('class="shot-duo"', stage)
                        self.assertNotIn('class="shot-leaf"', stage)
                    elif feature['screen'] == 'car':
                        self.assertIn('class="shot-book shot-car"', stage)
                        self.assertIn('class="car-display"', stage)
                        self.assertIn('car-display-prayer', stage)
                        self.assertNotIn('/assets/screens/car', stage)
                        self.assertNotIn('class="shot-duo"', stage)
                        self.assertNotIn('class="shot-framed"', stage)
                    else:
                        self.assertIn(f'/assets/screens/{feature["screen"]}', stage)
                        self.assertIn('class="shot-book"', stage)
                        self.assertNotIn('class="shot-duo"', stage)
                        self.assertNotIn('class="shot-framed"', stage)
                        self.assertNotIn('class="shot-leaf"', stage)

    def test_language_selector_is_in_footer_on_every_page(self):
        for locale in self.site.locales:
            for render in (self.site.home, self.site.privacy, self.site.terms, self.site.changelog):
                with self.subTest(locale=locale, page=render.__name__):
                    source = render(locale)
                    header = source.split('<header', 1)[1].split('</header>', 1)[0]
                    footer = source.split('<footer', 1)[1].split('</footer>', 1)[0]
                    brand = next(attrs for tag, attrs in Page('<header' + header).elements
                                 if tag == 'a' and attrs.get('class') == 'brand')
                    self.assertEqual(brand['aria-label'], 'Bedug')
                    self.assertNotIn('class="lang"', header)
                    self.assertEqual(footer.count('class="lang"'), 1)
                    footer_elements = Page(footer).elements
                    github = next(attrs for tag, attrs in footer_elements
                                  if attrs.get('class') == 'foot-github')
                    self.assertEqual(github['aria-label'], 'GitHub')
                    self.assertEqual(github['href'], self.site.config['links']['repo'])
                    self.assertNotIn(self.site.config['links']['issues'],
                                     [attrs.get('href') for tag, attrs in footer_elements])
                    summary = next(attrs for tag, attrs in footer_elements if tag == 'summary')
                    self.assertEqual(summary['aria-label'], self.site.strings[locale]['language'])
                    menu = footer.split('<details class="lang">', 1)[1].split('</details>', 1)[0]
                    links = [attrs for tag, attrs in Page(menu).elements if tag == 'a']
                    self.assertEqual({a['hreflang'] for a in links}, set(self.site.locales))
                    for link in links:
                        self.assertEqual(link['href'], self.site.url(link['hreflang'], render.__name__))

    def test_infaq_section_links_dahlunas_first(self):
        shop = self.site.config['links']['dahlunas']
        for locale in self.site.locales:
            with self.subTest(locale=locale):
                source = self.site.home(locale)
                section = source.split('id="infaq"', 1)[1].split('</section>', 1)[0]
                self.assertIn(shop, section)
                self.assertIn(self.site.strings[locale]['infaq']['via']['dahlunas'], section)
                self.assertNotIn(self.site.strings[locale]['infaq']['links_soon'], section)

    def test_play_badge_opens_closed_testing_steps(self):
        play = next(st for st in self.site.config["stores"] if st["id"] == "play")
        for locale in self.site.locales:
            with self.subTest(locale=locale):
                source = self.site.home(locale)
                self.assertIn('class="store-badge" type="button" popovertarget="play-testing"', source)
                self.assertIn('id="play-testing" popover', source)
                self.assertIn(f'href="{play["tester_group"]}"', source)
                self.assertIn(f'href="{play["url"]}"', source)

    def test_public_play_badge_links_to_listing(self):
        play = next(st for st in self.site.config["stores"] if st["id"] == "play")
        group = play.pop("tester_group")
        try:
            source = self.site.home("en")
        finally:
            play["tester_group"] = group
        self.assertIn(f'class="store-badge" href="{play["url"]}"', source)
        self.assertNotIn("play-testing", source)

    def test_unreleased_notes_keep_all_languages(self):
        latest = json.loads(BUILD.CHANGELOG.read_text())["releases"][0]
        self.assertIsNone(latest["date"])
        for change in latest["changes"]:
            self.assertEqual(set(change["text"]), set(self.site.locales))


if __name__ == "__main__":
    unittest.main()
