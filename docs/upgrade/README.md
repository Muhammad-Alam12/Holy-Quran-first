# v1.2.0+6 upgrade documentation (branch `upgrade/v3-tawalla`)

Al-Thaqalayn (`com.al_thaqalayn`) v1.2.0, versionCode 6. The app was rebuilt on
the architecture, data and logic of **Tawalla** (SECOND, `/workspace/work/holy-quran`,
used read-only — nothing there was changed), keeping **FIRST**'s Home and Calendar
visuals, package name, signing key, ads and Firebase setup.

| File | Contents |
|---|---|
| FEATURES.md | What came from Tawalla vs FIRST, screen by screen; settings migration from v1.0.x/v1.1.0 |
| UI_LANGUAGES.md | The 11 interface languages, RTL, where each table comes from |
| L10N_AUDIT.md | Localization coverage, how the tables are generated, what the l10n tests check |
| TRANSLATIONS.md | Quran text (KFGQPC) and 15 Tanzil translations, attribution, licence warning; dua texts and their Urdu |
| QURAN_AUDIT.md | Arabic Quran text audit (carried over from v1.1.0; same KFGQPC text with the 3 audited fixes) |
| TEST_REPORT.md | analyze, unit/widget tests, builds and artifact checks (counts pending the final run) |
| SIZE_REPORT.md | APK/AAB sizes vs v1.1.0 and v1.0.4 (v1.2.0 figures pending the final build) |
| LIMITATIONS.md | Open decisions and gaps — read before release |
| transfer_checklist.md, remaining_hardcoded_strings.txt | v1.1.0 documents, kept for history; their file paths refer to the pre-v1.2.0 code layout |

Status of the branch: local commits only, **not pushed**, not uploaded to Google Play.
