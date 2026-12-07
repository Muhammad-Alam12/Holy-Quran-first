# SIZE_REPORT — before vs after

All builds: Flutter 3.41.9, `--release`, signed with the upload key, built in the same sandbox on 2026-12-07.
**Before** = tag `v1.0.4-original` source + the one-line missing-import fix needed to compile (worktree commit ff8b447; the extra WIP asset folders in that commit are not listed in its `pubspec.yaml`, so they are not bundled). Only the arm64-v8a split was built for the baseline (each build takes ~40 min under emulation).

| Artifact | Before (v1.0.4) | After (v1.1.0+5) | Change |
|---|---|---|---|
| APK arm64-v8a | 76,251,753 B (76.25 MB) | 54,423,640 B (54.42 MB) | −21,828,113 B (−28.6 %) |
| APK armeabi-v7a | not measured | 52,185,138 B (52.19 MB) | — |
| APK x86_64 | not measured | 56,981,631 B (56.98 MB) | — |
| AAB (all ABIs) | not measured | 77,296,304 B (77.30 MB) | — |

(MB = 10^6 bytes.) Google Play download size from an AAB is smaller than any APK above because Play serves one ABI and compresses; it was not measured here. The Play Console numbers for v1.0.4 were not available, so no Play-side "before" figure is given.

## Where the arm64 bytes went (compressed size inside the APK)
| Part | Before | After |
|---|---|---|
| Quran data (`quran_data`) | 12.15 MB | 5.67 MB |
| Home tiles (`home`) | 11.85 MB | 0.55 MB |
| Images (`images`) | 8.03 MB | 2.50 MB |
| Azan audio (`audio`) | 5.20 MB | 3.96 MB |
| Android resources (`res`, incl. notification sound) | 5.51 MB | 5.02 MB |
| Dart AOT code (`libapp.so`) | 15.86 MB | 17.30 MB (+ new features, 10 UI languages) |
| Flutter engine (`libflutter.so`) | 11.32 MB | 11.32 MB |
| Java/Kotlin dex | 3.51 MB | 3.74 MB |
| Mafatih library (new) | — | 1.77 MB |

## What was optimised
1. **Quran data de-duplicated**: the same Arabic + transliteration was stored in 11 folders (37 MB raw). Now one gzip Arabic file (KFGQPC Hafs) + one gzip transliteration + 15 gzip Tanzil translations loaded lazily.
2. **Unused images removed from the bundle** (moved to `design/unused_assets/`, kept in git): duplicate/padded home tiles, unused compass/qibla/background variants.
3. **Visually-lossless image compression** of the remaining PNGs; Qibla image converted to WebP.
4. **Audio**: azan and notification sounds re-encoded from MP3 (5.2 MB) to AAC `.m4a` (3.96 MB each).
5. **R8 code shrinking + resource shrinking** enabled with keep rules for Firebase, AdMob, local notifications and alarm (`android/app/proguard-rules.pro`, `res/raw/keep.xml`).
6. **Startup**: Firebase, Remote Config, AdMob and notification-plugin initialisation (previously awaited before `runApp`, up to 10 s offline) deferred until after the first frame (`lib/services/app_bootstrap.dart`). Startup time was **not measured** on a device.

## Not done
- No per-ABI before figures for armeabi-v7a / x86_64 and no before AAB.
- No on-device startup timing or memory measurement.
