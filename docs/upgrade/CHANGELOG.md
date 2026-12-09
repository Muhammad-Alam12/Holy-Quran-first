# Changelog

## 1.3.0 (+7) — v4 UI (branch `upgrade/v4-ui`)
- **Fixed:** Urdu and Arabic in the same text now render and read aloud
  correctly: script-aware runs (Arabic in Amiri / locale `ar`, Urdu in the
  reader's Nastaliq / locale `ur`), fallback fonts that cover both scripts,
  direction from the text, one TTS voice per run. Quran text is unchanged.
- **New look:** the Home screen's cream / walnut / espresso / gold palette is
  now the app-wide theme (light and dark); Home's arabesque backdrop behind
  every browse screen; walnut app-bar titles with a gold hairline; Qibla dial
  in the Home browns.
- **New introduction:** 8 pages with an 11-language picker and location /
  notification pages that explain before asking (both optional); first launch
  only, as before.
- **Ads:** anchored adaptive banners at the bottom of list / browse screens
  (never over reading text, the tasbih counter or the Qibla compass); app-open,
  interstitial and the Home banner unchanged.
- New UI strings in all 11 languages are machine-drafted (needs review).
- Details: `DESIGN_v1.3.md`.
