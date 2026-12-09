# UI_LANGUAGES — interface languages (v1.2.0)

Defined in `lib/core/i18n/app_locales.dart`; strings are GetX `.tr` keys (the English
text is the key, any missing key falls back to English). Language names are shown in
their own script in the selector.

| Code | Language (selector) | Direction | Source of the strings |
|---|---|---|---|
| en | English | LTR | the keys themselves |
| ur | اردو | **RTL** | Tawalla's reviewed Urdu tables (`urdu_*.dart`) + `generated/ui_ur_v120.dart` (machine-drafted, only strings Tawalla's tables lack) |
| ar | العربية | **RTL** | `generated/ui_ar.dart` |
| fa | فارسی | **RTL** | `generated/ui_fa.dart` |
| hi | हिन्दी | LTR | `generated/ui_hi.dart` |
| bn | বাংলা | LTR | `generated/ui_bn.dart` |
| id | Bahasa Indonesia | LTR | `generated/ui_id.dart` |
| tr | Türkçe | LTR | `generated/ui_tr.dart` |
| fr | Français | LTR | `generated/ui_fr.dart` |
| es | Español | LTR | `generated/ui_es.dart` |
| ml | മലയാളം | LTR | `generated/ui_ml.dart` |

- RTL comes from Flutter's GlobalWidgetsLocalizations for ur/ar/fa (Directionality on every screen).
- Selected in Settings → Language; FIRST's saved language is carried over by `lib/first/migration_v1x.dart`.
- Spanish is now also a UI language (it was Quran-only in v1.1.0); Arabic is a UI language but has no Quran translation (the Quran itself is Arabic).

## Quality
- **All non-English tables are machine-drafted**, except Tawalla's reviewed Urdu and **43 strings reused as-is from FIRST v1.1.0's ARB files** (`tool/l10n/arb_v110/`, which were themselves machine-drafted for v1.1.0).
- Every locale needs native-speaker review before release (L10N_AUDIT.md).
- Quran, dua, ziyarat and hadith texts are never machine-translated by this tooling.
