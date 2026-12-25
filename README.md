# Bedug

A cross-platform Muslim prayer times app with a Hijri calendar, in Indonesian, English, Arabic and Malay.

- **Prayer times** from Kemenag RI by default, or one of several global calculation methods, with a live countdown to the next prayer and adhan notifications. Each time can move by up to 30 minutes to match a local timetable.
- **Hijri calendar** view, following Umm al-Qura, MABIMS (Kemenag), KHGT or Diyanet, and adjustable to local announcements.
- **Location** from GPS (auto detect) or a city picked in Settings.
- **Adaptive design:** Liquid Glass on iOS and macOS, Material 3 Expressive on Android and other Linux desktops (Adwaita/Breeze on GNOME/KDE), a Fluent-style layout on Windows.

## Features

- A skippable first-launch tour spotlights individual controls with a small explanation beside each, scrolling them into view and skipping unavailable features; replay it from **Settings → App tour**. Permission prompts wait until the tour ends and require acknowledging an explanation. On Apple, the location explanation always continues to the system prompt (Guideline 5.1.1(iv)); “Not now” still defers notifications, and on Android it can defer location. Retry location or enable notifications in Settings later.

- Live next-prayer countdown and adhan notifications.
- Location source:
  - Auto detect from device GPS, or
  - Manual city selection from Settings (required when auto detect is off).
- GPS prayer times appear before reverse geocoding finishes. The header initially shows the nearest supported city, then updates the address in the background; after a three-second lookup timeout it keeps the city, never raw coordinates.
- GPS timeouts are handled gracefully: high-accuracy settings on Android, a recent last-known position as fallback, and no raw exception text shown to users.
- In-app theme switching (System / Light / Dark) updates every card, bar and glass overlay at once.
- Calculation method picker: a native Cupertino sheet on iOS/macOS, an Expressive sheet on Material platforms, and a liquid-glass sheet on other desktop paths.
- Android prayer header: the location shares a row with the calculation-method and refresh buttons; the prayer label, name and countdown align to the start edge below it, mirroring for Arabic.
- Apple-specific polish:
  - Liquid Glass from `liquid_glass_easy`: a refracting tab bar with a draggable pill, glass app bar buttons and countdown, and lite glass prayer cards.
  - Prayer header that collapses into a compact bar, keeps the countdown visible and adapts to the Dynamic Island in portrait and to camera cutouts in landscape.
  - Half-folded iPhone Duo: the prayer summary stays above a reported horizontal fold; the schedule and refresh control scroll independently below it, with the fold kept clear.
  - macOS window with a hidden, transparent title bar, rounded corners and inset traffic-light buttons. Tabs can be selected by dragging across the nav bar.
  - A layered Icon Composer app icon, so iOS and macOS render it in Liquid Glass and in the Default, Dark, Clear and Tinted icon modes.

