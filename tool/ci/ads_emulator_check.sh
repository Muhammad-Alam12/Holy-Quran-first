#!/usr/bin/env bash
# CI only: installs the release APK on the emulator, walks the app the way a
# user would (introduction -> Skip -> Home -> Quran list -> back -> taps that
# trigger the every-3rd-tap interstitial -> background/resume for the
# app-open ad) and saves logcat for Ads / GMA / Firebase / Flutter.
# Emulators are AdMob test devices, so the SDK serves test ads there.
set -x
APK="$1"
OUT="${2:-ads-logs}"
PKG=com.al_thaqalayn
mkdir -p "$OUT"
adb wait-for-device
adb shell settings put global window_animation_scale 0
adb shell settings put global transition_animation_scale 0
adb shell settings put global animator_duration_scale 0
adb install -r -g "$APK" || exit 1
adb logcat -c
adb logcat -v time > "$OUT/logcat_full.txt" 2>&1 &
LOGPID=$!
shot() { adb exec-out screencap -p > "$OUT/$1.png" || true; }
tap() { python3 tool/ci/adb_tap.py "$1" || true; sleep "${2:-4}"; }

adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 20; shot 01_after_launch
# Introduction (first launch): Skip.
tap '^Skip$' 8; shot 02_after_skip
# Home: wait for the config + Home banner.
sleep 25; shot 03_home
python3 tool/ci/adb_tap.py x --dump-only > "$OUT/ui_home.xml" || true
# Quran list (AppBackdrop banner:true -> AdaptiveBanner).
tap '^Quran' 30; shot 04_quran_list
python3 tool/ci/adb_tap.py x --dump-only > "$OUT/ui_quran_list.xml" || true
adb shell input keyevent KEYCODE_BACK; sleep 4
# 1st, 2nd, 3rd Home tile tap -> interstitial on the 3rd.
tap '^Dua' 6; adb shell input keyevent KEYCODE_BACK; sleep 3
tap '^Settings' 6; adb shell input keyevent KEYCODE_BACK; sleep 3
tap '^Quran' 6; shot 05_third_tap_interstitial
sleep 8; adb shell input keyevent KEYCODE_BACK; sleep 3
adb shell input keyevent KEYCODE_BACK; sleep 3
# Background, then resume -> app-open ad.
adb shell input keyevent KEYCODE_HOME; sleep 8
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 6; shot 06_resume_app_open
sleep 10
kill $LOGPID || true
grep -iE "Ads|GMA|gms\.ads|Firebase|FirebaseDatabase|PersistentConnection|flutter|AndroidRuntime|FATAL" \
  "$OUT/logcat_full.txt" > "$OUT/logcat_ads_firebase_flutter.txt" || true
echo "===== key lines ====="
grep -iE "I/flutter|Ad failed|failed to load|onAdLoaded|Use RequestConfiguration|test device|ERROR_CODE|code: ?[0-9]|No fill|Invalid|FATAL|AndroidRuntime" \
  "$OUT/logcat_full.txt" | grep -v "Glide" | head -300
exit 0
