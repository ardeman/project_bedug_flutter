# CarPlay and Android Auto

Glanceable next-prayer UI on the car display. Owning doc for architecture, store categories, and device checks. Product overview stays in `README.md`.

## What ships

Read-only car templates that show:

- Next obligatory prayer, its clock time, a countdown, and the city label
- Today's five prayer times
- Ramadan imsak/iftar when the shared week has an active fast

No settings, Quran, Qibla, or audio in the car. The phone app and home-screen widgets keep those.

## Data

Flutter writes the same `prayer_widget` JSON used by home-screen widgets ([`lib/core/services/prayer_widget_service.dart`](../lib/core/services/prayer_widget_service.dart)):

| Platform | Storage |
| --- | --- |
| iOS | App Group `group.com.ardeman.bedug` |
| Android | `home_widget` SharedPreferences |

Native car hosts read that cache with **no Flutter engine**. Open Bedug after travel or when the seven-day cache expires; the car UI shows the widget's `refresh` string until then.

## Native hosts

| Platform | Entry | Templates |
| --- | --- | --- |
| CarPlay | `CarPlaySceneDelegate` in `ios/Runner/CarPlay/` | Tab bar: Information (next), List (today), optional Information (Ramadan) |
| Android Auto | `BedugCarAppService` in `android/.../car/` | Pane (next) → List (today); optional Ramadan pane |

Shared parsers: `PrayerScheduleCache` (Android) and `PrayerScheduleCache.swift` (iOS Runner). Widgets keep their existing readers; Android widgets can call the shared Kotlin helper for next-prayer selection.

## Store categories (approval required)

Neither platform has a “prayer times” category. Bedug requests:

