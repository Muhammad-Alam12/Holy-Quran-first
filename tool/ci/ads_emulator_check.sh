#!/usr/bin/env bash
# CI only: installs an APK on the emulator and walks the v1.5.0 app the way
# a user would, through the floating dock:
#   introduction -> Skip -> Home -> Home scrolled -> Quran (dock) -> surah
#   reader -> Duas (dock) -> dua reader -> More/Settings (dock) -> Islamic
#   calendar (Home date) -> background/resume for the app-open ad.
# Dock taps count towards FIRST's every-3rd-tap interstitial (unchanged
# rule), so a test interstitial may cover the app; it is dismissed before
# each screenshot (and screenshotted once). Emulators are AdMob test
# devices, so the SDK serves test ads there.
#
# Usage: ads_emulator_check.sh APK OUT_DIR [release|debug]
# Screens: OUT/screens/01_home.png ... 08_calendar.png
# In debug mode, Flutter's layout errors ("RenderFlex overflowed",
# "EXCEPTION CAUGHT") reach logcat; they are collected in
# OUT/flutter_errors.txt (empty file = none found).
set -x
APK="$1"
OUT="${2:-ads-logs}"
MODE="${3:-release}"
PKG=com.al_thaqalayn
mkdir -p "$OUT/screens"
adb wait-for-device
adb shell getprop ro.build.version.sdk
adb shell settings put global window_animation_scale 0
adb shell settings put global transition_animation_scale 0
adb shell settings put global animator_duration_scale 0
adb install -r -g "$APK" || exit 1
adb logcat -c
adb logcat -v time > "$OUT/logcat_full.txt" 2>&1 &
LOGPID=$!
W=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | cut -dx -f1)
H=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | cut -dx -f2)
# Debug builds run JIT code: give every step more time.
F=1; [ "$MODE" = debug ] && F=2

top_activity() {
  adb shell dumpsys activity activities 2>/dev/null |
    grep -E 'topResumedActivity|mResumedActivity' | head -1
}
# A full-screen test ad (interstitial / app open) is in front: close it.
ADSHOT=0
dismiss_ad() {
  for _ in 1 2 3 4; do
    if top_activity | grep -qiE 'AdActivity|gms\.ads'; then
      if [ "$ADSHOT" = 0 ]; then
        adb exec-out screencap -p > "$OUT/screens/ad_interstitial.png" || true
        ADSHOT=1
      fi
      sleep 6
      adb shell input keyevent KEYCODE_BACK
      sleep 3
    else
      return 0
    fi
  done
}
shot() { dismiss_ad; sleep 2; adb exec-out screencap -p > "$OUT/screens/$1.png" || true
  python3 tool/ci/adb_tap.py x --dump-only > "$OUT/ui_$1.xml" 2>/dev/null || true; }
tap() { python3 tool/ci/adb_tap.py "$1" || true; sleep $(( ${2:-4} * F )); dismiss_ad; }
swipe_up() { adb shell input swipe $((W/2)) $((H*3/4)) $((W/2)) $((H/4)) 400; sleep $((2 * F)); }
back() { adb shell input keyevent KEYCODE_BACK; sleep $((3 * F)); dismiss_ad; }

adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep $((20 * F)); adb exec-out screencap -p > "$OUT/screens/00_after_launch.png" || true
# Introduction (first launch): Skip.
tap '^Skip$' 8
# Home: wait for the config + Home banner.
sleep $((20 * F))
shot 01_home
swipe_up; swipe_up
shot 02_home_scrolled
swipe_up
shot 02b_home_scrolled_more
# Quran through the dock (centre arch).
tap '^Quran$' 8
shot 03_quran_list
tap 'Al-Fatiha|^1\. ' 8
shot 04_surah_reader
back
# Duas through the dock.
tap '^Duas$' 8
shot 05_duas
tap '^Begin reading$|Dua Kumayl' 8
shot 06_dua_reader
back
# More = Settings through the dock.
tap '^More$' 8
shot 07_settings
swipe_up
shot 07b_settings_scrolled
# Islamic calendar: Home's Hijri date opens it.
tap '^Home$' 6
tap '14[4-5][0-9]|Islamic calendar' 8
shot 08_calendar
back
# Third-tap interstitial rule: three more dock taps.
tap '^Duas$' 4; tap '^Home$' 4; tap '^Quran$' 4
adb exec-out screencap -p > "$OUT/screens/09_after_third_tap.png" || true
dismiss_ad
# Background, then resume -> app-open ad.
adb shell input keyevent KEYCODE_HOME; sleep 8
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 6; adb exec-out screencap -p > "$OUT/screens/10_resume_app_open.png" || true
sleep 10
kill $LOGPID || true
grep -iE "Ads|GMA|gms\.ads|Firebase|FirebaseDatabase|PersistentConnection|flutter|AndroidRuntime|FATAL" \
  "$OUT/logcat_full.txt" > "$OUT/logcat_ads_firebase_flutter.txt" || true
# Flutter framework errors (debug builds print them in full).
grep -E "RenderFlex overflowed|EXCEPTION CAUGHT|Another exception was thrown|FATAL EXCEPTION|E/flutter" \
  "$OUT/logcat_full.txt" > "$OUT/flutter_errors.txt" || true
grep -B2 -A40 "EXCEPTION CAUGHT" "$OUT/logcat_full.txt" > "$OUT/flutter_errors_context.txt" || true
echo "===== flutter errors ($(wc -l < "$OUT/flutter_errors.txt") lines) ====="
head -60 "$OUT/flutter_errors.txt"
echo "===== key lines ====="
grep -iE "I/flutter|Ad failed|failed to load|onAdLoaded|Use RequestConfiguration|test device|ERROR_CODE|code: ?[0-9]|No fill|Invalid|FATAL|AndroidRuntime" \
  "$OUT/logcat_full.txt" | grep -v "Glide" | head -300
ls -la "$OUT/screens"
exit 0
