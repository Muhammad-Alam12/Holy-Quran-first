#!/usr/bin/env bash
# CI only: installs an APK on the emulator and walks the v1.5.0 app the way
# a user would, through the floating dock:
#   introduction -> Skip -> Home -> Home scrolled -> Quran (dock) -> surah
#   reader -> Duas (dock) -> dua reader -> More/Settings (dock) -> Islamic
#   calendar (Home date) + Hijri adjustment sheet -> Qibla (dock) ->
#   Tasbih -> prayer times, A'mal, Masumeen, library, About (v1.5.1) ->
#   background/resume for the app-open ad.
# Dock taps count towards FIRST's every-3rd-tap interstitial (unchanged
# rule), so a test interstitial may cover the app; it is dismissed before
# each screenshot (and screenshotted once). Emulators are AdMob test
# devices, so the SDK serves test ads there.
#
# Usage: ads_emulator_check.sh APK OUT_DIR [release|debug]
# Screens: OUT/screens/01_home.png ... 17_about.png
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
swipe_down() { adb shell input swipe $((W/2)) $((H/4)) $((W/2)) $((H*2/3)) 300; sleep $((1 * F)); }
# The app is in front; if a Back left it (e.g. Back on Home), open it again.
ensure_app() {
  if ! top_activity | grep -q "$PKG"; then
    echo "app not in front -> relaunch"
    adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
    sleep $((8 * F)); dismiss_ad
  fi
}
back() { adb shell input keyevent KEYCODE_BACK; sleep $((3 * F)); dismiss_ad; ensure_app; }
# Home tab, scrolled back to the top (Home keeps its scroll offset).
home_top() { ensure_app; sleep 3; tap '^Home$' 4; for _ in 1 2 3 4 5; do swipe_down; done; }
# Tap REGEX, scrolling down the page up to N times until it is on screen.
find_tap() {
  ensure_app
  for _ in $(seq 0 ${3:-4}); do
    if ADB_TAP_MAXY=0.78 python3 tool/ci/adb_tap.py "$1"; then sleep $(( ${2:-4} * F )); dismiss_ad; return 0; fi
    swipe_up
  done
  return 1
}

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
# Islamic calendar: Home's "Islamic calendar" tile.
home_top
find_tap 'Islamic calendar' 8 4
shot 08_calendar
# v1.5.1: the Hijri adjustment sheet from the calendar, then the events.
find_tap 'Hijri date adjustment' 5 0
shot 08b_calendar_adjust_sheet
back
swipe_up
shot 08c_calendar_events
back
# v1.5.1: Qibla through the dock (no location yet -> set it by GPS).
ensure_app
tap '^Qibla$' 8
shot 11_qibla_no_location
find_tap 'Use my current location' 12 2
shot 11b_qibla
swipe_up
shot 11c_qibla_scrolled
# v1.5.1: Tasbih from Home's tile; count a few, then the list.
home_top
find_tap 'Tasbih' 8 4
shot 12_tasbih
tap 'Tap to count' 1; tap 'Tap to count' 1; tap 'Tap to count' 1
shot 12b_tasbih_counted
swipe_up
shot 12c_tasbih_custom_list
back
# v1.5.1: screens with the shared mihrab app bar (Home tiles).
home_top
find_tap 'Prayer times' 8 6
shot 13_prayer_times
back
home_top
find_tap "A'maal of|A'mal of" 8 4
shot 14_amal_month
back
home_top
find_tap '14 Masumeen|Lives & ziyarat' 8 4
shot 15_masumeen
back
home_top
find_tap 'Books & sermons|^Library' 8 6
shot 16_library
back
ensure_app
tap '^More$' 8
find_tap '^About(\n|$)' 8 6
shot 17_about
back
# Third-tap interstitial rule: three more dock taps.
ensure_app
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
# The emulator itself went away during the walk: fail this attempt so the
# workflow's API 34 fallback walks again.
if ! adb get-state >/dev/null 2>&1; then echo "emulator lost during the walk"; exit 1; fi
exit 0
