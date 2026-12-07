# LIMITATIONS — read before release

## Must decide before publishing
1. **Tanzil translation licence**: non-commercial only; FIRST shows AdMob ads. Get permission, drop ads, or swap translations (TRANSLATIONS.md).
2. **Mafatih Urdu** in the dua library has no stated licence — confirm permission.
3. **UI translations are machine-drafted** — native review for all 9 non-English locales.
4. Branch is a **draft PR only**: not merged to `main`, not uploaded to Google Play.

## Not tested
- No run on a physical device or emulator (sandbox is aarch64 Linux without an Android emulator). GPS, permission dialogs, compass/Qibla needle, azan/alarm audio, notifications, AdMob, Firebase Remote Config, online city search, RTL layouts and long-text overflow were **not exercised at runtime**. Only `flutter analyze` (0 errors, 36 warnings), 28 unit tests and release builds were run.
- Upgrade-in-place from v1.0.4 (settings migration) is covered by a unit test for the translation code only, not by an actual install-over test.
- No before/after screenshots (no device/emulator; golden tests would need font setup and were not attempted).

## Not transferred from SECOND
Masumeen biographies, monthly amal, Nahj al-Balagha / al-Kafi library (8.6 MB), AI chat (requires a Groq API key — cannot ship a key in an app), text-to-speech, global search, onboarding, SECOND's event explanations with sources, SECOND's UI.

## Known gaps
- 19 hard-coded strings remain (L10N_AUDIT.md).
- 11:41 imala mark left as in v1.0.4 (QURAN_AUDIT.md).
- Hijri date uses FIRST's own calculation with a day offset (per-country default, South Asia −1, and an online daily sync with the Aladhan API when coordinates are known — existing v1.0.4 behaviour, not re-verified). It is not tied to local moon sighting announcements.
- Prayer methods: only the two Shia methods (Jafari/Qum, Tehran) plus minute adjustments; Sunni methods from SECOND not added (by design).
- Online city search depends on the free Open-Meteo geocoding API; offline list has 83 cities.
- 36 analyzer warnings (unused imports, one unused variable) remain; harmless but worth a cleanup commit.
- No universal APK was built (the AAB and the three split APKs were).

## Build provenance
The APKs and AAB were built from commit b429b35. The later docs commit only adds `docs/upgrade/` and changes test files (`test/`), which are not part of the app, so the artifacts match the app code on the branch head. Artifacts are not committed to git (kept in the sandbox at `/workspace/work/release/`).