The Material screens use [Material 3 Expressive](https://m3.material.io/get-started) components from `material_3_expressive`: spring-driven buttons, icon buttons, switches and navigation, morphing loading indicators, tonal cards, grouped lists, segmented choices, dropdowns, search and calculation-method sheets. `material_ui` and `cupertino_ui` provide the underlying Flutter design libraries. Apple keeps Liquid Glass and native Cupertino sheets; GNOME/KDE keep their desktop palettes and Windows keeps its Fluent layout.

## Supported platforms

| Platform | Design system | Status |
| --- | --- | --- |
| iOS 26+ | Liquid Glass | ✅ Store target (iPhone and iPad) |
| Android | Material 3 Expressive | ✅ Store target (Play) |
| macOS 26+ | Liquid Glass (System Settings–style sidebar) | ✅ Mac App Store (universal purchase with iOS; cannot remove the platform alone) |
| Windows | Fluent Design (sidebar) | ✅ GitHub releases |
| Linux | Adwaita on GNOME, Breeze on KDE; Material 3 Expressive elsewhere (sidebar) | ✅ GitHub releases |

See the [roadmap](#roadmap) for the Linux chrome plan.

## Getting started

Prerequisites: the [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.47.8+, which has the fix for the eMudhra certificate advisory) on the stable channel, plus the toolchain for the platform you target: Xcode 26+ for iOS/macOS (deployment targets are 26.0), Android Studio for Android, and on Linux the GStreamer development packages that `audioplayers` builds against (`sudo apt install libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev`). Run `flutter doctor` to check.

```sh
flutter pub get
flutter gen-l10n
./scripts/install_git_hooks.sh
flutter run -d macos   # or: iphone, android, windows, linux
```

Separate projects (the promo media project) are found through `external-projects.json`: copy `external-projects.example.json` to it and point each section's `folder`, `readme` and `rules` at your checkouts. Like `.env`, the copy is not committed. Promo videos and the bundled notification sounds are made in the promo media project (`video_marketing`); no promo scripts or generated media source files go in this repository.

iOS and macOS builds use CocoaPods only: Swift Package Manager is turned off in `pubspec.yaml`. It was turned off for `cupertino_native`, which has since been removed; turning SPM back on is a separate change. Warnings from plugin code are silenced in `ios/Podfile` and `macos/Podfile`. Flutter still prints a "plugins do not support Swift Package Manager" notice on every Apple build; it's expected and harmless.

Today's live Hijri label advances at Maghrib calculated for the prayer location and shows an "After Maghrib" note until midnight. At midnight the Gregorian date catches up without advancing the Hijri label again. Prayer schedules and browsed calendar dates retain their Gregorian-day mapping. Without a prayer location/schedule, the label falls back to the standard calendar conversion. The Hijri date setting (below) moves every Hijri date the app shows.

### iOS launch testing

Open `ios/Runner.xcworkspace` in Xcode and choose **Runner** for Debug builds with breakpoints. Choose **Bedug Profile** to test launch speed and widgets on a physical iPhone: its Run action uses Profile with the debugger detached. The schemes share the same app and widget targets; Archive uses Release in both.

### Home screen widgets

On iOS and Android, open Bedug once to load a location, then add **Bedug** from the system widget gallery. Widgets show the next obligatory prayer, time, city and a live countdown. All widget sizes include a circular countdown. Small widgets keep the dial beside the prayer name and time, with a full-width digital countdown below. Medium iOS widgets also show a strip of the four prayers after the featured next prayer. Large iOS widgets pair a bigger countdown dial with the following four prayer rows distributed across the remaining height. Upcoming schedule entries include their prayer icons. The featured next prayer appears only above the schedule. The location line shows the city without administrative prefixes or region/country suffixes. On Android, resize to at least 350 dp wide and 180 dp tall for the four-prayer strip. The iOS ring and digital countdown update live; Android’s digital countdown ticks live while its dial refreshes with the widget (normally every 30 minutes, and at prayer transitions; the OS may delay updates). They follow the app language and theme. The widget caches seven days locally; open Bedug again to refresh or update your location after travel. Loading or location errors clear the cached times. Notification preferences do not affect widgets.

In **Settings → Widget Style**, preview small, medium/wide and large layouts, show or hide the analog dial, and show or hide the remaining four-prayer schedule. On iPhone and iPad, choose whether the headline shows the current prayer; individual widgets can override this in Edit Widget. Choices are saved automatically and refresh all home screen widgets. Large iPhone widgets switch to a centered countdown with a bigger dial when the prayer schedule is hidden. Previews use sample times; Apple previews keep representative WidgetKit proportions, system typography, the native background and evenly spaced schedule columns. Device sizes and system tinting can vary. Widget size is selected on the home screen.

On iPhone and iPad lock screens, add Bedug's **Next prayer** or **Today's prayers** widget while customizing the lock screen. Next prayer comes as a circular countdown ring with the prayer's time, a rectangle with the prayer, its time, a live countdown and the city without its "Kabupaten"/"Kota" prefix (the ring follows the analog dial setting), or an inline prayer and time above the clock. Today's prayers is a rectangular strip of the whole day: each prayer's sky symbol over its time, with a bar that is full once it has passed and fills live as the next one nears. The gallery titles and descriptions are localized in `ios/BedugPrayerWidget/Localizable.xcstrings`, because the gallery follows the device language rather than the app's. They share the home screen widgets' data and render in the system's lock screen tint. Android phones have no lock screen widgets, and macOS has none either.

The **Ramadan** widget counts down to imsak from Maghrib the evening before each fast, then to iftar, with the day of Ramadan and the times of imsak and Fajr or Maghrib; outside Ramadan it says when the next one begins. On iOS it comes in small and medium home screen sizes and as all three lock screen accessories (a ring with the time, a rectangle with a live countdown, and an inline line above the clock), as a separate WidgetKit kind (`ios/BedugPrayerWidget/BedugRamadanWidget.swift`); on Android it is a resizable home screen widget (`RamadanWidgetProvider.kt`) whose bar moves at each refresh. Both read the week of fasts in `prayer_widget`'s `ramadan` block (`buildRamadanWidgetData`) and ask to open Bedug once the week runs out.

For iOS signing, register the App Group `group.com.ardeman.bedug` with your Apple developer team and enable it for both `com.ardeman.bedug` (Runner) and `com.ardeman.bedug.PrayerWidget` (BedugPrayerWidget). Debug installs also need `com.ardeman.bedug.debug`, `com.ardeman.bedug.debug.PrayerWidget` and `group.com.ardeman.bedug.debug`. Entitlements and the embedded WidgetKit target are already configured. The widget version follows Flutter's build name and number. The extension needs no CocoaPods or Flutter engine.

Device checks before shipping: add/remove and resize widgets; check prayer transitions and expiry while the app is closed; change city, calculation method, language and theme; test Arabic, light/dark and iOS tinted/clear modes. On Android also check reboot, clock changes and Doze; transition alarms are inexact and can be delayed by the OS.

User screenshots on 2026-10-21 confirmed the small dial, medium and large five-prayer layouts, appearance screen and both display toggles in Indonesian with full-color rendering. Dark and tinted/clear rendering still need checks for the enhanced layouts; Arabic light-mode checks are recorded below. The revised large layout with the schedule hidden still needs a device visual check. The responsive Android layouts (tall narrow and large lists, picker preview) still need a device check at each size, in Arabic and light/dark.

On 2026-10-27, an iPhone screenshot showed a sideways home-screen widget. The dial now draws ticks directly instead of applying rotation transforms. Follow-up checks on the connected iPhone 17 (iOS 27.0.1, profile build, through iPhone Mirroring) confirmed upright small, medium and large widgets in Arabic, full-color light mode, with readable labels and a ticking countdown while Bedug was closed. A temporary widget was added, resized through all three sizes and removed. Apple previews also have an outline so their rounded edges remain visible against the page in light and dark mode.

Validation of the original layouts on 2026-10-21: on the connected iPhone 17 (iOS 27.0.1), the shared App Group cache contained ordered future prayer times, location, language and theme data. The user confirmed small and medium layouts with a ticking countdown and no clipped text, Arabic and dark theme, tinted/clear rendering, city and calculation-method updates, and a prayer transition with Bedug closed. Seven-day cache expiry remains unverified; addition, removal and resizing are covered by the follow-up above. Android device checks remain pending; no Android device was connected.

## Commands

| Task | Command |
| --- | --- |
| Install dependencies | `flutter pub get` |
| Generate localizations | `flutter gen-l10n` |
| Run (debug) | `flutter run -d <device>` |
| List devices | `flutter devices` |
| Format changed files | `dart format <files>` |
| Static analysis | `flutter analyze` |
| Tests | `flutter test` |
| Android notification restart regression tests | `cd android && ./gradlew :app:testDebugUnitTest --tests com.ardeman.bedug.NotificationBootReceiverTest` |
| Install Git hooks (once per clone) | `./scripts/install_git_hooks.sh` |
| Check the adhan calculation from the command line | `dart run bin/check_adhan.dart` |
| Regenerate the Android and Windows icons after editing `assets/branding/*.svg` (macOS) | `swift scripts/render_brand_icons.swift && dart run flutter_launcher_icons && swift scripts/render_debug_icons.swift` |
| Regenerate the Android notification icon after editing `assets/branding/icon_notification.svg` | `python3 scripts/generate_notification_icon.py` |
| Rebuild the Quran text and translations from tanzil.net | `python3 scripts/build_quran_content.py` |
| Fill the ayah of the day's text after editing its refs | `python3 scripts/build_daily_ayahs.py` |
| Bundle dua, dzikir and Asmaul Husna recitation audio | `python3 scripts/build_recitation_audio.py` |
| Edit the iOS and macOS icon (re-import any changed layer from `assets/branding/layers/`) | `open -a "Icon Composer" assets/branding/AppIcon.icon` |
| Confirm TestFlight / App Store identity | `./scripts/assert_store_identity.sh` |
| Release build | `flutter build <apk\|appbundle\|ipa\|macos\|windows\|linux>` |
| Check landing-page output and interactions | `python3 -m unittest discover -s test -p 'site_test.py' && node --test test/site_experience_test.mjs test/site_worker_test.mjs test/site_murattal_test.mjs test/site_mosques_test.mjs` |
| Build the landing page into `site/dist/` | `python3 site/build.py` |
| Preview the landing page (with the Worker, so the phone mock is live) | `python3 site/build.py && npx wrangler dev` |

**Checks**: run both before every commit. They must pass with no errors or warnings:

```sh
flutter analyze && flutter test
```

GitHub Actions runs them, with the format check, on every push to `master` and every pull request (`.github/workflows/checks.yml`); the landing page is built by Cloudflare (see "Website"). `desktop.yml` builds Android, macOS, Linux and Windows release apps when app code, platform files or dependencies change, and uploads downloadable artifacts. On a new version bump, its standalone run and the standalone Checks run are skipped because `release.yml` runs both once before publishing; `scripts/ci_release_gate.sh` keeps ordinary pushes and already-released versions on the normal CI path. The macOS job patches Flutter's windowing flag to work around an AOT crash (flutter/flutter#191575); all build jobs use 3.47.8, and the Android job pins Java 17. These builds pass `--dart-define=BEDUG_DISTRIBUTION=github`, which makes them check GitHub for updates and install them themselves (`lib/features/update/`); the Android one also passes `--android-project-arg=bedug.distribution=github`, which adds `android/app/src/github` (the install permission and file provider Play builds must not declare) and the application ID `com.ardeman.bedug.github`, so the APK sits beside the Play Store app. Debug and profile installs use `com.ardeman.bedug.debug` and show a DEBUG mark on the icon and in the app. The APK is signed with the Play upload key from the repository secrets `ANDROID_UPLOAD_KEYSTORE_BASE64`, `ANDROID_UPLOAD_STORE_PASSWORD`, `ANDROID_UPLOAD_KEY_ALIAS` and `ANDROID_UPLOAD_KEY_PASSWORD`, so each GitHub release installs over the last (without them, e.g. on forks, it is debug-signed); the macOS app is unsigned and uses `com.ardeman.bedug.github`. Store builds, built without the define, update through Play's in-app updates or open the App Store listing. `release.yml` publishes those builds as a GitHub pre-release (tag `v<version>`) when `version:` in `pubspec.yaml` changes on `master` and that tag has no release yet, after the checks pass; run it by hand with "latest" ticked for a full release. The release title and notes show the build number from `pubspec.yaml`. The release notes (English and Indonesian, with a table of which file to download) are written by `scripts/release_notes.py` from the matching release in `assets/changelog/changelog.json`. The store release notes come from the same file: `scripts/store_release_notes.py [version]` writes them (newest release by default) for the platforms each change reaches, and `--check`, run in CI, fails when they are out of date.

### Commit messages

Commit subjects use Conventional Commits: `type(scope)!: description`, with optional scope and `!` for breaking changes. Allowed types are `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore` and `revert`. For example: `fix(theme): apply app-theme brightness immediately`.

`./scripts/install_git_hooks.sh` sets `core.hooksPath=.githooks`, which runs:

- `pre-commit`: `flutter analyze` on staged `.dart` files (`scripts/analyze_staged_dart.sh`).
- `commit-msg`: Conventional Commit validation (`scripts/validate_commit_msg.sh`).

To check the latest subject by hand:

```sh
git log -1 --pretty=%s | grep -E '^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9._/-]+\))?!?: .+'
```

## Project layout

```text
lib/
  main.dart          Entry point
  app.dart           MaterialApp, locale
  home/              Main scaffold with the adaptive bottom nav
  core/
    constants/       AppColors, city catalog
    design/          Platform and Linux desktop detection, adaptive scaffold, liquid glass, SF Symbol names
    providers/       localeProvider, settingsProvider, systemAccentProvider
    theme/           buildAppTheme, BrandColors (accent from the theme), AppSpacing / AppRadii tokens
    services/        Prayer times, Kemenag method, minute adjustments, notifications
    utils/           Hijri helpers, MABIMS/KHGT/Diyanet calendars and sun/moon positions (Meeus), Qibla
    widgets/         Shared widgets (calculation method picker, recitation card)
  features/
    prayer_times/    Prayer times screen, day picker and Hijri month grid
    calendar/        Calendar tab (Hijri grid, day detail, events, fasting)
    worship/         Worship tab (hosts Qibla, dzikir, duas, wudu and prayer guides, and the Asmaul Husna)
    dzikir/          Dzikir collections and reader
    duas/            Daily duas by situation
    guides/          Wudu and prayer guides, with the four madhhabs compared
    asmaul_husna/    The 99 names of Allah
    zakat/           Zakat maal and fitrah calculator
    quran/           Quran tab: surah, juz and bookmark lists, and the reader
    recitation/      Bundled dua, dzikir and Asmaul Husna audio
    qibla/           Qibla compass card
    prayer/          Prayer card widget
    settings/        Settings screen
    changelog/       What's New (this version + updates) and the changelog model
  l10n/              ARB files (app_id.arb is the template)
  generated/l10n/    Generated localizations (do not edit)
bin/                 Command-line helper scripts
assets/branding/     App icon sources (SVG) and their 1024px renders
  AppIcon.icon/      Icon Composer icon for iOS and macOS
  layers/            Flat Icon Composer layers for the Apple icon
assets/fonts/        Bundled fonts (Plus Jakarta Sans, and Amiri Quran for the Quran text; both OFL)
assets/changelog/    Release notes in every language, shared by the app and the site
site/                Landing page (bedug.ardeman.com), see "Website" below
vendor/              Patched Liquid Glass runtime (see vendor/liquid_glass_easy/README.bedug.md)
scripts/             Git hook scripts, icon renderer, Quran and recitation builders
.githooks/           Versioned Git hooks
test/                Widget tests
android/ ios/ macos/ windows/ linux/
                     Platform runners
```

## Calculation methods

| Method | Region |
| --- | --- |
| Kemenag RI ⭐ | Indonesia (default) |
| Muslim World League | Global |
| ISNA | North America |
| Egyptian Authority | Egypt |
| Umm Al-Qura | Saudi Arabia |
| Karachi University | Pakistan |
| Kuwait | Kuwait |
| Qatar | Qatar |
| Singapore | Singapore |
| Turkey | Turkey |

## Localization

The app ships in Indonesian (template), English, Arabic and Malay. To add a language:

1. Create `lib/l10n/app_XX.arb` (`XX` is the language code) with every key from `app_id.arb`.
2. Run `flutter gen-l10n`.
3. Add the locale to `supportedLocales` in `lib/app.dart`.
4. Switch to it in Settings and check every screen.

## Roadmap

### Before release

The first store release ships when everything here is done. What is already built is described in the sections below; this list tracks only what is left.

1. **Device checks:** every item marked "checks pending" below: scheduled notification delivery at a real prayer time and the bundled sounds on iOS and macOS (Phase 1, item 2), the Sunnah fasting reminders (Phase 4, item 5), the Ramadan countdown, fasting log, sahur reminder and Ramadan widgets (Phase 4, item 4), the remaining [home screen widget](#home-screen-widgets) checks, the Quran reader, khatam planner and ayah of the day (Phase 3), the Hijri events, date adjustment, calendar source and their reminders (Phase 4), the re-themed screens and the liquid glass on iOS and macOS ([Design](#design-re-theme-the-app)), the Linux theme on real GNOME and KDE machines ([Linux](#linux-follow-the-desktop-environment)), and the infaq page and purchases ([Revenue](#revenue-infaq)).
2. **Content review:** someone qualified reviews the dzikir collections, daily duas, Asmaul Husna meanings, after-prayer dzikir and the wudu and prayer guides (Phase 2), the ayah-of-the-day selection and its reasons (Phase 3, item 3), and the zakat calculator's rules and wording (Phase 5).
3. ~~**Licenses:**~~ **(ship now):** keep credited bundled Quran translations and dua/dzikir sources; take down or replace if a rights holder objects after launch (see Open decisions / `docs/decisions.md`).
4. **Store setup:** the infaq products and agreements and the Small Business Program ([Revenue: infaq](#revenue-infaq), Phase 1 and Owner setup). Play Console declarations in [`docs/play-console.md`](docs/play-console.md).

### After release

Updates after the first release, roughly in this order. None of them blocks it.

1. ~~**Murattal (audio recitation)**~~ **(done; Quran Foundation):** per-ayah playback via the [Quran Foundation Content API](https://api-docs.quran.foundation/docs/sdk/audio/) (`lib/features/murattal/`), proxied by the landing Cloudflare Worker so `client_secret` never ships in the app. Play/pause from the ayah sheet, follow-highlight, Alafasy or As-Sudais, lock-screen controls on iOS/Android, private per-ayah downloads + storage screen, and off / ayah / range repeat. Playback prefers a downloaded file, otherwise streams. Enabled in store builds under the [Developer Terms](https://api-docs.quran.foundation/legal/developer-terms/) (donations/IAP allowed when content stays in-app; credit Quran Foundation + reciter; no exporting raw audio). Still to come: word timings. Declare media-playback + Data safety in Play Console before production with background audio ([`docs/play-console.md`](docs/play-console.md)). Pass `--dart-define=BEDUG_MURATTAL=false` only to force murattal off.
2. ~~**A gold-price source** for the zakat nisab (Phase 5)~~ **(done):** the zakat maal screen can fetch spot gold per gram from [goldprice.dev](https://goldprice.dev) (locale → IDR / MYR / USD), caches it, and still allows typing a price offline.
3. ~~**Nearby mosques**~~ **(done; OpenStreetMap):** Worship → Nearby mosques lists Muslim places of worship within about 2 km of the prayer location via Overpass (`amenity=place_of_worship` + `religion=muslim`), proxied by the landing Worker (`/api/mosques`) so the app never talks to Overpass directly. Tap opens the system maps app (Apple Maps / `geo:` / OSM.org). No in-app map tiles and no Google Places key. Coverage follows OSM.
4. ~~**Optional backup and sync**~~ **(done; export/import):** Settings → Backup exports a `bedug.worship.v1` JSON file (bookmarks, last-read, khatam) and imports it on another device after confirm; no account and no cloud sync.
5. ~~**Scheduled alerts on Windows and Linux**~~ **(skipped):** deferred until users ask; Android, iOS and macOS already schedule reminders.
6. ~~**Native Linux chrome**~~ **(skipped):** not in the active After-release queue; see [Linux](#linux-follow-the-desktop-environment) if revisited.
7. ~~**Infaq through Dahlunas on direct builds**~~ **(done; production live):** direct builds redeem Dahlunas codes (sandbox in debug/profile; production key id 2 in release). Trakteer and Ko-fi pages are not planned.
8. ~~**CarPlay and Android Auto**~~ **(skipped for now):** prototype stays in-tree; store car listing needs Apple Driving Task and Android Auto Weather approval first. See [`docs/car.md`](docs/car.md).
### Features: support daily Muslim activity

Bedug grows from a prayer-times app into a companion for a Muslim's day, week and year. Phases ship in order; each one is usable on its own.

**Principles for every phase**

- **Offline first, private by default.** Everything works without a network or an account, and the user's worship data (bookmarks and reading history) stays on the device. Any sync is opt-in and comes later.
- **Trusted, licensed content.** Quran text, translations, duas and dzikir come from named sources whose license allows bundling (for example Tanzil for Quran text, Kemenag RI for the Indonesian translation). Each source is credited in the app.
- **Content is data, not UI strings.** Religious texts ship as JSON under `assets/content/`, one file per collection with the Arabic once and every translation inline, like the changelog. Only UI labels go through `AppLocalizations`.
- **Every feature on every platform design** (Liquid Glass, Material 3 Expressive, Fluent), in all four languages, including right-to-left Arabic.

**Phase 1: Daily prayer**

1. **Qibla direction (done):** compass card in the new Worship tab, using `adhan`'s `Qibla` bearing and the device heading from `flutter_compass` on iOS and Android. Desktop has no compass, so the dial stays north-up and shows the bearing, the distance and the Qibla's angle from the sun while it is up.
2. **Notification control (done; device delivery checks pending):** a master switch, and for each time an on/off switch with its own early reminder (5, 10, 15 or 30 minutes before) and sound: the system sound, a bundled bedug drum or siren, a short opt-in Makkah or Madinah azan opening (≤30 s, for Darwin's notification limit; previewed when picked), on Android any tone already on the phone (the system picker, opened from `MainActivity.kt`, with one channel per tone), or silent. Choosing Makkah or Madinah also starts the **full** azan recording at the on-time alert: on Android via `android_alarm_manager_plus` plus `audio_service` (works with the app killed); on Apple, the OS still plays only the short clip when the app is dead, and the full file plays when Bedug is already running or the user opens the alert / taps **Play full adhan**. Defaults stay non-azan. The sounds ship as `.wav` in `android/app/src/main/res/raw/` (one Android channel per sound) and `assets/sounds/` (previews and `prayer_*_full.m4a`; azan sources credited in `assets/sounds/ATTRIBUTION.md`), and as `.caf` in `ios/Runner/Sounds/` and `macos/Runner/Sounds/`. Android, iOS and macOS queue six days of alerts, refreshed on opening/resuming the app, at midnight while running, and when preferences change. Android falls back to inexact alarms without exact-alarm access; Settings links to system notification settings and exact-alarm permission. Scheduled alerts are not available on Windows or Linux yet (deferred until users ask; see [After release](#after-release)).
3. **Extra times (done):** imsak (10 minutes before Subuh; fasting starts at Subuh), sunrise (end of Subuh), estimated dhuha start (20 minutes after sunrise), and the last third of the night for tahajud. The night is measured from the previous day’s Maghrib to the selected day’s Subuh, so the displayed time belongs to that morning. Dhuha is a fixed-offset estimate, not an official Kemenag timetable.
4. **Home screen widgets (implemented; iPhone checks recorded under [Home screen widgets](#home-screen-widgets), remaining device checks pending):** next prayer and live countdown on iOS and Android. The app shares seven independently calculated days on load/resume, midnight, and calculation, city or language changes. iOS uses a WidgetKit timeline; Android uses a native chronometer and inexact transition alarms (updates may be delayed in Doze). After seven days, open Bedug to refresh.

Android discards expired reminders before restoring alarms after a reboot, quick boot or app update, so times missed while the phone was off do not arrive together. `NotificationBootReceiver` filters the `flutter_local_notifications` 22.x pending-alarm cache before delegating restoration to the plugin; check that cache schema when upgrading the plugin. Future reminders keep their original times and sounds.

Android notification icon validation on 2026-10-21: the release APK includes the dedicated Bedug drawable after resource shrinking and was installed on the Pixel 5 (Android 14). A temporary shell notification using a raster preview of the same SVG showed the drum silhouette clearly. Delivery of an actual scheduled prayer alert with the packaged vector still needs confirmation.

Prayer tracking and prayer-progress features (completion logs, streaks and qada counts) are outside the product scope.

**Phase 2: Dzikir and dua**

1. **Morning and evening dzikir** (dzikir pagi/petang; done): Arabic, transliteration, translation, recitation audio where a licensed recording matches, and repeat count from a dzikir collection the user picks in Settings, with a counter on each card (tap to count up to the repeat, long-press to reset; counts last while the screen is open) (the picker appears once a second collection ships). Each collection is one JSON file in `assets/content/dzikir/` with every language inline, registered in `lib/features/dzikir/dzikir.dart`; items tag their `sessions` (morning, evening), and a collection whose items have none, such as a ratib, is listed whole without the morning/evening switch. Hisnul Muslim, Al-Ma'tsurat (Sughra and Kubra, after al-Banna's 1351 H text with the order of common Indonesian printings) and MPTT's Ratéb Siribèe ship, translated by Bedug; their text and hadith references need a review by someone qualified before release. Optional reminders, off by default, fire 15 minutes after Subuh and Asar with the system sound (Android, iOS and macOS, like the prayer alerts); a collection without sessions gets none, and the switches come back with the next collection that has them.
2. **Daily duas and the Asmaul Husna (done):** duas grouped by situation (sleeping and waking, eating, dressing, the toilet, wudu, home, the mosque, travel, rain, sneezing, hardship and any time), each with Arabic, transliteration, translation and its hadith or verse, from `assets/content/duas/daily.json`; and the 99 names, numbered with transliteration and meaning, from `assets/content/asmaul_husna.json` (at-Tirmidzi 3507 in the order common in Indonesia). Both open from the Worship tab and share the dzikir's card (`lib/core/widgets/recitation_card.dart`). Each card shows the transliteration and, when a licensed recording matches the Arabic, play, slow and repeat (`lib/core/widgets/recitation_play_button.dart`). Quran passages play the reader's murattal; other duas and dzikir use OpenDua's Hisnul Muslim recitations by Muhammad Jumah (CC BY 4.0); the 99 names use Mohammed Sadiq's Commons recordings, converted to AAC (CC BY-SA 4.0). `scripts/build_recitation_audio.py` writes `assets/content/recitation.json` and the clips. Texts whose wording has no matching recording keep the transliteration and omit audio. Translations and meanings are by Bedug and need the same qualified review as the dzikir before release.
3. **After-prayer dzikir (done):** its own Worship tab entry, from `assets/content/after_prayer_dzikir.json` (Hisnul Muslim's chapter after the salam) in the dzikir format but outside the collection picker, with the same transliteration and recitation audio as the other dzikir. Items may carry a `note` in every language for when they apply, such as "After Fajr"; Ayat al-Kursi and the three Quls reuse the Hisnul Muslim collection's text and translation. It needs the same review as the other dzikir before release.
4. **Wudu and prayer guides (done; content review pending):** Worship tab entries that walk through wudu and the obligatory prayer. Each step cites the Quran or a hadith, and shows the Shafi'i, Hanafi, Maliki and Hanbali ruling side by side, summarised from al-Umm, Nur al-Idah, Mukhtasar Khalil and Zad al-Mustaqni' (`assets/content/guides/`). The chosen school is stored by name in `worship_madhhab`; until then it follows the Asr madhhab in Settings. Daily duas and dzikir keep their hadith or verse on each card, and items whose practice differs by school carry the same four notes. These guides need the same qualified review as the other worship texts before release.

**Phase 3: Quran**

1. **Reader (done; device visual checks pending):** a Quran tab with surah, juz and bookmark lists and a "continue reading" row. The reader shows one surah, opens at any ayah, and has the Arabic in the bundled Amiri Quran face with Tanzil's transliteration (a reading aid, hideable, none for Arabic) and the app language's translation under it (none for Arabic), a text-size control, a bookmark on each ayah and the next surah at the end; the ayah at the top of the screen is saved as the last-read position. `scripts/build_quran_content.py` writes `assets/content/quran/` from tanzil.net: the Uthmani text (CC BY 3.0, verbatim, with its notice), Kemenag's Indonesian, Saheeh International's English and Basmeih's Malay translations, Tanzil's English transliteration, and the surah and juz metadata, with Kemenag's transliterated surah names for Indonesian and Malay. Tanzil opens each first ayah with the basmala, so the reader moves it into the surah's heading. Last-read, bookmarks and text size live in `shared_preferences`. Unlike other content, the text and each translation are separate files, because together they are about 5 MB and only one translation is read at a time. **License:** Tanzil marks its translations for non-commercial use, which is why Bedug has no ads (see [Revenue: infaq](#revenue-infaq)); the voluntary infaq keeps the risk low, but the translator's or publisher's permission would settle it.
2. **Khatam planner (done; device visual checks pending):** a card at the top of the Quran tab starts a plan of 7, 15, 30 or 60 days and then shows today's target ayah, the share read and the days left, with Continue (the ayah after the last one marked), Change (a new length that spreads what is left from today) and End. Progress is what the reader marks with the flag on an ayah, not the last-read position, so browsing and bookmarks never move it. Progress and targets are measured in juz, which are close to equal in length, and only within a juz by ayahs (`lib/features/quran/khatam.dart`). The plan lives in `shared_preferences`.
3. **Ayah of the day (done; device visual checks pending):** a card under the picked day's prayer times and a home screen widget (small, medium and large on iOS; resizable on Android), both opening the reader at the ayah. `assets/content/quran/daily_ayahs.json` is curated by hand: occasions (Hijri dates such as Ramadan's last ten nights, Arafah and the two Eids, whole Hijri months such as Ramadan and Rabiulawal, and Fridays), then themes for other days, each with why it is shown in every language. The most specific occasion wins (a few Hijri days over a month over Friday) and ordinary days take the themes in turn (`lib/features/quran/daily_ayah.dart`). Hijri dates are the daytime date's in the chosen calendar source, moved by the Hijri date adjustment. `scripts/build_daily_ayahs.py` copies each ayah's text and translations from the reader's files into the same JSON, so the card and the widget never load the whole Quran. The app shares seven days with the widget, which changes at midnight; the selection and its reasons need the same qualified review as the dzikir before release.

**Phase 4: The Islamic year**

1. **Events on the Hijri calendar (done; device visual and delivery checks pending):** the Islamic New Year, Ashura, the Mawlid, Isra Mi'raj, the first day of Ramadan, Eid al-Fitr, Arafah, Eid al-Adha, the days of Tashreeq and Ayyamul Bidh (13 to 15 of every month, without 13 Dhu al-Hijjah, a day of Tashreeq), from `assets/content/hijri_events.json` with every name inline (`lib/features/hijri_events/`). Event days get a dot in the Hijri month grid and their names under the picked date; the Calendar tab lists the year ahead with how many days away each is. Optional reminders, off by default, come at Maghrib the evening before, when the Hijri day begins (once before a run of days), with the system sound on Android, iOS and macOS. Dates are the daytime date's in the chosen calendar source, as the ayah of the day's are, moved by the Hijri date adjustment.
2. **Hijri date adjustment (done; device visual checks pending):** **Settings → Prayer times → Hijri date** moves the calculated date 1 or 2 days either way (`hijri_adjustment` in `shared_preferences`), because local announcements (such as Indonesia's sidang isbat) can differ from it. Every conversion goes through `hijriOf` and `hijriToGregorian` in `lib/core/utils/hijri_utils.dart` with the setting, so the date label, the month grid, the events list and its reminders, and the ayah of the day (card and widget) move together.
3. **Calendar source (done; device visual checks pending):** **Settings → Prayer times → Hijri calendar** picks whose calendar the Hijri dates follow (`hijri_source` in `shared_preferences`; default MABIMS): Umm al-Qura (Saudi Arabia, the `hijri` package's table); MABIMS, the Indonesian government's (Kemenag) criteria, also used by Malaysia, Brunei and Singapore — a month starts the day after the first evening, at or after the conjunction, when at sunset the moon is at least 3° high (as seen, with refraction) and 6.4° from the sun (from the Earth's centre), checked at Kemenag's Lhoknga observatory (`lib/core/utils/mabims_calendar.dart`); **KHGT** (Muhammadiyah's global calendar) and **Diyanet** (Türkiye's unified calendar), both offline with Turkey 2016 visibility (geocentric elongation ≥ 8° and geocentric moon altitude ≥ 5° at sunset on a world grid in `lib/core/utils/turkey2016_calendar.dart`) — KHGT starts the next day when those criteria are met with sunset before 00:00 UTC (PKG1), or else on Americas mainland with conjunction before Wellington dawn (PKG2), while Diyanet always requires the Americas + Wellington rule. `lib/core/utils/lunar_astronomy.dart` computes the positions after Meeus (chapters 25 and 47). `test/hijri_utils_test.dart` pins MABIMS to Kemenag's published 1444–1448 AH first days and KHGT/Diyanet to published anchors (e.g. KHGT 1 Muharram 1447 = 26 Jun 2025, Diyanet 1 Ramadan 1447 = 19 Feb 2026). The setting travels with the ±2-day adjustment as one `HijriReckoning` through `hijriOf`, `hijriToGregorian` and `buildHijriMonth`, and the adjustment stays on top, because sighting-based announcements can't be calculated ahead.
4. **Ramadan mode (done; device visual and delivery checks pending):** in Ramadan, a card above today's prayer times (`lib/features/fasting/ramadan_card.dart`) counts down to imsak (sahur ends; Fajr shown beside it) from Maghrib the evening before each fast, then to Maghrib (iftar) during the fast, with a bar filling from the phase's start; it is hidden when no fast is ahead. Ramadan days come from `lib/features/fasting/ramadan.dart`, dated like the sunnah fasts with the chosen calendar source and adjustment. The fasting log (Calendar tab, or tap the card) marks each Ramadan day fasted, missed or excused, a day at a time once it has begun, with earlier Ramadans a tap back; missed and excused days count as make-up (qada) fasts owed until a make-up fast is logged, which can't be on a Ramadan, Eid or Tashreeq day. The log is `fasting_log` in `shared_preferences`, JSON by date with statuses stored by name (`lib/features/fasting/fasting_log.dart`). **Settings → Notifications → Ramadan → Sahur reminder** (`notification_sahur`, off by default) wakes the user 30, 45, 60 or 90 minutes before imsak on each day of Ramadan, with the imsak alert's sound. The [Ramadan widget](#home-screen-widgets) shows the same countdown on the home screen and, on iOS, the lock screen.
5. **Sunnah fasting reminders (done; device delivery checks pending):** **Settings → Notifications → Sunnah fasting**, off by default, reminds at Maghrib the evening before each fasting day, every day of a run (each needs its own intention and sahur), with the system sound: Ayyamul Bidh (13 to 15 of every month), Arafah (9 Dhu al-Hijjah), Tasu'a and Ashura (9 and 10 Muharram), and, under their own switch (on by default), Monday and Thursday. Ramadan, Eid al-Fitr, Eid al-Adha and the days of Tashreeq have none. The days come from `lib/features/fasting/sunnah_fasting.dart`, dated like the Hijri events with the chosen calendar source and adjustment; the switches are `notification_fasting` and `notification_fasting_weekly` in `shared_preferences`.

**Phase 5: Zakat**

1. **Zakat calculator (done; content review pending):** a Worship tab entry (`lib/features/zakat/`) with two parts. Zakat maal adds cash and savings, gold and silver, investments, trade goods and money owed to the user, takes off debts due now, and owes 2.5% (rounded up) when the net reaches the nisab of 85 g of gold at a gold price per gram the user types in or fetches from goldprice.dev (spot, cached; locale maps to IDR, MYR or USD); it notes the one-year haul but doesn't track it. Zakat fitrah multiplies the household by the local zakat body's amount per person and shows the 2.5 kg of staple food paid in kind. Amounts are whole numbers grouped as the language does. Only the gold price (and optional fetch metadata) and the fitrah amount are saved (`zakat_gold_price_per_gram`, `zakat_fitrah_per_person` in `shared_preferences`); what the user owns is never stored. Income zakat and a silver nisab were left out pending review.

**Navigation.** Five tabs: Prayer times, Worship, Quran, **Calendar** (Hijri month grid, day detail, Islamic events and the fasting log) and Settings. Worship keeps Qibla, dzikir, duas, Asmaul Husna and zakat.

**Open decisions**

- ~~Licenses for each language's Quran translation (Kemenag, Saheeh International, Basmeih), duas and dzikir.~~ **(ship now):** keep credited bundled content; take down or replace if a rights holder objects after launch (see `docs/decisions.md`).
- Murattal audio: Quran Foundation Content API via the Worker proxy; credit Quran Foundation and the reciter; offline files stay in private app storage (see [After release](#after-release) and their [Developer Terms](https://api-docs.quran.foundation/legal/developer-terms/)).

### Linux: follow the desktop environment

Linux should look like the desktop it runs on instead of Android's Material 3.

1. **Theme first (done; check on real GNOME and KDE machines):** detect the desktop from `XDG_CURRENT_DESKTOP` (fallback `DESKTOP_SESSION`); use Adwaita colors and fonts on GNOME-family desktops (GNOME, Budgie, Pantheon, Cinnamon) and Breeze on KDE; pick up the system accent color and dark/light preference, with the in-app theme override still winning. Other desktops use Material 3 Expressive styling. The layout stays as it is. Without a portal accent (GNOME before 47) the accent stays emerald.
2. **Native chrome (later):** a libadwaita-style header bar with a view switcher on GNOME, and Breeze sidebar navigation and cards on KDE. This waits until step 1 has been checked on real GNOME and KDE machines.

Flutter stays the framework: React Native has no maintained Linux target.

### Design: re-theme the app

The current look needs a redesign on every platform. Screens read the accent from the theme (`AppColors.accentOf`, `BrandColors` in `lib/core/theme/app_theme.dart`), so a new palette and type scale go in one place.

1. **Re-theme:** "refined emerald": a deep emerald on warm sand (light) or green-black (dark), gold as the highlight, Plus Jakarta Sans, flat cards with large radii and pill-shaped controls.
   1. **Tokens and theme (done):** palette in `AppColors`, `AppSpacing` / `AppRadii` and the component themes in `lib/core/theme/`.
   2. **Screen migration (done; device visual checks pending):** move each screen's inline styles (sizes, colors, radii, paddings) onto the text theme and tokens, one screen per commit: prayer times (done), liquid glass (done; device visual checks pending), method picker (done; device visual checks pending), calendar (done; device visual checks pending), settings (done; device visual checks pending), worship (done; device visual checks pending). Check each on Apple, Android, Windows and Linux in light and dark.
2. **Liquid glass package (done; check on iOS and macOS devices):** replace our `BackdropFilter` glass (nav bar, cards, sheets) on iOS and macOS with [`liquid_glass_easy`](https://pub.dev/packages/liquid_glass_easy), a shader lens with real refraction. Keep the `IgnorePointer`, double-open and safe-area rules from `docs/apple-ui.md`.
3. **Apple app icon (done):** a layered Icon Composer icon (`assets/branding/AppIcon.icon`) gives iOS and macOS a Liquid Glass icon with Default, Dark, Clear and Tinted modes; Android and Windows keep the flat icon.
4. **Home screen widget (implemented; iPhone visual checks passed, see [validation status](#home-screen-widgets)):** a native WidgetKit extension with next prayer and countdown, shared Flutter data, and system rendering for full-color, tinted and clear modes.

Visual validation on 2026-10-21: the Pixel 5 (Android 14, release APK, Indonesian) and macOS 27.0.1 (debug build, English, 800 × 650 window) rendered prayer times, the expanded calendar, Settings, Worship and calculation-method controls in light and dark themes. The Android calendar toggle originally blended into its selected background; inheriting the button foreground fixed it, confirmed in a rebuilt release APK in both themes. An iPhone 17 (wired, profile build, Indonesian, portrait) rendered the same screens and the native method sheet in both themes: the expanded and collapsed prayer bars clear the Dynamic Island, and the glass buttons, countdown, date strip and wrapped labels stay readable. Temporary appearance and location settings were restored. Windows/Linux, mobile landscape and device checks with Arabic and enlarged text remain pending. See the follow-up validation below for macOS.


Android header validation on 2026-10-21: the Pixel 5 release build (Android 14, Indonesian, dark theme) shows the location on the calculation-method and refresh buttons’ centerline, with a long GPS address truncated clear of the actions. The prayer label, name and countdown align to the start edge below. Header tests also cover Arabic, landscape, larger text and collapse.

Follow-up validation on 2026-10-21: at 800 × 650 on macOS, the expanded calendar scrolls clear of the floating navigation in English and Arabic. Arabic tab taps and dragging the glass pill now open the matching screen and keep the pill under the selected label; regression tests cover both text directions on the Apple paths. These visual checks used the light theme. The expanded Arabic prayer header still lets the location overlap the action buttons and needs a separate fix. Dark Arabic, enlarged text, mobile landscape and the remaining platform checks are still pending.

iPhone validation on 2026-10-27 (iPhone 17, iOS 27.0.1, profile build, portrait, through iPhone Mirroring): the Quran list and inactive khatam planner fit in Indonesian dark mode and Arabic light/dark modes. Al-Fatihah's Arabic and Indonesian translation remained readable with the reader's text size increased twice, then restored. The complete Hijri month grid and event dots fit above navigation in Indonesian and Arabic dark mode; month navigation and Return to today worked. The source picker switched between Umm al-Qura and MABIMS, and a +1-day adjustment moved the date label and selected grid day together. MABIMS, zero adjustment, Indonesian and system appearance were restored. **Failed:** the expanded Arabic prayer header's long location still overlaps the refresh button on iPhone too. (Fixed afterwards: the Apple header now keeps the actions on the right in either direction and starts the Arabic location just left of them; a test covers it, and it still needs a look on the device.) Switching back to Indonesian also left Arabic region/country text in the location until a manual refresh (fixed: a language change now resets to the city fallback, then re-geocodes). Active khatam controls, reader bookmarks and persistence, remaining reader/theme combinations, system text scaling, notification delivery and other platforms remain pending.

Landscape on the same iPhone (a temporary build forcing landscape-left, screens switched by a launcher because Mirroring stopped forwarding taps after rotation, Indonesian dark mode): the expanded prayer header fits, with the location and refresh button clear of the Dynamic Island. **Failed:** the floating navigation covers the week strip on Prayer times and the compass-accuracy hint on the Kiblat card. Both lists end with room to scroll clear of it, and the bar is now compact in short windows (52 tall, 12 off the edge, covering 68 instead of 89 points); this still needs a look on the device. Touch interaction in landscape remains unverified.

### Revenue: infaq

Bedug stays free and has no ads, on every platform and for good. It earns only from an **infaq** (in Indonesian: *infak*) that users can give to support development. Ads were planned and dropped on 2026-11-01: Tanzil's Quran translations are licensed for non-commercial use, ads would make the whole app commercial, and an app for worship reads better without them. The feature is always called "infaq", never "tip" or "donation". All copy says the infaq **supports Bedug's development**, because App Store guidelines 3.2.1(vi) and 3.2.2 reject apps that look like they collect money for charity.

| Platform | Infaq |
| --- | --- |
| Android | In-app purchase (`in_app_purchase`, Play Billing, which in Indonesia supports e-wallets and carrier billing) |
| iOS, macOS | In-app purchase (StoreKit) |
| Windows, Linux | [Dahlunas](https://dahlunas.ardeman.com/projects/bedug) shop + redeemable infaq codes (QRIS via Midtrans) |

Store rules require developer support on iOS, macOS and Android to go through in-app purchase, so the external links appear only on Windows and Linux.

**Distribution channels**

The infaq method depends on where the build is distributed, not only on the platform, because store billing works only inside its own store. Each build passes `--dart-define=CHANNEL=<channel>`, and `infaqProvider` reads it.

| Channel | Builds | Infaq |
| --- | --- | --- |
| `play` | Android on Google Play | Play Billing |
| `appstore` | iOS App Store (iPhone and iPad) and Mac App Store (native macOS) | StoreKit |
| `direct` | Windows and Linux from the GitHub releases; later perhaps an Android APK | Dahlunas infaq codes |
| `fdroid` (later) | Android on F-Droid | Dahlunas codes and/or F-Droid Donate metadata |

- Rollout order: `play` and `appstore` (iPhone, iPad and Mac) first; Windows and Linux ship as `direct` on GitHub releases. Do not Remove from Sale for macOS alone (universal purchase locks both Apple platforms; that would also pull iOS). Designed for iPad on Mac is unavailable while native macOS is approved. A direct Android APK stays available while Play is in closed testing; a macOS DMG, Snap, AppImage and `fdroid` stay skipped.
- F-Droid bans proprietary SDKs, so a define flag is not enough there. Its build recipe must remove `in_app_purchase` from `pubspec.yaml` with a pre-build patch, and the code must compile without it.
- Skipped for now: Huawei AppGallery (no Google services, so it would need Huawei's own IAP), Samsung Galaxy Store (check whether its policy requires Samsung IAP first), and EU alternative iOS marketplaces.

**Phase 1: Infaq (done in code; store products and device purchase checks pending)**

1. **Store setup (manual):** paid-apps agreement, tax and bank details. Create the same product IDs in App Store Connect and Play Console:
   - non-consumables `infaq_small`, `infaq_medium` and `infaq_large`, priced as in Coba Lagi: a US base price of $0.99, $2.99 and $4.99, with Indonesia set by hand to Rp 5,000, 19,000 and 49,000, the same in both stores. Any of them is restored on a new device. Keep the US base: with an Indonesian base, Apple rounds Rp 5,000 and Rp 19,000 both up to $0.99 elsewhere. Family Sharing, once on, can't be turned off again.
   In the App Store review notes, explain: "Infaq is a voluntary in-app purchase that funds Bedug's development. No money goes to a charity or a third party."
2. **`lib/features/infaq/` (done):** `infaqProvider` picks in-app purchase or links from the build channel (`DistributionChannel` in `lib/core/services/distribution_channel.dart`; without `CHANNEL`, a build gets its platform's store), listens for purchases from launch, loads the products, buys and completes purchases, restores earlier infaq, and handles cancellation and errors. It stores a `given` flag in `shared_preferences` (under the key `infaq_ad_free`, named when an infaq turned ads off), set by any infaq bought or restored, so the app keeps thanking the giver; the page says Restore purchases brings it back after a reinstall.
3. **UI (done; device visual checks pending):** an "Infaq" row in Settings → About opens a page (`InfaqScreen`) with the tiers and their store prices, a restore row and a thank-you state after payment; on direct builds, Dahlunas shop and code entry. It is a pushed page like the other Settings pages rather than a sheet, so it uses the same grouped rows on every platform and needs no double-open guard. No nag pop-ups.
4. **l10n keys (done)** (`infaq*`) in every ARB file, and tests (`test/infaq_test.dart`) for the provider with a fake `InAppPurchase` and for the page.

**Phase 2: Infaq through Dahlunas on direct builds** (done; production catalog and key live)

[Dahlunas](https://github.com/ardeman/project-dahlunas-go), Ardeman's own shop, sells Bedug infaq codes (project 2) at the same Rp 5,000, 19,000 and 49,000, paid through Midtrans. Sandbox and production catalogs are live. Only `direct` (and later `fdroid`) builds use codes: store builds keep in-app purchase. A code is active on one device at a time and moves up to 3 times ([`docs/activation.md`](https://github.com/ardeman/project-dahlunas-go/blob/main/docs/activation.md), [`docs/code-format.md`](https://github.com/ardeman/project-dahlunas-go/blob/main/docs/code-format.md)). GitHub Android APKs pass `--dart-define=CHANNEL=direct` so they use Dahlunas rather than Play Billing. The landing Infak section links Dahlunas first.

1. **Install ID (done):** 16 random bytes in `shared_preferences`, 32 lowercase hex characters.
2. **Code entry (done):** "Have a code?" on the infaq page for direct builds; posts to Dahlunas `/activations` with `"move": true`, verifies `DA1.` offline, stores code and activation, sets `given`.
3. **Checks (done):** offline verify on launch; weekly online check with `"move": false`; on `moved`, clear and prompt re-entry.
4. **Links (done):** Dahlunas shop row on direct builds (sandbox URL in debug/profile; production shop in release); landing `#infaq` CTA.
5. **Keys (done):** debug/profile use sandbox key 1 `31267471750b709622d73dbf2dc88df415d67895609910fa967a0545b04f7e50` and `dah-lunas-sandbox.web.app`. Release uses production key id 2 `820275c082708b4be3887c0a51e468712c4f3fdc040d5124b5580a4d7d340b87` in [`lib/features/infaq/dahlunas_config.dart`](lib/features/infaq/dahlunas_config.dart).
6. **Privacy and l10n (done):** site privacy + `infaqCode*` ARB keys; tests in `test/dahlunas_test.dart`.

**Owner setup (not code)**

- Play Console listing, media-playback foreground service, and Data safety: [`docs/play-console.md`](docs/play-console.md).
- Enroll in Apple's Small Business Program so the App Store takes 15% instead of 30% (Google applies 15% to the first US$1M a year automatically).

## Store screenshots

The App Store and Google Play slides are made from the real app with sample data (Jakarta, Kemenag, a fixed clock), in Indonesian and English, on every store device (`_devices` in `tool/screenshots/screenshots_test.dart`):

```sh
tool/fetch_bezels.sh                                     # once per machine: device frames into store/bezels/ (git-ignored)
flutter test tool/screenshots --update-goldens           # screens → tool/screenshots/out/devices/ (git-ignored)
store/render.sh                                          # slides, feature graphic, header and search result
```

`store/render.sh` writes `store/google_play/<locale>/{feature_graphic.png,screenshots,phone_screenshots}` and `store/app_store/<locale>/{header.png,search_result.png,screenshots/{iphone,ipad,mac,duo}}` for `id` and `en-US`, eight slides each, with the captions in the script. Headless Chrome is sometimes killed mid-render (exit 137): run it again. The frames include Apple's, whose license forbids sharing them, so they stay out of the repo. These renders draw plain blurs, not liquid-glass shaders. Not part of the Checks.

## Website

The landing page at [bedug.ardeman.com](https://bedug.ardeman.com) is a static site built by `site/build.py` (Python standard library only) and served by a Cloudflare Worker (`wrangler.jsonc`). The home page's phone mock is a copy of the app's prayer-times screen, and `live.js` makes it live: the Worker adds the visitor's approximate location from Cloudflare to the home pages, and `live.js` shows that place's prayer times, day strip, Hijri date and countdown (Jakarta's when the location is unknown). The emerald hero fits the opening viewport, with the app icon above the headline, a scaled live phone and prayer-dial motif where space permits; compact windows prioritize the copy and actions. The home header appears after scrolling and hides again at the top; inner pages keep their regular header. The header keeps the brand and navigation on one row without horizontal scrolling (the brand uses just its icon on narrow screens), and the footer holds the language selector, which opens upward. On phones, GitHub and the language selector use labeled icons; the footer omits the contact link. Below the hero, a continuous dark stage holds sticky cinematic feature chapters: on wide screens each chapter is a tall scroll track with a pinned viewport stage, real app screens, and scroll-scrubbed copy/shot transitions (CSS view timelines where supported, otherwise a same-origin `experience.js` progress fallback), including a scroll-scrubbed mushaf page-turn from real iPhone and iPad frames on Quran, a soft tap pulse on Dzikir, a compass turn on Qibla and a lift on Fasting. A floating chapter menu stays below the header and scrolls horizontally on narrow screens, automatically bringing the active chapter into view; phones keep stacked chapters with simpler fades. `experience.js` (imported by `live.js`) also adds entrance reveals, current-section navigation and language-menu dismissal; it respects Reduce Motion and leaves all content visible without JavaScript. It has a home page, a changelog, a privacy policy and terms of use in Indonesian (at `/`), English (`/en/`), Arabic (`/ar/`, right to left) and Malay (`/ms/`).

| Path | Holds |
| --- | --- |
| `site/templates/*.html` | Page layouts and shared components, rendered with Python's standard-library `string.Template` |
| `site/i18n/<locale>.json` | All page text, one file per language with the same keys |
| `assets/changelog/changelog.json` | The changelog page's releases, shared with the app's What's New screen |
| `site/config.json` | Site URL, locales, links, and the store and infaq URLs (`null` shows "coming soon") |
| `site/static/` | Stylesheet, `experience.js` for page interactions, the phone mock's `live.js` with the vendored `adhan` JS library (`vendor/`, MIT), Cloudflare `_headers`, `robots.txt`, a 512px copy of `assets/branding/icon.png` for the touch icon (refresh it with `sips -Z 512` when the icon changes), and the 1200×630 Open Graph card `og.png` (refresh it with `site/og.sh` after updating the prayer screenshot or the icon) |
| `site/static/screens/` | The app screens on the home page: WebP iPhone renders, with Dzikir counter frames (`dzikir_count_frames_test.dart`), Qibla turn frames (`qibla_turn_frames_test.dart`), Fasting check frames (`fasting_check_frames_test.dart`) and Quran flip frames (iPhone + iPad from `quran_flip_frames_test.dart`) composited into Apple product bezels by `site/screens.sh` (needs `store/bezels/` and ffmpeg); refresh after updating goldens |
| `site/dist/` | Build output, not committed |
| `wrangler.jsonc` | Cloudflare Worker config that serves `site/dist/` |
| `site/worker.js` | The Worker script: serves `site/dist/`, adds the visitor's location to the home pages, counts home-page visits by source, proxies murattal ayah URLs (`site/murattal.js`), and nearby mosques via Overpass (`site/mosques.js`, `/api/mosques`) |
| `.dev.vars.example` | Template for local Worker secrets (`QF_CLIENT_ID`, `QF_CLIENT_SECRET`); copy to `.dev.vars` (git-ignored) |

The build copies the font and `icon.svg` from `assets/`, so the brand has one source, and builds the changelog page from `assets/changelog/changelog.json`. When a store listing URL goes live, put it in `site/config.json`. While Play's `tester_group` is set there, the Play badge opens the closed-testing steps; remove it at public release to link straight to the listing. When the app gains or changes a feature that the home page, the privacy policy or the terms of use describe, update every `site/i18n/*.json`.

The phone preview uses exact Material glyph outlines from Flutter, stored with their license in `site/static/vendor/material-icons/`. After changing its icons, regenerate them on macOS with `swift scripts/export_site_icons.swift /path/to/flutter`.

Edit page markup in `site/templates/`; `${name}` inserts a value supplied by `site/build.py`. The builder prepares localized data, assembles repeated rows and composes the templates. Missing values fail the build; use `$$` for a literal dollar sign in a template. Substitution does not escape HTML: callers escape attributes with `attr()` and plain changelog text with `html.escape()`, while trusted localized copy can contain markup. Keep user-facing copy in the content files above. The build command and dependency-free setup stay the same.

**Cloudflare setup (once):**

1. In the Cloudflare dashboard, go to **Workers & Pages → Create → Import a repository** and pick this repository.
2. Project name `bedug` (it must match `name` in `wrangler.jsonc`), build command `python3 site/build.py`, deploy command `npx wrangler deploy` (the default), path `/`.
3. Under the Worker's **Settings → Build → Build watch paths**, include `site/**`, `assets/fonts/**`, `assets/branding/**`, `assets/changelog/**` and `wrangler.jsonc` (and remove the default `*`), so app-only commits don't redeploy the site.
4. Under **Settings → Domains & Routes**, add the custom domain `bedug.ardeman.com`. This needs `ardeman.com` as a zone in the same Cloudflare account.
5. **Murattal (Quran Foundation):** create a Backend/server app in the [Developer Console](https://api-docs.quran.foundation/request-access/), then set Worker secrets (`npx wrangler secret put QF_CLIENT_ID` and `QF_CLIENT_SECRET`; optional `QF_ENV`, `QF_SCOPE`). Locally, copy `.dev.vars.example` to `.dev.vars`. The Flutter app calls `https://bedug.ardeman.com/api/murattal/ayah` and never holds the secret.

Every push to `master` deploys, and other branches get preview URLs.

**Visits by source:** the Worker counts each home-page visit in the Workers Analytics Engine dataset `bedug_site_visits` (binding `VISITS` in `wrangler.jsonc`, created on the first write) with its host, path, country, the link's `utm_medium` and `utm_campaign`, and its source: the link's `utm_source`, or else a name for a known referrer (Instagram, Threads, Facebook, X), the referring host, `internal` or `direct`. No IP address or identifier is stored, as the privacy policy says. Tag links you post with a source, as Catat Saja does, e.g. `https://bedug.ardeman.com/?utm_source=instagram&utm_medium=social&utm_campaign=bio` in the Instagram bio. To read the counts, create an API token with **Account Analytics: Read** and run `CLOUDFLARE_ACCOUNT_ID=… CLOUDFLARE_ANALYTICS_TOKEN=… python3 scripts/site_visits.py` (`--days 7`, `--by day|country|path|source|medium|campaign`, `--source instagram`); Analytics Engine keeps 90 days.

## iOS release (TestFlight)

The App Store Connect record is **Bedug: Jadwal Salat** (bundle ID `com.ardeman.bedug`, SKU `bedug`, primary language Indonesian), signed by team `B36A8H9S8E` with automatic signing. To ship a build to TestFlight:

1. Set the build number after the `+` in `version:` in `pubspec.yaml` higher than the last build uploaded to any store (App Store Connect lists every build under **TestFlight**, Play Console under **App bundle explorer**), and commit it. Then `./scripts/assert_store_identity.sh` and `flutter build ipa`. TestFlight and the App Store share `com.ardeman.bedug`, so the store install replaces the TestFlight app. Every store and the GitHub release take the build number from `pubspec.yaml`, so never pass `--build-number`.
2. Upload with an App Store Connect API key (App Manager role):

   ```sh
   xcrun altool --upload-app --type ios -f build/ios/ipa/*.ipa --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"
   ```

   `altool` reads the key from `~/.appstoreconnect/private_keys/AuthKey_<key id>.p8`; set `ASC_KEY_ID` and `ASC_ISSUER_ID` (shown in App Store Connect under **Users and Access → Integrations**) in your shell. A build number that was already uploaded fails with `DUPLICATE`. Without a key, `open build/ios/archive/Runner.xcarchive` and choose **Distribute App → App Store Connect → Distribute** in Xcode's Organizer, never "TestFlight Internal Only", whose builds can never reach external testers or the store.
3. Wait for processing (10–30 minutes; Apple sends an email). `ITSAppUsesNonExemptEncryption` is `false` in `Info.plist`, so App Store Connect doesn't ask about export compliance.
4. With automatic distribution on in the internal testing group, each new build reaches testers without a click; otherwise add the build to the group. Testers install it with the TestFlight app on the Apple ID they were invited with. Add people under **TestFlight → Internal Testing** (they must be users in Users and Access); external testers need a group under **External Testing** and a Beta App Review.

The store listing follows KBBI ("salat") in the name and subtitle, and reaches people who type other spellings through the hidden Keywords field:

- **Subtitle:** `Azan, Kiblat & Imsakiyah`
- **Keywords:** `sholat,shalat,solat,adzan,waktu,muslim,ramadan,imsak,doa,masjid,kalender,hijriah,puasa`

The listing text for every language is in `store/app_store/<locale>/` (and the review notes in `store/app_store/review_notes.txt`); paste each language's `release_notes.txt` into What's New; the screenshots come from `store/render.sh` (see Store screenshots).

macOS uses the same bundle ID and has its own version in App Store Connect. Keep shipping macOS updates; Apple does not allow removing the macOS platform alone from a universal purchase, and Designed for iPad on Mac is not offered while native macOS is approved. Do not use Remove from Sale unless you intend to pull iOS as well.

```sh
flutter build macos --release
xcodebuild -workspace macos/Runner.xcworkspace -scheme Runner -configuration Release -archivePath build/macos/Bedug.xcarchive archive
xcodebuild -exportArchive -archivePath build/macos/Bedug.xcarchive -exportPath build/macos/export -exportOptionsPlist <plist> -allowProvisioningUpdates
xcrun altool --upload-app --type macos -f build/macos/export/Bedug.pkg --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"
```

The export plist sets `method` `app-store-connect`, `signingStyle` `automatic` and `teamID` `B36A8H9S8E`. The Mac `Info.plist` needs `LSApplicationCategoryType`, or App Store Connect rejects the package.

## Android release (Google Play)

The Play app is **Bedug: Jadwal Salat** (`com.ardeman.bedug`, default language Indonesian). Release builds are signed with the upload key named in `android/key.properties` (git-ignored); without that file they are debug-signed, which Play rejects. The key lives outside the repo, under `/Volumes/ardeman.com/assets/advanced-data/bedug/`; keep a backup off this Mac, since updates can't be published without it.

```sh
flutter build appbundle --release   # → build/app/outputs/bundle/release/app-release.aab
```

The build number comes from `pubspec.yaml`, as for the Apple builds. The listing text is in `store/google_play/<locale>/`, the release notes for every language in one file to paste, `store/google_play/release_notes/<version>.txt`, and the graphics come from `store/render.sh`. Foreground-service media playback, Data safety answers and listing limits: [`docs/play-console.md`](docs/play-console.md).

Production stays closed until Google grants production access. This personal account has to keep a closed test (the alpha track) with at least 12 testers opted in continuously for 14 days, then apply from the Dashboard. A tester who opts out and back in restarts their own 14 days. When a review says the app needs more testing, those 14 days start again from that review: the Dashboard's third line ("14 days starting from the review date") has to be checked before applying again. Applying while it is empty starts another 14 days. Google also looks for testers who actually open the app, and for a closed-testing update that acts on their feedback. The next application should describe that new window.

Play denied production access on 2026-12-16 at 23:14, the second denial. That application went in the same day at 07:31, after the previous 14-day line had already checked. Closed testing stays on alpha. Apply again only after the third line is checked, earliest about 2026-12-31.

## macOS

- The window chrome lives in `macos/Runner/MainFlutterWindow.swift`: hidden title, transparent title bar, full-size content, rounded corners, movable by background, and traffic-light buttons placed at a fixed inset that is kept on resize.
- Deployment target is macOS 26.0 and needs Xcode 26+.

## Tech stack

| Category | Package |
| --- | --- |
| State management | `flutter_riverpod` |
| Prayer times | `adhan` |
| Hijri calendar | `hijri` (Umm al-Qura); MABIMS, KHGT and Diyanet calculated in-app |
| Location | `geolocator`, `geocoding` |
| Notifications | `flutter_local_notifications` |
| Liquid Glass | `liquid_glass_easy` |
| Storage | `shared_preferences` |
| Localization | `flutter_localizations` + `gen-l10n`, `intl` |
| Timezone | `timezone` |

## Documentation map

Each topic has one home. Update that file instead of copying its content somewhere else.

| File | Audience | Owns |
| --- | --- | --- |
| `README.md` | Everyone | Overview, setup, commands, layout |
| `AGENTS.md` | AI coding agents (and humans who want the rules) | Conventions, platform UI overview, guardrails, definition of done |
| `CLAUDE.md`, `GEMINI.md` | Claude Code, Gemini CLI | Only an import of `AGENTS.md` |
| `.github/copilot-instructions.md` | GitHub Copilot (chat, code review) | Only a pointer to `AGENTS.md`; `copilot-setup-steps.yml` installs Flutter for its coding agent |
| `docs/apple-ui.md` | AI coding agents and contributors | Liquid Glass, macOS window and nav bar, and sheet rules for iOS and macOS |
| `docs/car.md` | AI coding agents and contributors | CarPlay and Android Auto templates, shared cache, store categories and device checks |
| `docs/releasing.md` | AI coding agents and contributors | Release notes and store notes, release builds, iPhone delivery, app icons, version and build number |
| `docs/play-console.md` | Owner and agents | Google Play listing paste paths, murattal media-playback FGS declaration, Data safety answers |
| `docs/website.md` | AI coding agents and contributors | Landing page rules and the external projects file |
| `docs/decisions.md` | Everyone | Architectural decisions, one line each |
| `CONTRIBUTING.md` | Human contributors | Branches, bug reports, feature requests, pull requests |
| `site/i18n/*.json` | Website visitors | Landing page copy, the privacy policy and the terms of use |
| `assets/changelog/changelog.json` | App users and website visitors | What changed in each release |
| `video_marketing.readme` in `external-projects.json` (separate repo) | Whoever makes the promo videos or the notification sounds | Promo videos, their scripts and uploads, and the sound sources |

Codex, Cursor, GitHub Copilot, Windsurf, Jules, Aider, Zed and other agents that follow the [AGENTS.md](https://agents.md) convention read `AGENTS.md` directly.

## License

Bedug's own code is under the [MIT License](LICENSE). Bundled third-party files keep their own licenses:

- Quran text (`assets/content/quran/text.json`): Tanzil, CC BY 3.0, verbatim with its notice in the file.
- Quran translations (`assets/content/quran/translation_*.json`): from Tanzil, for non-commercial use only; they are not covered by the MIT License (see [Revenue: infaq](#revenue-infaq)).
- Quran transliteration (`assets/content/quran/transliteration.json`): Tanzil English transliteration, for non-commercial use only.
- Recitation audio (`assets/content/recitation/`): OpenDua Hisnul Muslim recitations by Muhammad Jumah, CC BY 4.0; Asmaul Husna pronunciation by Mohammed Sadiq on Wikimedia Commons, CC BY-SA 4.0.
- Fonts: Plus Jakarta Sans and Amiri Quran, SIL Open Font License 1.1 (`OFL.txt` beside each font in `assets/fonts/`).
- `vendor/liquid_glass_easy/`: MIT, see its `LICENSE`.
- Website: the `adhan` JS port (`site/static/vendor/adhan.LICENSE`) and Material icon outlines (`site/static/vendor/material-icons/LICENSE`).
- Makkah and Madinah azan audio (`prayer_makkah`, `prayer_madinah`, and `prayer_*_full.m4a`): CC BY 3.0 from Wikimedia Commons; see `assets/sounds/ATTRIBUTION.md`.
