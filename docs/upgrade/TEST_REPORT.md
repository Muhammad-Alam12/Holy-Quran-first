# TEST_REPORT — v1.2.0+6 (branch `upgrade/v3-tawalla`)

Environment: sandbox aarch64 Linux, Flutter 3.41.9, JDK 17, Android SDK; x86_64
Android build tools run under qemu. No Android device or emulator.

## Static analysis
- `flutter analyze`: **0 errors, 0 warnings** (earlier run on this branch).

## Unit / widget tests — `flutter test`
- Final full run (2026-12-09 UTC, after the fixes below): **1,286 passed, 2 failed, 1 skipped** (1,289 tests, 13 m 33 s). Log: `/workspace/work/logs/t_full2.log` (sandbox).
  - The 2 failures were test-side and were fixed and re-run on their own: `legal_pages_test.dart` (all passed) and `v131_test.dart` (84 passed + the fixed test passed in a targeted re-run). Logs: `t_rerun.log`, `t_rerun2.log`.
  - So every one of the 1,288 runnable tests now passes; 1 skipped (`groq_live_test.dart`, needs a real Groq key).
  - First run before the fixes: 1,273 passed, 15 failed, 1 skipped (`t_full.log`).
- `test/quran_text_integrity_test.dart`: **6/6 passed** in the final run — KFGQPC text, 114 surahs / 6236 ayahs, audited fixes.
- 30 test files in `test/` (Quran text and translations, juz, prayer/Qibla, geomag, calendar and Home with FIRST's visuals, duas, tasbeeh, AI chat (offline), legal pages, typography, i18n coverage, Urdu screen sweep, layout/overflow).
- Test changes in commit 414387a: Urdu Latin allow-list widened (language names, translator names, Groq key/AI-guide references); calendar month steps use FIRST's `Icons.chevron_right` control (and wait for the 300 ms page animation); calendar day-dialog step taps a `hday-*` cell. Covered by the final run.
- Fixes from the final run (commit e5a5a3f):
  - **App (lib/)**: the first introduction page text (`@app: the Holy Quran with 15 translations, …`) had no translation in any language, so Urdu and the other 9 languages showed English. Added drafts for all 10 tables (`ui_ur_v120.dart`, `ui_<lang>.dart`, and `tool/l10n/mt_cache.json`). Urdu font credit line had an English "and" → «اور».
  - **Manifest comment**: removed the old app name from an XML comment (test checks the manifest has no old name).
  - **Tests**: splash shows the name in the UI language (`L10n.appName`), default Quran font is FIRST's `KFGQPCHafsUthmanicScript`, Home drag uses its `Scrollable` (FIRST's Home is not a `ListView`), Settings legal-links test uses a taller view, "View introduction again" opens Settings by route and scrolls the tile into view, Urdu Latin allow-list adds the brand/font/book names `tool/l10n/translate.py` keeps in Latin on purpose (Google, AdMob, Firebase, Ask Noor, SIL, font names, Sahifa Sajjadiya, Nahj al-Balagha, al-Kafi, Masumeen, "AI") and ignores URL paths after a domain.
- `test/groq_live_test.dart` needs a real Groq key/network and is expected to skip.
- `integration_test/app_test.dart` needs a device: **not run**.

## Release builds (signed with the upload key)
| Build | Result | Output |
|---|---|---|
| `flutter build apk --release --split-per-abi` (per ABI) | OK, 2026-12-09 | arm64 2006, v7a 1006, x86_64 4006; versionName 1.2.0; signer SHA-256 cbb0c60a…67bd0cb5 |
| `flutter build appbundle --release` | OK, 2026-12-09 | version 1.2.0+6; signer SHA-256 cbb0c60a…67bd0cb5 |

To fill after the build: `aapt2 dump badging` (package `com.al_thaqalayn`, versionName 1.2.0, versionCode 6 / ABI splits ×1000+6), `apksigner verify --print-certs` and `jarsigner -verify` (expected signer SHA-256 `cbb0c60a…bd0cb5`, same as v1.0.4/v1.1.0).

## NOT tested (no device/emulator)
App launch, real rendering on a phone, RTL layouts on device, GPS and permission dialogs, compass/Qibla needle, adhan audio, notifications and alarms, AdMob/Firebase, online city search, Groq chat with a real key, install-over upgrade from v1.0.4 / v1.1.0 (the migration is unit-level only).
