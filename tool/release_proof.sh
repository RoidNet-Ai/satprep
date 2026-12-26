#!/usr/bin/env bash
# Release-build proof on an emulator with the exact APK that ships to
# the owner: clean install, onboarding, first paywall, discount on
# close, quest map with free/locked counts, a free question answered
# (tap proof), settings, launcher icon, FATAL/ANR check. Ads: until
# the satprep AdMob record exists the ids are empty and AdsInit must
# log "unconfigured" (ad-free, no crash, no empty banner box).
set -uo pipefail
PKG=com.roidnet.satprep
OUT=release-shots
mkdir -p "$OUT"
FAIL=0
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"

shot() { local f="$OUT/$1.png"; for i in 1 2; do adb exec-out screencap -p > "$f" 2>/dev/null; [ -s "$f" ] && break; sleep 2; done; [ -s "$f" ] || { echo "::error::screencap wrote nothing for $1 after two attempts; this lane's evidence would be missing that frame"; exit 1; }; echo "captured $1"; }
dump_ui() {
  adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1
  [ -s "$OUT/ui.xml" ]
}
tap_text() {
  local needle="$1" xy i
  for i in 1 2 3; do
  dump_ui
  xy=$(python3 - "$needle" <<'PY'
import re,sys
needle=sys.argv[1].lower()
xml=open('release-shots/ui.xml',encoding='utf8',errors='replace').read()
for node in re.findall(r'<node[^>]*?/>',xml):
    label=''
    for attr in ('text','content-desc'):
        m=re.search(attr+r'="([^"]*)"',node)
        if m: label+=' '+m.group(1)
    b=re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',node)
    if b and needle in label.lower():
        print((int(b.group(1))+int(b.group(3)))//2,(int(b.group(2))+int(b.group(4)))//2); break
PY
)
  [ -n "$xy" ] && break; sleep 2; done
  if [ -z "$xy" ]; then echo "::error::tap_text MISS: $needle"; FAIL=1; return 1; fi
  echo "tap '$needle' at $xy"; adb shell input tap $xy; sleep 3; return 0
}
see_text() {
  local i
  for i in 1 2 3; do dump_ui; grep -qi "$1" "$OUT/ui.xml" && break; sleep 2; done
  if grep -qi "$1" "$OUT/ui.xml"; then echo "OK: sees '$1'"; else echo "::error::missing on screen: $1"; FAIL=1; fi
}

adb shell settings put global hide_error_dialogs 1 || true
adb shell settings put secure accessibility_enabled 1 || true
adb uninstall "$PKG" >/dev/null 2>&1 || true
adb install "$APK" || { echo "::error::install failed"; exit 1; }
adb logcat -c || true
adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
sleep 8
shot 01_onboarding
see_text "score quest starts"
tap_text "Skip" || true
sleep 4
shot 02_paywall
see_text "Go Pro"
# Close X is top-start; tap its coordinates (semantics may not label it).
adb shell input tap 80 170; sleep 4
shot 03_discount
see_text "student discount"
adb shell input tap 80 170; sleep 4
shot 04_quest_map
see_text "Score Quest"
see_text "Reading"
see_text "Writing"
see_text "35 free of 100"
see_text "locked"
adb shell input swipe 540 1800 540 800 400; sleep 2
shot 05_stations
see_text "Watch a video"
adb shell input swipe 540 800 540 1800 400; sleep 2
tap_text "Start" || true
sleep 3
shot 06_question
# Tap an option sticker: Reading passages are longer than math stems,
# so options sit lower. Try spots down the list, scrolling between
# tries, and stop as soon as the worked solution appears.
for y in 900 1150 1400 1650 1900; do
  adb shell input tap 540 $y; sleep 2
  dump_ui
  if grep -qi "Worked solution" "$OUT/ui.xml"; then break; fi
  adb shell input swipe 540 1700 540 900 350; sleep 2
done
shot 07_solution
see_text "Worked solution"
adb shell input keyevent KEYCODE_BACK; sleep 3
# Settings FAB on the map (bottom-end above the slim bar).
adb shell input tap 960 2050; sleep 4
shot 08_settings
see_text "Settings"
adb shell input keyevent KEYCODE_HOME; sleep 3
shot 09_launcher
adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
sleep 5
shot 10_resumed
echo "--- AdsInit/Billing log lines ---"
adb logcat -d 2>/dev/null | grep -E 'AdsInit|Billing' | tail -20 || true
echo "--- FATAL context ---"
adb logcat -d 2>/dev/null | grep -A 30 'FATAL EXCEPTION' | head -60 || true
echo "--- flutter log lines ---"
adb logcat -d 2>/dev/null | grep -iE 'flutter|satprep' | tail -40 || true
if adb logcat -d 2>/dev/null | grep -E 'FATAL EXCEPTION|ANR in com.roidnet.satprep' >/dev/null; then
  echo "::error::FATAL or ANR in logcat"; FAIL=1
else
  echo "OK: no FATAL/ANR"
fi
exit $FAIL
