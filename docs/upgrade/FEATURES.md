# FEATURES — Al-Thaqalayn v1.2.0+6

Branch `upgrade/v3-tawalla`. Base of the code: **Tawalla** (SECOND, read-only source).
Kept from **FIRST** (v1.1.0): package `com.al_thaqalayn`, app name, upload signing key,
Home and Calendar look, the audited Quran text, the Tanzil translation set, AdMob +
Firebase (Realtime Database ad config) and FIRST's tile artwork.

Status legend: **unit/widget-tested**, **implemented (not device-tested)**.
Nothing here was run on a phone or emulator (see LIMITATIONS.md).

## Where each part comes from
| Area | Logic / data | Visuals | Notes |
|---|---|---|---|
| App architecture (GetX routes, bindings, services, settings, notifications) | Tawalla | Tawalla | `lib/app`, `lib/core`, `lib/features` |
| Home | Tawalla (`HomeController`: Hijri/Gregorian date, next prayer, prayer carousel, quick access) | **FIRST** (header, date card, prayer card, tile grid and artwork) | A new **"More"** tile section is appended *under* FIRST's tiles in FIRST's tile style (nothing above it moves): Prayer Times, A'maal by month, 14 Masumeen, Library, Bookmarks, Search, AI guide, My alarms, Saved |
| Calendar | Tawalla (`JafariCalendarController`, Tawalla's Shia events data, Hijri adjustment) | **FIRST** (brown header card with Arabic month name, Hijri + Gregorian range, chevron month navigation, day grid, event list) | Rewritten as `lib/features/calendar/jafari_calendar_page.dart`; day cells keyed `hday-<month>-<day>`; legend labels the night-time occasions **"Nights"**. The Hijri adjustment is **only in Settings** ("Hijri date adjustment (moon sighting)", −2…+2 days); the calendar, Home and A'maal pages follow it |
| Quran reader | Tawalla reader (surah list, juz, search, bookmarks, reading position, font sizes, translation/transliteration switches) | Tawalla | Arabic text is **FIRST's audited KFGQPC Uthmani Hafs** (114 surahs / 6236 ayahs, 3 audited fixes, see QURAN_AUDIT.md); translations are FIRST's **15 Tanzil** files (TRANSLATIONS.md) |
| Duas & Ziyarat, A'maal by month, 14 Masumeen, Library (Nahj al-Balagha, hadith), Tasbeeh, Qibla, Prayer times, Alarms, Search, Onboarding | Tawalla | Tawalla | |
| AI guide ("Ask Noor") | Tawalla | Tawalla | Groq chat; **no key ships** — the user enters their own free Groq API key in AI settings (stored only on the phone) |
| Ads / Firebase | FIRST (`lib/first/ad_manager`, `lib/first/app_bootstrap.dart`) | FIRST banner/interstitial | Initialisation after first frame |
| Fonts | Google Fonts (Lato, Playfair Display) **bundled** under `assets/google_fonts/`; Amiri / Amiri Quran under `assets/fonts/` | | No runtime font fetching; the Google Fonts privacy sentence was removed from the privacy page |
| Interface languages | Tawalla's reviewed Urdu + generated tables | | 11 languages, see UI_LANGUAGES.md |

## Settings migration from v1.0.x / v1.1.0
`lib/first/migration_v1x.dart` (`FirstMigration.run`, once, flag `first_migration_v120`)
runs before any service reads SharedPreferences and copies FIRST's values into the
new keys only where the new key is not set yet (old keys are left, so a downgrade
still works):
- interface language (`app_locale`, only if supported),
- Quran translation (v1.1.0 Tanzil id or v1.0.x language code → Tanzil id),
- Arabic and translation font sizes,
- show-translation / show-transliteration switches,
- Hijri adjustment (clamped to −2…+2),
- prayer location (lat/lng are the same keys), its label and GPS/manual source (and skips the first-run location prompt),
- calculation method,
- per-prayer minute offsets (clamped to ±30),
- azan on/off switch.

Not migrated: FIRST dua favourites and FIRST manual alarms (different ids in Tawalla's systems; LIMITATIONS.md).

## Other changes in this version
- Home date/prayer card overflow at large text sizes fixed.
- Tests adapted to FIRST's Home/Calendar/Quran data (calendar tests navigate with FIRST's `Icons.chevron_right` control and tap `hday-*` cells).
- `tool/l10n/` scripts to regenerate the UI translation tables.
