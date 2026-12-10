# Google Play Console (Bedug)

Paste pack for listing, murattal foreground service, and Data safety. Listing files live under `store/google_play/`. Release notes: `scripts/store_release_notes.py`.

## CLI upload (closed testing)

Same pattern as Bilah Aksara: ADC via `gcloud`, then [`tools/play_upload.py`](../tools/play_upload.py) (Android Publisher API). One-time auth and quota project `pamer-studio` are documented in that script’s docstring. Credentials live in gitignored `.secrets/play-adc.json`.

```bash
flutter build appbundle --release
# venv with google-api-python-client + google-auth, then:
python3 tools/play_upload.py \
  --aab build/app/outputs/bundle/release/app-release.aab \
  --name "1.0.2+14 closed" \
  --notes store/google_play/release_notes/1.0.2.txt \
  --track alpha \
  --status completed
```

Closed testing uses the **alpha** track. After upload, send the change for review from **Publishing overview** if Play still shows a pending policy item.

## Listing (App content / Store presence)

Default language is Indonesian. Paste from the matching locale folder:

| Field | Limit | Source |
| --- | --- | --- |
| App name | 30 | `store/google_play/<locale>/title.txt` |
| Short description | 80 | `store/google_play/<locale>/short_description.txt` |
| Full description | 4000 | `store/google_play/<locale>/full_description.txt` |
| Release notes | 500 | `store/google_play/release_notes/<version>.txt` (one file, all locales) |

Short descriptions are already ≤80 characters. Graphics: `store/render.sh` → feature graphic and phone screenshots under each locale.

## Foreground service: media playback

Manifest already declares `FOREGROUND_SERVICE_MEDIA_PLAYBACK` and `AudioService` with `foregroundServiceType="mediaPlayback"` for murattal and full azan playback (`audio_service`).

In Play Console → **App content** → **Foreground service permissions** (wording varies), declare **Media playback** for Bedug:

**Use case:** Media playback  

**Description (paste):**

```text
Bedug uses the mediaPlayback foreground service for two user-started audio features: (1) Quran murattal (recitation) from the reader with lock-screen / notification media controls, and (2) optional full Makkah or Madinah azan that the user enables per prayer time, started at the prayer alert with the same media controls so they can stop it. The service runs only while that audio is playing. Short prayer notification tones do not use this foreground service.
```

If Play asks for a demo video, record both: open Quran → play murattal → leave the app → show the media notification; and enable Makkah/Madinah azan → trigger or wait for a prayer alert → show full azan media controls.

## Data safety

Policy: https://bedug.ardeman.com/privacy/ (and locale variants). Approximate answers for the form:

| Topic | Answer |
| --- | --- |
| Collects personal info? | Yes (see rows below) |
| Account / sign-in | No |
| Encrypted in transit | Yes (HTTPS where anything leaves the device) |
| Users can request deletion | Data is on-device; uninstall deletes it. No Bedug account to delete. |
| Independent security review | No |

**Data types**

| Type | Collected? | Shared? | Purpose | Optional? | Ephemeral? |
| --- | --- | --- | --- | --- | --- |
| Approximate location | Yes | Yes — device geocoding (Google on Android) for the city label; when Nearby mosques is opened, coordinates go to bedug.ardeman.com then Overpass | App functionality (prayer times, Qibla, nearby mosques) | Yes (user can pick a city instead of GPS) | Not retained on Bedug servers beyond serving the mosques request |
| Precise location | Yes | Same as approximate when GPS is used | Same | Yes | Same |
| App interactions / in-app search | No analytics SDK | — | — | — | — |
| Audio files | User may download murattal into private app storage | No | App functionality | Yes | On device until user deletes |
| Purchase history | Play Billing only; Bedug stores a local “given” flag after a successful infaq | Handled by Google Play | App functionality | Yes | Local flag on device |

Do **not** declare ads, advertising ID, crash logs, or analytics — Bedug has none.

**Permissions reminder:** location (optional city mode), notifications, exact alarms (Android), internet (murattal stream, mosques, gold price, updates), foreground service media playback.

## After filling

Submit the declarations with the release that includes murattal background audio. Keep this file in sync when privacy or permissions change; update every `site/i18n/*/privacy` too.
