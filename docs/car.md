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

After Apple grants the entitlement: enable Driving Task on App ID `com.ardeman.bedug`, regenerate the provisioning profile, and keep `com.apple.developer.carplay-driving-task` in [`ios/Runner/Runner.entitlements`](../ios/Runner/Runner.entitlements).

### Operator status (update as you go)

| Step | Status |
| --- | --- |
| Apple Driving Task request submitted | not submitted |
| Apple entitlement granted | — |
| App ID `com.ardeman.bedug` Driving Task capability + new provisioning profile | — |
| Play Console Android Auto / car app declared for review | not submitted |
| Weather car-app quality checklist signed off | — |
| Android Auto production host allowlist (see below) | still sample |
| Store listing / screenshots claim car support | **blocked** until both categories approved |

### Google Play / Android Auto path

1. Keep the app’s category as **Weather** in the Car App Library manifest (`androidx.car.app.category.WEATHER` and `res/xml/automotive_app_desc.xml`).
2. In Play Console, declare the Android Auto experience when the release that includes the car module goes to review; point reviewers at the DHU checklist below.
3. Review notes should explain: glanceable prayer times and countdown from on-device schedule data (same cache as home-screen widgets); no maps, messaging, media browsing, settings, or account flows; Weather is the closest allowed category for location/time schedule glances.
4. Measure against [weather car app quality](https://developer.android.com/docs/quality-guidelines/car-app-quality#weather). If Play rejects Weather for a prayer app, keep the prototype, document the rejection here, and either resubmit with a tighter justification or plan an Audio pivot only when Bedug has real adhan/Quran playback.

### Android Auto host allowlist

Debug/profile builds use `HostValidator.ALLOW_ALL_HOSTS_VALIDATOR`. Release builds currently allow the Car App Library **sample** host list (`hosts_allowlist_sample` in [`BedugCarAppService.kt`](../android/app/src/main/kotlin/com/ardeman/bedug/car/BedugCarAppService.kt)). Before shipping Android Auto broadly, replace that with Google’s production host allowlist resource (or an explicit production list), then re-check on DHU and a real head unit.

### After approval (store copy)

Only then: add CarPlay / Android Auto lines to store descriptions and marketing screenshots, drop the “prototype / approval pending” wording from user-facing release notes where it only existed for the entitlement wait, and unlock any landing chapter that still hedges as a prototype. Until then, keep listing descriptions silent on car (see [`docs/releasing.md`](releasing.md)).

## Testing

### CarPlay Simulator (Xcode)

1. Open Bedug once on the simulated iPhone so `prayer_widget` is written to the App Group.
2. I/O → External Displays → CarPlay (or Window → CarPlay if available).
3. Checklist: connect/disconnect, next prayer + countdown tick, today's list, Arabic locale, empty/expired cache shows refresh text, prayer transition updates the headline, Ramadan tab/pane when a fast is active in the cache, dark CarPlay appearance.

### Android Auto Desktop Head Unit (DHU)

1. Install DHU per [Android for Cars testing](https://developer.android.com/training/cars/testing).
2. `adb forward tcp:5277 tcp:5277`, start DHU, launch Bedug on the phone/emulator.
3. Same checklist as CarPlay: next/countdown, today list, Arabic, empty cache, prayer transition, Ramadan when present.

## Out of scope

Audio/Now Playing adhan, mosque POI/map, Android Automotive OS embedded apps, macOS/Windows/Linux car hosts.
