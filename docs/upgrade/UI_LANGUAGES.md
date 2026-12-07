# UI_LANGUAGES — app interface languages

Implemented with Flutter gen-l10n (`l10n.yaml`, `lib/l10n/app_<code>.arb`, generated `app_localizations*.dart`).

| Code | Language | Direction | Keys |
|---|---|---|---|
| en | English (template) | LTR | 302 |
| ur | Urdu | RTL | 302 |
| ar | Arabic | RTL | 302 |
| fa | Persian | RTL | 302 |
| hi | Hindi | LTR | 302 |
| bn | Bengali | LTR | 302 |
| id | Indonesian | LTR | 302 |
| tr | Turkish | LTR | 302 |
| fr | French | LTR | 302 |
| ml | Malayalam | LTR | 302 |

- Selected in Settings → Language; saved in SharedPreferences; default follows the device language when it is one of the 10, else English.
- `MaterialApp` uses `AppLocalizations.supportedLocales` + Material/Cupertino/Widgets delegates, so RTL layout flips automatically for ur/ar/fa.
- Unit test: all 10 ARB files define exactly the English keys; supported locales are exactly these 10.
- Spanish is a Quran translation language but not a UI language (per spec).
- Quality: all non-English strings are **machine-drafted** and need native-speaker review (see L10N_AUDIT.md).
