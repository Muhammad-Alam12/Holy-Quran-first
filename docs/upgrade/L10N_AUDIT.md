# L10N_AUDIT — localization (v1.2.0)

## How the tables are built
`tool/l10n/` (see its README):
1. `extract.py` collects every `'...'.tr` key in `lib/` plus Tawalla's Urdu tables.
2. `build_sources.py` adds calendar and Masumeen content strings.
3. `translate.py <lang>` machine-drafts missing strings (cached in `mt_cache.json`), protecting `@placeholders` and brand / transliterated names (Nahj al-Balagha, Mafatih al-Jinan, Groq, AdMob, …) and dropping any draft that loses a placeholder.
4. `gen.py` writes `lib/core/i18n/generated/ui_<lang>.dart` and `ui_ur_v120.dart`.
Strings that already existed in FIRST v1.1.0's ARB files are seeded from `arb_v110/` before machine drafts (43 strings reused).

Each generated table has roughly 990 entries (approximate line count of the Dart maps, not an exact key count); the Urdu supplement `ui_ur_v120.dart` has about 40.

## What the tests check (`test/`)
- `i18n_test.dart`, `l10n_data_coverage_test.dart`, `no_hardcoded_text_test.dart`: keys used in code exist, data strings are covered, no untranslated literals in widgets.
- `l10n_screens_test.dart` (driver `test/support/l10n_screens.dart`, probe `test/support/l10n_probe.dart`): opens every screen in Urdu and fails on visible Latin words not in the allow-list. Calendar steps open months 1–12 with FIRST's next-month control (`Icons.chevron_right`) and open a day dialog by tapping a `hday-*` cell.
- `l10n_layout_test.dart`, `l10n_layout_redesign_test.dart`: overflow at large text sizes.

### Urdu Latin allow-list (`urduLatinAllow`, widened for v1.2.0)
Allowed in Latin script because they are names or references, not UI text:
- language names in their own script (English, Bahasa Indonesia, Türkçe, Français, Español, Svenska — taken from `AppLocales.languages` and `QuranTranslations.all`);
- Quran translator names as Tanzil credits them (from `QuranTranslations.all`);
- Groq key setup: `Groq`, `API`, `API Keys`, the key hint `gsk_…`, `console.groq.com/keys`; AI model display names (GPT-OSS, Qwen, Llama);
- data-set / licence names (CC0, MIT, Tanzil, KFGQPC) and the deliberate English font preview sentence.
URLs, e-mail addresses and domain names are stripped before the check.

## Quality
All non-English UI text except Tawalla's reviewed Urdu is **machine-drafted** and needs native review (especially ml, bn, hi, tr). No screenshot pass on a device was done: clipping of long strings, script font coverage and RTL mirroring of custom widgets are only covered by widget tests, not checked on a phone.
