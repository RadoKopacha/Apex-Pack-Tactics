set -eu
trap 'adb logcat -d > phone.log; grep -E "APEX_| E godot|SCRIPT ERROR|FATAL EXCEPTION" phone.log | tail -30 || true' EXIT
adb install -r Apex-Evolution.apk
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell wm size 720x1280
adb shell wm density 280
adb logcat -c
adb shell monkey -p com.petarnikolov.apex.evolution -c android.intent.category.LAUNCHER 1
wait_for() {
  for i in $(seq 1 50); do
    if adb logcat -d | grep -q "$1"; then return 0; fi
    sleep 1
  done
  return 1
}
wait_for APEX_READY
sleep 5
adb exec-out screencap -p > home.png
adb shell input tap 290 470
wait_for APEX_RUN
adb shell input touchscreen swipe 152 582 233 582 700
sleep 2
adb shell input tap 1130 600
wait_for APEX_BITE
sleep 2
adb exec-out screencap -p > hunt.png
adb shell input tap 1200 39
wait_for APEX_PAUSE
adb shell input tap 400 420
sleep 2
adb shell pidof com.petarnikolov.apex.evolution
if adb logcat -d | grep -E "SCRIPT ERROR|Fatal signal|FATAL EXCEPTION"; then exit 1; fi
