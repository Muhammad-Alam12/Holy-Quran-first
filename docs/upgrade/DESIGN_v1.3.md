# Al-Thaqalayn v1.3.0 (+7) — v4 UI design notes

Branch `upgrade/v4-ui` (from `upgrade/v3-tawalla` a6b296b). versionCode 7;
split-ABI codes 1007 / 2007 / 4007, AAB 7. applicationId, app name, launcher
icon, signing, Firebase and AdMob configuration are unchanged.

## 1. Mixed Urdu + Arabic text (bug fix)

**Symptom.** Where Urdu and Arabic appear together (Mafatih a'mal
instructions quoting a dua, Nahj al-Balagha / Al-Kafi Urdu quoting Arabic,
Arabic duas typed with Urdu letters, Hijri Arabic lines in the Urdu UI) the
text did not render — or read aloud — correctly.

**Root cause.**
1. One `TextStyle` was used for the whole paragraph. Urdu reading text is
   Noto Nastaliq Urdu, so Arabic with full harakat / Quranic marks was drawn
   in Nastaliq and fell back glyph-by-glyph to another face, breaking joins
   and mark stacking.
2. Amiri Quran (the default fallback of the Quran style and an offered Quran
   face) has **no** `ٹ ڈ ڑ ہ ھ ے ۓ ک ۃ ؑ ؐ`: any Urdu letter in Arabic-styled
   text came from a different font mid-word.
3. No shaping locale was set, so HarfBuzz shaped Arabic with Urdu rules in
   the Urdu UI (and Urdu with English rules in other UIs) — e.g. Arabic-Indic
   digits and heh/yeh forms of the Hijri Arabic line.
4. Paragraph direction was fixed per widget, not derived from the text.
5. Text-to-speech read a mixed selection in one voice (an Urdu voice for
   Arabic, or vice versa); an Arabic dua typed with ہ was sent to the Urdu
   voice.

**Fix.** `lib/core/utils/script_text.dart`
* `ScriptText.split()` splits a string into Arabic / Urdu runs at word level
  (vowel marks, Quranic signs, Arabic-only letters ة ي ك ى vs Urdu-only
  letters; izafat kasra, final tanween, ؑ ؐ and superscript alif do not make
  a word Arabic; a lone weak Arabic word in Urdu prose stays Urdu; a string
  that is ≥60 % Arabic words is wholly Arabic). Concatenating the runs gives
  back the input exactly — **no character is changed; Quranic text is never
  altered.**
* `MixedScriptText` (Text / SelectableText) styles Urdu runs in the reader's
  Urdu face with locale `ur`, Arabic runs in Amiri with locale `ar`, both
  with fallback chains that cover both scripts, and takes its direction from
  the first strong character.
* `AppFonts.arabicStyle()` / `AppFonts.amiri()` (Amiri → Noto Naskh →
  Scheherazade, locale `ar`) replace bare `fontFamily: Amiri` /
  `GoogleFonts.amiri` on dua Arabic, Home and calendar Hijri lines.
* Quran style fallback is now Amiri → Noto Naskh → Amiri Quran (locale
  `ar`); Urdu style fallback Nastaliq → Noto Naskh → Amiri (locale `ur`).
* All right-to-left UIs (ur, ar, fa) use Noto Naskh Arabic as the UI face.
* `TtsService.voicePlan()` reads a mixed string run by run (`ur-PK` /
  `ar-SA`); Arabic typed with Urdu letters goes to the Arabic voice.
* Applied to: dua Urdu translation lines and Arabic lines, Mafatih a'mal
  instructions and titles, library (Nahj / Kafi) Urdu, Quran Urdu
  translations (ayah card), Masumeen summary, tasbih Urdu, calendar event
  explanations, Home / calendar Hijri Arabic lines.
* Fonts were already bundled (OFL): Noto Nastaliq Urdu, Noto Naskh Arabic,
  Amiri, Scheherazade New. No runtime font fetching.