| Store | Category | Notes |
| --- | --- | --- |
| Apple CarPlay | **Driving Task** (`com.apple.developer.carplay-driving-task`) | Request at [developer.apple.com/carplay](https://developer.apple.com/carplay). Justification: glanceable next prayer and countdown so drivers can plan a stop without unlocking the phone. Simulator works before entitlement; device and App Store need Apple's grant and a provisioning profile that includes it. |
| Google Play / Android Auto | **Weather** (`androidx.car.app.category.WEATHER`) | Closest allowed Car App Library category for location/time schedule glances. Play reviews against [weather car app quality](https://developer.android.com/docs/quality-guidelines/car-app-quality#weather). |

Do **not** claim CarPlay or Android Auto in store listing text until the category is approved. Rejection is possible; the prototype still documents the UX for a resubmission (or a later Audio pivot if Bedug gains real adhan/Quran playback).

### CarPlay entitlement request (paste)

Use this when submitting the Driving Task request:

> Bedug shows the next Muslim prayer time and a live countdown on CarPlay so drivers can see when the next prayer is due and plan a stop, without unlocking the phone or reading a full app UI. The CarPlay UI is read-only Information and List templates (next prayer, today's times, Ramadan imsak/iftar when relevant). No messaging, media browsing, maps, settings, or account flows appear in CarPlay.

Apple granted Driving Task (email 2026-12-03). `com.apple.developer.carplay-driving-task` is in [`ios/Runner/Runner.entitlements`](../ios/Runner/Runner.entitlements). [`RunnerDebug.entitlements`](../ios/Runner/RunnerDebug.entitlements) omits it, because Driving Task is granted per App ID and `com.ardeman.bedug.debug` does not have that grant. Still required once per App ID: enable **CarPlay Driving Task App** on `com.ardeman.bedug` in Certificates, Identifiers & Profiles, then regenerate (or let Xcode refresh) the provisioning profiles so device and App Store signing include the entitlement.

### Operator status (update as you go)

| Step | Status |
| --- | --- |
| Apple Driving Task request submitted | submitted 2026-12-02 |
| Apple entitlement granted | granted 2026-12-03 (Apple Developer email) |
| App ID `com.ardeman.bedug` Driving Task capability + new provisioning profile | done 2026-12-07 — **CarPlay Driving Task App** enabled on the App ID; signed Release device build embeds the entitlement and profile |
| Entitlements in repo | `carplay-driving-task` in Release (2026-12-07); Debug omits it so `com.ardeman.bedug.debug` can install (2026-12-20) |
| Play Console Android Auto / car app declared for review | reviewed 2026-12-10 on version code 12 (Auto launch crash); fixed `minCarApiLevel`; **1.0.2+14** uploaded to closed testing (alpha) 2026-12-10 via `tools/play_upload.py` — confirm Publishing overview / Auto re-review in Console |
| Weather car-app quality checklist signed off | self-audit 2026-12-02 (see below); Play still decides |
| Android Auto host allowlist | release uses library `hosts_allowlist_sample` (Google’s recommended production list); debug allows all for DHU |
| `androidx.car.app.minCarApiLevel` | must live under `<application>` meta-data — `AppInfo.retrieveMinCarAppApiLevel` ignores service meta-data (Play Auto launch crash on v12) |
| DHU smoke test | still operator-blocked (no device/AVD attached 2026-12-10); release merged manifest now has application `minCarApiLevel=1`. Re-run DHU on a physical phone with Play-updated Android Auto (developer mode → **Start head unit server**) before the next Play Auto upload |
| Store listing / screenshots claim car support | **blocked** until both categories approved |

### Google Play / Android Auto path

1. Keep the app’s category as **Weather** in the Car App Library manifest (`androidx.car.app.category.WEATHER` and `res/xml/automotive_app_desc.xml`).
2. In Play Console, declare the Android Auto experience when the release that includes the car module goes to review; paste the review notes below and point reviewers at the DHU checklist.
3. Measure against [weather car app quality](https://developer.android.com/docs/quality-guidelines/car-app-quality#weather). If Play rejects Weather for a prayer app, keep the prototype, document the rejection here, and either resubmit with a tighter justification or plan an Audio pivot only when Bedug has real adhan/Quran playback.

### Play Console review notes (paste)

> Bedug’s Android Auto surface is a read-only Weather-category Car App Library UI for glanceable Muslim prayer times at the user’s selected or GPS location: next prayer name, clock time, live countdown, today’s five times, and Ramadan imsak/iftar when the shared week has an active fast. Data comes from the same on-device `prayer_widget` cache as home-screen widgets (no networking while driving). Templates only (Pane + List); no maps, messaging, media browsing, settings, payments, ads, or account flows on the car display. Weather is the closest allowed driving category for location/time schedule glances because Play has no prayer-times car category. Package `com.ardeman.bedug`; test with Desktop Head Unit after opening the phone app once so the cache is written.

### Weather quality self-audit (Android Auto / Tier 2)

Against the Weather rows in [car app quality](https://developer.android.com/docs/quality-guidelines/car-app-quality#weather). Re-check on DHU before each Play car submission.

| ID | Bedug | Notes |
| --- | --- | --- |
| PC-1 | risk | Only prayer schedule on car; argue schedule glances under Weather, or expect category pushback |
| EP-1 / EP-2 | ok | Relaunch restores next-prayer pane from cache |
| SA-1 / ST-1 / AD-1 / IU-1 / NA-1 | ok | No animation, auto-scroll, ads, or car images |
| AC-1 | ok | ≤3 screens (next → today → optional Ramadan) |
| DR-1 / DR-2 / DR-3 | ok | Local cache; templates invalidate on a minute timer |
| VD-1 | ok | Default Car App Library chrome (no custom car theme) |
| VI-1 | n/a until needed | Car UI never sends the driver to the phone for permissions |
| IN-1 | ok | Car host posts no car notifications |
| PA-1 | ok | No purchases in car |
| WE-1 | **risk** | Guideline wants weather content; Bedug shows prayer times for a location. Document rejection if Play says no |
| WE-2 … WE-5 | n/a | No weather maps, legends, or forecast icons |
| MR-1 | n/a | No map surface |

### Android Auto host allowlist

Debug builds use `HostValidator.ALLOW_ALL_HOSTS_VALIDATOR` so DHU can connect. Release builds use `androidx.car.app.R.array.hosts_allowlist_sample` in [`BedugCarAppService.kt`](../android/app/src/main/kotlin/com/ardeman/bedug/car/BedugCarAppService.kt) — that array is the Car App Library’s recommended Google host digest list (despite the `_sample` name); there is no separate production resource in `androidx.car.app:app:1.7.0`.

### After approval (store copy)

Only then: add CarPlay / Android Auto lines to store descriptions and marketing screenshots, drop the “prototype / approval pending” wording from user-facing release notes where it only existed for the entitlement wait, and unlock any landing chapter that still hedges as a prototype. Until then, keep listing descriptions silent on car (see [`docs/releasing.md`](releasing.md)).

## Testing

### CarPlay Simulator (Xcode 27+)

Apple’s CarPlay Simulator no longer attaches to the **iOS Simulator**. It needs a physical iPhone on **USB** (wireless pairing is not enough; see Xcode 27.3 notes / FB23101450).

1. Plug in the iPhone with a cable, unlock it, Trust this computer, and enable Developer Mode if prompted.
2. Build and run Bedug on that iPhone (`flutter run -d <device-id>` or Xcode). Open the app once so `prayer_widget` is written to the App Group.
3. Open **Device Hub** (Xcode → Open Developer Tool → Device Hub, or it opens when you run).
4. Select the **physical** iPhone (not a simulator). **CarPlay Simulator** stays disabled on simulator rows.
5. Choose **Device → CarPlay Simulator**, or Control-click the device → **CarPlay Simulator**. Device Hub opens a CarPlay window; launch Bedug from the car home screen.
6. If the menu item is missing even with USB, download [Additional Tools for Xcode](https://developer.apple.com/download/all/?q=Additional%20Tools%20for%20Xcode), open **Hardware → CarPlay Simulator**, and connect the iPhone by cable.

Checklist: connect/disconnect, next prayer + countdown tick, today's list, Arabic locale, empty/expired cache shows refresh text, prayer transition updates the headline, Ramadan tab/pane when a fast is active in the cache, dark CarPlay appearance.

### Android Auto Desktop Head Unit (DHU)

1. Install DHU per [Android for Cars testing](https://developer.android.com/training/cars/testing/dhu) (`sdk/extras/google/auto/desktop-head-unit`).
2. Install/run Bedug on a phone or emulator; open the phone app once so `prayer_widget` is written.
3. In the **Android Auto** companion app: enable developer mode (tap Version until the toast says enabled), turn on **Unknown sources** if present, then overflow → **Start head unit server** (notification must stay up). Without that server, DHU prints `connected.` then `Failed to read from transport`.
4. Keep the device unlocked. `adb forward tcp:5277 tcp:5277` (or `adb emu redir add tcp:5277:5277` on an emulator), then start `desktop-head-unit` from the extras folder. Keep the DHU process’s stdin open (it exits when the terminal closes).
5. Same checklist as CarPlay: next/countdown, today list, Arabic, empty cache, prayer transition, Ramadan when present.

Emulator tip: keep the AVD in a long-lived shell (`block_until` / nohup-style); short agent shells that exit will tear down `qemu` with the process group. Windowed Pixel_9a was unstable here; headless `Pixel_XL` + `-gpu swiftshader_indirect` stayed up.

## Out of scope

Audio/Now Playing adhan, mosque POI/map, Android Automotive OS embedded apps, macOS/Windows/Linux car hosts.
