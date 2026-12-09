# SIZE_REPORT — v1.2.0+6

All builds: Flutter 3.41.9, `--release`, signed with the upload key. MB = 10^6 bytes.

| Artifact | v1.0.4 (baseline) | v1.1.0+5 | v1.2.0+6 | Change vs v1.1.0 |
|---|---|---|---|---|
| APK arm64-v8a | 76,251,753 B (76.25 MB) | 54,423,640 B (54.42 MB) | 47,560,674 B (47.56 MB) | -6,862,966 B (-12.6%) |
| APK armeabi-v7a | not measured | 52,185,138 B | 45,584,320 B (45.58 MB) | -6,600,818 B (-12.6%) |
| APK x86_64 | not measured | 56,981,631 B | 49,004,553 B (49.00 MB) | -7,977,078 B (-14.0%) |
| AAB (all ABIs) | not measured | 77,296,304 B | 76,257,357 B (76.26 MB) | -1,038,947 B (-1.3%) |

## Contributors in v1.2.0
- Added from Tawalla: dua/ziyarat library, A'maal, Masumeen, Nahj al-Balagha/hadith library, AI chat, TTS, onboarding, adhan recordings (`adhan_sobhdel*.ogg`), more Dart code and 11 UI language tables.
- Added: bundled Google Fonts (Lato ×3, Playfair Display Bold, ~225 KB) so nothing is fetched at runtime.
- Kept from v1.1.0: one gzip KFGQPC Arabic file + 15 gzip Tanzil translations loaded lazily; R8 + resource shrinking.

Play download size (per-ABI from the AAB) was not measured.

arm64-v8a vs v1.0.4 baseline: -28,691,079 B (-37.6%). Final builds 2026-12-09 (UTC) on branch `upgrade/v3-tawalla`; files in `/workspace/work/release/v1.2.0/` (sandbox).