* Test: `test/mixed_script_test.dart` (8 tests).

## 2. Palette — taken from the Home screen

| Role | Colour | From Home |
|---|---|---|
| primary (walnut) | `#4E342E` | title, tile icons |
| secondary (espresso) | `#3E2723` | prayer card |
| mocha | `#5D4037` | prayer card highlight |
| midnight | `#2A1A15` | gradient end |
| accent (gold) | `#C8973A` | Home gold |
| gold light / deep | `#EBD3A0` / `#8A6420` | ornaments / gold text |
| background (cream) | `#FDF6E3` | Home background |
| parchment | `#F5F0E1` | Quick Access panel |
| sand | `#D4C4A8` | Quick Access tiles |
| card | `#FFFCF5` | next-event card |
| text / muted | `#3E2723` / `#7A5F55` | |
| dark bg / card / high | `#17100D` / `#221814` / `#30231D` | espresso night |
| dark primary | `#E2C28A` | |

Hero gradient: mocha → espresso → midnight (the prayer card). One
`AppTheme` (light + dark) carries the scheme to app bars (walnut title,
gold hairline), cards, buttons, chips, tabs, inputs, switches, sliders,
dialogs, bottom sheets, snack bars.

## 3. What changed visually
* `AppColors` re-based on the Home palette (names kept, so every screen and
  the shared kit — HeroPanel, PremiumCard, StarNumber, SettingsGroup,
  PatternedPanel, onboarding art — switch at once).
* `AppBackdrop`: Home's cream wash + FIRST arabesque (`assets/home_bg.png`,
  15 %) behind every browse screen; a faint gold 8-point-star lattice
  (CustomPainter) in dark mode. Applied to surah list, duas home, dua list,
  library home / Nahj / Kafi / saved, Masumeen list + detail, by-Masum,
  a'mal months / month, prayer times + prayer settings, calendar, settings,
  global search, alarms, legal pages, onboarding. Never behind Quran text.
* Qibla dial recoloured from emerald to the Home browns.
* Introduction: 8 pages (welcome, **language picker of all 11 UI
  languages**, Quran, duas, a'mal, **location explanation + Allow
  location**, Qibla & tasbih, **notifications explanation + Allow
  notifications**), Home backdrop, gold rules; shown on first launch only
  (OnboardingService flag/migration unchanged); RTL for ur/ar/fa.
* New strings: `lib/core/i18n/onboarding_v4.dart`, all 11 languages,
  **machine-drafted, needs native review**.

## 4. Ad placements
* Existing app-open ad (on resume), interstitials and the Home banner are
  unchanged.
* New: `AdaptiveBanner` (anchored adaptive, existing banner unit id from the
  Firebase config, one `BannerAd` per screen) at the **bottom** of: surah
  list, duas home, dua list, library home, Nahj list, Kafi list, Masumeen
  list, by-Masum list, a'mal months, a'mal month, prayer times, calendar,
  settings.
* It sits below the content in its own strip (hairline + gap), inside the
  bottom SafeArea, takes no space until loaded, and is disposed with the
  screen. **No banner** on the Quran reader, dua / ziyarat reader, a'mal
  entry reader, library item readers, tasbih counter, Qibla compass, AI chat,
  search, onboarding.
* Never loads in widget tests (`AppBootstrap.started` is false there).

## 5. Verification (2026-12-09)
* `flutter analyze`: **No issues found** (0 errors, 0 warnings, 0 infos).
* Test suite, run file by file (Flutter 3.41.9): **1,299 passed, 0 failed**
  across 29 files (`groq_live_test.dart` not run: needs network + API key).
  `quran_text_integrity_test.dart` 6/6 passed; new `mixed_script_test.dart`
  8/8 passed. Tests updated for the new palette, span-tree (mixed-script)
  text, the 8-page introduction and its explicit Allow buttons.
* Release APKs/AAB were not built on this branch (owner builds them).
