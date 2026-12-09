# QURAN_AUDIT — Arabic text of FIRST

## Result
- 114 surahs, **6236 ayahs**; ayah counts match `assets/quran_data/surahs_index.json`; no empty ayahs; no adjacent duplicated ayahs.
- Script: **KFGQPC Uthmani Hafs** (FIRST's own text, kept). Bundled once as `assets/quran_data/text/quran_kfgqpc_hafs.json.gz`.
- Before v1.1.0 the same Arabic was stored 11 times (base + 10 language folders); all 11 copies were identical (0 cross-language mismatches), so deduplication lost nothing.
- **3 corrections** applied, every other ayah is byte-identical to v1.0.4 (enforced by the unit test "Arabic equals v1.0.4 text except the 3 audited corrections").

## Reference used
QuranEnc.com (King Fahd Complex KFGQPC Hafs text, fetched per surah, kept in the work area `data/quranenc/`), plus Tanzil Uthmani (`data/tanzil/quran-uthmani.txt`) for character statistics.
Comparison steps: (1) exact; (2) NFC + encoding-equivalent marks (U+0657/U+065E/U+0656 open tanween forms ↔ U+064B/U+064C/U+064D, tatweel, NBSP); (3) + canonical ordering of combining marks and spacing around waqf signs.
After step 3, the only remaining differences are 2:72 (encoding only, see below) and 11:41 (left unchanged).
Re-checked on 2026-12-07 against the bundled asset.

## Corrections
| Ayah | Problem in v1.0.4 | Fix |
|---|---|---|
| 2:72 | Stray THIN SPACE (U+2009) inside the word فَٱدَّـٰرَٰٔتُمۡ, breaking letter joining | Removed U+2009. (Remaining difference vs QuranEnc is only the hamza encoding: combining U+0654 vs U+0621+U+06E1; same rendering in KFGQPC fonts.) |
| 37:164 | وَمَامِنَّآ — two words fused (missing space) | وَمَا مِنَّآ |
| 41:47 | مَامِنَّا — two words fused (missing space) | مَا مِنَّا |

## Left unchanged
- **11:41** مَجۡرٜىٰهَا — FIRST uses U+065C (vowel sign dot below) for the imala mark; QuranEnc uses U+06EA (empty centre low stop). Both are used by published KFGQPC encodings and the mark is font-dependent; without confirming which glyph FIRST's font draws correctly on a device, the text was not changed.

## Diacritics checked
Fatha/kasra/damma (zabar/zer/pesh), sukun (U+06E1 Quranic form), shadda, tanween (incl. open tanween forms), maddah (U+0653), dagger alif, small high/low letters, waqf/stop signs, sajda (U+06E9), rub-el-hizb (U+06DE). No missing or misplaced marks found beyond the items above.

## Not done
- No visual check on a physical Android device of every ayah's rendering/joining; only code-point level comparison.
- Transliteration is FIRST's own (aligned 6236/6236, unit-tested) and was not checked for scholarly accuracy.
