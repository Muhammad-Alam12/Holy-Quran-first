# FEATURES — Al-Thaqalayn (FIRST, `com.al_thaqalayn`) v1.1.0 (versionCode 5)

Branch `upgrade/v2-features` of Muhammad-Alam12/Holy-Quran-first. Baseline: tag `v1.0.4-original` (commit 082f071, as published on Google Play).
The reference app (SECOND, Muhammad-Alam12/holy-quran, commit 1a532ad) was only read; nothing in it was changed.
FIRST's existing UI, colours, fonts, screens and navigation were kept; new features were added inside the existing screens.

Status legend: **implemented + unit-tested**, **implemented (not device-tested)**, **not done**.

## Quran
| Feature | Status |
|---|---|
| One shared Arabic text (KFGQPC Uthmani Hafs, 114 surahs / 6236 ayahs) instead of the same Arabic repeated in 10 language folders (37 MB removed) | implemented + unit-tested |
| 3 audited Arabic corrections (2:72, 37:164, 41:47) — see QURAN_AUDIT.md | implemented + unit-tested |
| 15 Tanzil translations (12 for the 10 required languages + Spanish, plus ru/sv/zh kept for existing users), verbatim, gzip, loaded lazily | implemented + unit-tested (alignment 6236/6236 each) |
| Translation selector in the Quran reader (surah and juz), multiple translations at once, saved preference, reading position kept on change | implemented (not device-tested) |
| Translator name + Tanzil source link shown under each translation | implemented (not device-tested) |
| v1.0.x stored language code (`ur`, `en`, …) migrated to a translation id | implemented + unit-tested |
| RTL/LTR per translation (ur, fa RTL) | implemented (not device-tested) |

## Duas & Ziyarat
| Feature | Status |
|---|---|
| FIRST's own ~40 duas/ziyarat/taqeebat kept untouched | kept |
| "Mafatih Library": 418 texts transferred from SECOND (Sahifa 76, Ziyarat 72, Ramadan 58, Salat 54, Famous 49, Dhu al-Hijja 30, Daily 26, Rajab 20, Sha'ban 14, Muharram/Eids 12, Week 7) with Arabic, transliteration, English, Urdu where sourced, references | implemented (not device-tested) |
| 1,460 Urdu lines in 179 texts that SECOND marked as AI-authored ("hark") removed; those lines fall back to English | done (data script `data/build_dua_library.py`, audit `data/dua_library_urdu_audit.json`) |

## Tasbih
| Feature | Status |
|---|---|
| Presets: Tasbih Fatima, Salawat, Istighfar, Tahlil, Hawqala, Subhan Allah wa bihamdihi, al-'Afw, Faraj | implemented (not device-tested) |
| Targets 33 / 34 / 100 / 1000 / unlimited, custom dhikr, progress saved across restarts | implemented (not device-tested) |

## Location, prayer times, Qibla, calendar
| Feature | Status |
|---|---|
| GPS location after permission; handles services off, denied, denied forever, unavailable, approximate (reduced accuracy) | implemented (not device-tested) |
| Manual location: offline list of 83 cities with IANA time zones + online city search (Open-Meteo geocoding, GeoNames CC BY 4.0) | implemented (not device-tested; online search needs network) |
| Selected city/country saved and shown on prayer and Qibla screens; no hard-coded default coordinates; no times shown until a location exists | implemented; "no fabricated times" unit-tested |
| Prayer times computed in the selected city's time zone (not the device zone) | implemented (not device-tested) |
| Shia methods: Jafari/Qum (Fajr 16°, Maghrib 4°, Isha 14°) and Tehran (17.7°, 4.5°, 14°) + per-prayer minute adjustments | implemented + unit-tested (Tehran within 2 min of adhan_dart; order checks; adjustment isolation) |
| Qibla bearing from selected coordinates (great circle) | implemented + unit-tested (bearing); compass not device-tested |
| Hijri calendar + 51 Shia occasions (FIRST's own), localized; Hijri day offset by country (South Asia −1) | existing feature, localized; not device-tested |

## App-wide
| Feature | Status |
|---|---|
| Interface in 10 languages (en, ur, ar, fa, hi, bn, id, tr, fr, ml) via Flutter gen-l10n, 302 keys each, RTL for ur/ar/fa | implemented + unit-tested (key parity); translations machine-drafted — see L10N_AUDIT.md |
| Language selector in Settings (saved) | implemented (not device-tested) |
| Notification/alarm texts localized | implemented (not device-tested) |
| Compile fix: missing `AdManager` import in `lib/main.dart` (the tagged v1.0.4 source did not compile) | done |
| Size/startup: R8 + resource shrinking with keep rules, AAC re-encoded audio, compressed images, unused images removed from bundle, deferred startup init | implemented — see SIZE_REPORT.md |
| Version 1.1.0+5 (versionCode taken from pubspec) | done, verified in built APK |

## Not transferred from SECOND (see LIMITATIONS.md)
Masumeen biographies, monthly amal, Nahj al-Balagha / al-Kafi library, AI chat (needs a Groq API key), TTS, global search, onboarding, SECOND's event explanations, SECOND's UI/theme.
