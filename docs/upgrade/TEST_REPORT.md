# TEST_REPORT — v1.2.0+6 (branch `upgrade/v3-tawalla`)

Environment: sandbox aarch64 Linux, Flutter 3.41.9, JDK 17, Android SDK; x86_64
Android build tools run under qemu. No Android device or emulator.

## Static analysis
- `flutter analyze`: **0 errors, 0 warnings** (earlier run on this branch).

## Unit / widget tests — `flutter test`
- Final full run: **pending final run** (passed / failed / skipped: _pending_). Log path: _pending_.
- `test/quran_text_integrity_test.dart`: **25/25 passed** (earlier run) — KFGQPC text, 114 surahs / 6236 ayahs, audited fixes.
- 30 test files in `test/` (Quran text and translations, juz, prayer/Qibla, geomag, calendar and Home with FIRST's visuals, duas, tasbeeh, AI chat (offline), legal pages, typography, i18n coverage, Urdu screen sweep, layout/overflow).
- Test changes in this commit: Urdu Latin allow-list widened (language names, translator names, Groq key/AI-guide references); calendar month steps use FIRST's `Icons.chevron_right` control (and wait for the 300 ms page animation); calendar day-dialog step taps a `hday-*` cell. These edits were **not run** before committing (a release build was using the sandbox); they are covered by the pending final run.
- `test/groq_live_test.dart` needs a real Groq key/network and is expected to skip.
- `integration_test/app_test.dart` needs a device: **not run**.

## Release builds (signed with the upload key)
| Build | Result | Output |
|---|---|---|
| `flutter build apk --release --split-per-abi` | _pending final run_ | _pending_ |
| `flutter build appbundle --release` | _pending final run_ | _pending_ |

To fill after the build: `aapt2 dump badging` (package `com.al_thaqalayn`, versionName 1.2.0, versionCode 6 / ABI splits ×1000+6), `apksigner verify --print-certs` and `jarsigner -verify` (expected signer SHA-256 `cbb0c60a…bd0cb5`, same as v1.0.4/v1.1.0).

## NOT tested (no device/emulator)
App launch, real rendering on a phone, RTL layouts on device, GPS and permission dialogs, compass/Qibla needle, adhan audio, notifications and alarms, AdMob/Firebase, online city search, Groq chat with a real key, install-over upgrade from v1.0.4 / v1.1.0 (the migration is unit-level only).
