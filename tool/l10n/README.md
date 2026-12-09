# UI translation tooling (v1.2.0)

Generates `lib/core/i18n/generated/ui_<lang>.dart` (ar, fa, hi, bn, id, tr, fr,
es, ml) and `ui_ur_v120.dart` (Urdu for strings Tawalla's reviewed Urdu tables
lack). English is the key itself; any missing key falls back to English.

Run from anywhere (paths are relative to this folder):

```sh
python3 tool/l10n/extract.py        # every '...'.tr key in lib/ + Tawalla Urdu tables -> extracted.json
python3 tool/l10n/build_sources.py  # UI strings + calendar/Masumeen content -> sources.json, to_translate.json
for l in fr es tr id hi bn ml fa ar ur; do python3 tool/l10n/translate.py $l tool/l10n/to_translate.json; done
python3 tool/l10n/gen.py            # writes the Dart tables and report.json
```

* `arb_v110/`: FIRST v1.1.0 ARB files; strings that existed there are reused
  as-is (seeded) before machine drafts.
* `mt_cache.json`: cached machine drafts (`<lang>\0<english>` -> text). Only
  new or changed English strings are sent to the translation endpoint.
* `translate.py` protects `@placeholders` and brand / transliterated names
  (Nahj al-Balagha, Mafatih al-Jinan, Groq, AdMob, ...) and drops a draft
  that loses a placeholder.

**All drafts are machine translations, not reviewed by native speakers or
scholars.** Quran, dua, ziyarat and hadith texts are never translated here.
