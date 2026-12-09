# SIZE_REPORT — v1.2.0+6

All builds: Flutter 3.41.9, `--release`, signed with the upload key. MB = 10^6 bytes.

| Artifact | v1.0.4 (baseline) | v1.1.0+5 | v1.2.0+6 | Change vs v1.1.0 |
|---|---|---|---|---|
| APK arm64-v8a | 76,251,753 B (76.25 MB) | 54,423,640 B (54.42 MB) | _pending final build_ | _pending_ |
| APK armeabi-v7a | not measured | 52,185,138 B | _pending_ | _pending_ |
| APK x86_64 | not measured | 56,981,631 B | _pending_ | _pending_ |
| AAB (all ABIs) | not measured | 77,296,304 B | _pending_ | _pending_ |

## Expected contributors in v1.2.0 (to confirm against the build)
- Added from Tawalla: dua/ziyarat library, A'maal, Masumeen, Nahj al-Balagha/hadith library, AI chat, TTS, onboarding, adhan recordings (`adhan_sobhdel*.ogg`), more Dart code and 11 UI language tables.
- Added: bundled Google Fonts (Lato ×3, Playfair Display Bold, ~225 KB) so nothing is fetched at runtime.
- Kept from v1.1.0: one gzip KFGQPC Arabic file + 15 gzip Tanzil translations loaded lazily; R8 + resource shrinking.

Play download size (per-ABI from the AAB) was not measured.
