# Transfer checklist — SECOND (Tawalla / shia_companion v1.4.1, read-only) → FIRST (com.al_thaqalayn v1.0.4)

Inspection date: 2026-12-07. SECOND inspected read-only at commit `1a532ad` (main). FIRST inspected at tag `v1.0.4-original`.

## FIRST — architecture as found
- Flutter, `provider` state management, `MaterialApp(home: SplashScreen)`; navigation with `Navigator.push`.
- Screens: Splash, Home (title, prayer carousel, Quick Access grid, next event card, banner ad), Quran (Surah/Parah tabs, Surah reader, Juz reader, audio via just_audio), Duas (collections, daily duas, day-wise duas, famous duas, Taqeebat, Ziyarat, favorites), Tasbih (Tasbih Fatima + unlimited), Qibla (flutter_compass), Jafari calendar (Hijri grid + 51 Shia events), Prayer times (own Jafari/Qum calculation: Fajr 16°, Maghrib 4°, Isha 14°; custom alarms; azan via `alarm`), Settings.
- Data: Quran JSON per surah, duplicated into 10 language folders (Arabic + transliteration repeated in each, 37 MB); dua/ziyarat JSON (≈40 files); Firebase (remote config for ad ids), AdMob.
- Persistence: SharedPreferences (favorites, fonts, translation language `language`, azan toggles, prayer location cache, alarms).
- Found defects in the original source: `lib/main.dart` used `AdManager` without importing it (the tagged source did not compile); `lib/utilities/hijri_date_helper.dart` calls a missing method (file is unused); default location hard-coded to Islamabad; prayer times always use the device time zone; no localization (all UI strings hard-coded English, some Urdu/Arabic).

## SECOND — features found (read-only)
| SECOND feature | Content / source | In FIRST already? | Decision |
|---|---|---|---|
| Dua & Ziyarat library: 418 texts (Sahifa 76, Ziyarat 72, Ramadan 58, Salat 54, Famous 49, Dhu al-Hijja 30, Daily 26, Rajab 20, Sha'ban 14, Muharram/Eids 12, Week 7) with Arabic, transliteration, English, Urdu, per-line Urdu source, references (`assets/duas/index.json`, `texts/*.json`, `data/SOURCES.md`) | Ahlul Bayt Treasures (MIT), duas.pro, duas.org, Mafatih Urdu (Najafi et al. via mafatih.duas.co), fzic.org | Partially (≈40 texts) | **Transfer** as an additional "Mafatih Library" collection inside FIRST's existing Duas screen; FIRST's own duas kept untouched |
| Curated dua collections (`collections.json`) | same | No | Transfer (used as library sections) |
| Tasbeeh presets (Fatima, Salawat, Istighfar, Tahlil, Hawqala, Subhan Allah wa bihamdihi, al-'Afw, Faraj), targets 33/34/100/1000/∞, custom tasbeeh, saved progress | SECOND code constants | Partially (Fatima + unlimited, no persistence) | **Transfer** presets/targets/custom/persistence into FIRST's existing Tasbih "Dhikr" tab |
| Qibla (great-circle bearing, magnetic declination model `geomag.dart`) | code | Yes (compass + bearing) | Keep FIRST's; feed it the selected location |
| Prayer methods (Jafari, Tehran, Karachi, MWL, ISNA, Egypt, Makkah) + per-prayer adjustments | code | Jafari only | **Transfer** Jafari + Tehran (the two Shia methods) + minute adjustments |
| Manual city list (offline) + GPS location service | `cities.dart` | GPS only | **Transfer** offline city list (extended with time zones) + online city search |
| Shia events with explanations and source URLs (`shia_events.json`) | wikishia, duas.org | 51 events without descriptions | Keep FIRST's 51 events (localized); SECOND explanations not merged (see limitations) |
| Masumeen biographies, monthly amal, Nahj al-Balagha / al-Kafi library (8.6 MB), AI chat (Groq key), TTS, global search, onboarding | various | No | **Not transferred** (size budget / API key / scope; see limitations) |
| Quran translations | en (Sahih), ur (Maududi) only | FIRST already has more | Not needed; FIRST gets Tanzil datasets instead |
| UI (theme, colors, fonts, widgets) | — | — | **Not copied** (spec §8B) |

## Work items in FIRST (status tracked in features_implemented.md)
1. Fix compile error (missing import) — minimal.
2. Quran: deduplicate data, audit Arabic, 10+ Tanzil translations with attribution, selector + multi-translation in the reader.
3. Location system (GPS / manual / saved / permission states / city time zone), Jafari + Tehran, adjustments.
4. Duas library from SECOND.
5. Tasbih presets/targets/custom/persistence.
6. App-wide l10n (gen-l10n, 10 locales, RTL), language selector in Settings.
7. Size/startup optimization (R8, shrink, asset compression, deferred init).
8. Version 1.1.0+5, analyze/test/build, reports.
