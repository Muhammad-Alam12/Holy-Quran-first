# LIMITATIONS — read before release (v1.2.0)

## Must decide before publishing
1. **Tanzil translation licence**: non-commercial only, while the app shows AdMob ads. Get permission, drop ads, or swap translations (TRANSLATIONS.md).
2. **Mafatih Urdu** (mafatih.duas.co) in the dua library and A'maal has no stated licence — confirm permission.
3. **UI translations are machine-drafted** for ar, fa, hi, bn, id, tr, fr, es, ml and for Urdu strings Tawalla's reviewed tables lack — native-speaker review needed.
4. **App-written Urdu dua lines** (179 texts, `"us": "hark"`) are shipped and labelled as written for the app, not a published translation; decide whether to keep them.
5. Branch is local only: **not pushed**, not merged, not uploaded to Google Play.

## Not tested
- No physical device or emulator: **GPS, compass/Qibla, adhan audio, notifications/alarms, ads, RTL layouts** (and Firebase, online city search, real Groq chat) were not exercised at runtime. Only `flutter analyze`, unit/widget tests and release builds (TEST_REPORT.md).
- Upgrade-in-place from v1.0.4 / v1.1.0 not tested by an actual install-over.

## Migration gaps
`lib/first/migration_v1x.dart` carries over language, Quran translation, font sizes, translation/transliteration switches, Hijri adjustment, location, calculation method, prayer offsets and the azan switch. **Not migrated:** FIRST **dua favourites** and FIRST **manual alarms** (Tawalla's dua library and alarm system use different ids) — users must re-add them.

## Other known gaps
- **AI chat requires the user's own Groq API key**; no key ships with the APK. Without a key the AI guide only shows setup instructions. Requests go to Groq (stated in the privacy page).
- **Amiri font version** bundled in `assets/fonts/` differs slightly from Google Fonts' current Amiri; glyph metrics may differ marginally from Google's copy.
- Hijri date is calculated plus a manual adjustment (Settings only, −2…+2); it is not tied to local moon-sighting announcements.
- Calendar/Home keep FIRST's visuals over Tawalla's logic; visual parity with v1.1.0 was checked only in widget tests, not on a device.
- Test edits in the v1.2.0 test commit were made while a release build occupied the sandbox and were not run before committing; see TEST_REPORT.md.
