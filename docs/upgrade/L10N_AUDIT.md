# L10N_AUDIT — app-wide localization

## Coverage
- 302 message keys in `app_en.arb`; each of the 10 locales (en, ur, ar, fa, hi, bn, id, tr, fr, ml) has all 302, no missing, no extra (unit-tested in `test/l10n_test.dart`).
- Localized areas: splash, home/dashboard, prayer carousel, Quran tabs + surah/juz readers + translation selector, Duas/Ziyarat/Taqeebat/day-wise screens and Mafatih library, Tasbih, Qibla, prayer times + prayer settings + location picker and permission messages, Hijri calendar header/grid/events (51 Shia occasions), settings + language selector, notifications/alarms, dialogs and snackbars.
- Surah names: Arabic names from the surah index; transliterated/translated names as provided by FIRST's data.

## ⚠️ Translation quality
All non-English UI strings were **machine-drafted** (by the AI doing this upgrade), not written by native speakers. Religious terms were kept conservative (e.g. Arabic terms transliterated), but **every locale needs native-speaker review before release**, especially Malayalam, Bengali, Hindi and Turkish. These are UI strings only — no Quran meaning, dua translation or religious text was machine-translated.

## Remaining hard-coded user-facing strings (19, from `remaining_hardcoded_strings.txt`)
| Location | String | Note |
|---|---|---|
| lib/models/dhikr_preset.dart:58–60 | Arabic dhikr text + transliteration of presets | Intentionally not translated (religious text) |
| lib/providers/quran_provider.dart:86–95 | 'Daily dua' category labels for 10 dua2 files (internal grouping/search label) | Should move to ARB |
| lib/screens/daywise_dua_screen.dart:321 | 'English Translation' | Should move to ARB |
| lib/screens/other_dua2_detail_screen.dart:181 | 'English Translation' | Should move to ARB |
| lib/screens/taqeebat_screen.dart:365 | 'English Translation' | Should move to ARB |
| lib/services/notification_alarm_service.dart:232 | Android channel description 'Notifications for important Islamic events and dates' | Shown only in system notification settings |
| lib/widgets/location_picker_sheet.dart:240 | 'Geocoding: Open-Meteo · GeoNames (CC BY 4.0)' | Attribution, kept in English on purpose |
| lib/widgets/prayer_settings_sheet.dart:49 | 'Fajr x°, Maghrib y°, Isha z°' | Technical method angles; prayer names should move to ARB |

Content data (dua titles in FIRST's own JSON files, event descriptions) stays in the languages the source data provides (Arabic/English/Urdu).

## Not checked
No screenshot pass in each language on a device: text overflow/clipping (long Malayalam/Bengali strings), font coverage for Malayalam/Bengali/Hindi scripts, and RTL mirroring of custom widgets are **untested**.

### Raw scan output
```
lib/models/dhikr_preset.dart:58:    DhikrPreset(id: 'istighfar', arabic: 'أَسْتَغْفِرُ اللّٰهَ رَبِّي وَأَتُوبُ إِ
lib/models/dhikr_preset.dart:59:    DhikrPreset(id: 'tahlil', arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ', transliteration: 'La ilaha il
lib/models/dhikr_preset.dart:60:    DhikrPreset(id: 'hawqala', arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰهِ'
lib/providers/quran_provider.dart:86:         'assets/dua2/Ahad.json': 'Daily dua',
lib/providers/quran_provider.dart:87:         'assets/dua2/Allahumma Kun li-waliyyik.json': 'Daily dua',
lib/providers/quran_provider.dart:88:         'assets/dua2/daywise_dua.json': 'Daily dua',
lib/providers/quran_provider.dart:89:        'assets/dua2/dua_daith_kisa.json': 'Daily dua',
lib/providers/quran_provider.dart:90:        'assets/dua2/dua_faraz.json': 'Daily dua',
lib/providers/quran_provider.dart:91:        'assets/dua2/dua_jawshan.json': 'Daily dua',
lib/providers/quran_provider.dart:92:        'assets/dua2/dua_kumayl.json': 'Daily dua',
lib/providers/quran_provider.dart:93:        'assets/dua2/dua_marifat_imam_mehdi.json': 'Daily dua',
lib/providers/quran_provider.dart:94:        'assets/dua2/dua_nudba.json': 'Daily dua',
lib/providers/quran_provider.dart:95:        'assets/dua2/dua_tawassul.json': 'Daily dua',
lib/screens/daywise_dua_screen.dart:321:              child: Text('English Translation', style: GoogleFonts.lato(fontSize: 10, color: Appcolor.brown60
lib/screens/other_dua2_detail_screen.dart:181:              child: Text('English Translation', style: GoogleFonts.lato(fontSize: 10, color: Appcolor.b
lib/screens/taqeebat_screen.dart:365:              child: Text('English Translation', style: GoogleFonts.lato(fontSize: 10, color: Appcolor.brown600, 
lib/services/notification_alarm_service.dart:232:          channelDescription: 'Notifications for important Islamic events and dates',
lib/widgets/location_picker_sheet.dart:240:            child: Text('Geocoding: Open-Meteo · GeoNames (CC BY 4.0)', style: GoogleFonts.lato(fontSize: 
lib/widgets/prayer_settings_sheet.dart:49:              subtitle: Text('Fajr ${m.fajrAngle}°, Maghrib ${m.maghribAngle}°, Isha ${m.ishaAngle}°',
```
