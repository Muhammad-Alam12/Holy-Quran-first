# TEST_REPORT — v1.1.0+5 (branch upgrade/v2-features)

Environment: sandbox aarch64 Linux, Flutter 3.41.9 (Dart 3.x), JDK 17, Android SDK build-tools 35.0.0; x86_64 Android build tools run under qemu. No Android device or emulator was available.

## Static analysis
- `flutter analyze`: **0 errors**, 36 warnings, 233 infos (269 issues) on the whole project; `test/` has no issues. The 36 warnings are almost all unused imports plus one unused local variable — none block compilation, but they should be cleaned up. For comparison, the v1.0.4 source gave 3 errors (it did not compile), 33 warnings, 301 issues. Log: `/workspace/work/logs/final_analyze.log`. Note: earlier notes called the analysis "clean"; precisely, it is error-free, not warning-free.

## Unit tests — `flutter test`: **28 / 28 passed** (final run 2026-12-07, log `/workspace/work/logs/final_test.log`)
| File | What it checks |
|---|---|
| test/quran_data_test.dart (+ fixture `test/fixtures/quran_v104_fingerprint.json`) | 114 surahs, ayah counts match the index, 6236 ayahs; transliteration aligned; every bundled Tanzil translation has 6236 aligned non-empty ayahs; Arabic equals v1.0.4 except the 3 audited corrections; legacy language codes migrate to a translation id; the 10 required translation languages are bundled |
| test/prayer_qibla_test.dart | no location → no fabricated times; Tehran method within 2 min of `adhan_dart` for several cities/dates; Jafari prayer order (Fajr < Sunrise < Dhuhr < Asr < Sunset < Maghrib < Isha); a manual adjustment shifts only that prayer; Qibla great-circle bearing from coordinates |
| test/l10n_test.dart | all 10 ARB files have exactly the English keys; supported locales are exactly the 10 UI languages |
Fix made in this step: after the v1.0.4 chapter files were removed from the bundle, the "Arabic equals v1.0.4" test had silently become *skipped* (27 pass + 1 skip). It now compares against a per-surah fingerprint generated from tag `v1.0.4-original` plus the old/new text of the 3 corrections, and runs again (28/28). A deliberate one-surah mismatch was confirmed to make it fail. An independent Python check against the tag also found exactly 3 differing ayahs (2:72, 37:164, 41:47).

The original `test/widget_test.dart` (Flutter counter template, never matched this app) was renamed to `legacy_widget_test.dart.txt`.

## Release builds (signed with the upload key)
| Build | Result | Output |
|---|---|---|
| `flutter build apk --release --split-per-abi` | ✅ EXIT 0 (~44 min) | arm64-v8a 54,423,640 B; armeabi-v7a 52,185,138 B; x86_64 56,981,631 B |
| `flutter build appbundle --release` | ✅ EXIT 0 (~23 min) | 77,296,304 B (77.30 MB), all three ABIs |

### Verification of the built artifacts
- `aapt2 dump badging`: package `com.al_thaqalayn`, versionName `1.1.0`; versionCode 2005 (arm64-v8a), 1005 (armeabi-v7a), 4005 (x86_64) — Flutter's split-per-abi convention of ABI×1000 + 5 (v1.0.4's arm64 split was 2004); AAB base manifest: package `com.al_thaqalayn`, versionCode **5**, versionName **1.1.0** (read from the proto manifest; bundletool was not available as a runnable jar). targetSdk 36.
- `apksigner verify --print-certs`: all three APKs verify (v2 scheme); signer `CN=alma, OU=risewave, O=rise, L=islamabad, ST=punjab, C=92`, certificate SHA-256 `cbb0c60ab49cca5a2e2b723769d767228a5b8e0e50677bf8256a786367bd0cb5` = the SHA-256 of `upload-keystore.jks` (from `keytool`), and the same signer as the v1.0.4 baseline build.
- AAB: `jarsigner -verify` → "jar verified" (only the usual warnings for a self-signed upload key without timestamp); `keytool -printcert -jarfile` → same signer, SHA-256 `CB:B0:C6:0A:…:BD:0C:B5` = upload keystore.
- Not built: a universal (fat) APK — skipped for time; the AAB covers all ABIs.

## NOT tested (no device/emulator)
App launch, every screen's rendering, navigation, RTL layouts, long-text overflow in each language, Arabic font joining on device, Quran audio playback, azan/alarm/notification delivery, GPS and permission dialogs (granted/denied/denied-forever/approximate), compass sensor/Qibla needle, online city search, Firebase/AdMob, in-place upgrade from the Play v1.0.4 install. These must be checked on a real phone before release — nothing above claims they work.

## Screenshots
No before/after screenshots: no device or emulator was available, and golden widget tests would need app fonts/assets wired into the test harness, which was not attempted.
