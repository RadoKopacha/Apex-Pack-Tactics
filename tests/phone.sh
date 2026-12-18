set -eu
trap 'adb logcat -d > phone.log; grep -E "NEST_| E godot|SCRIPT ERROR|FATAL EXCEPTION" phone.log | tail -30 || true' EXIT
adb install -r Amber-Nest.apk
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell wm size 720x1280
adb shell wm density 280
adb logcat -c
adb shell monkey -p com.petarnikolov.ambernest.fieldcraft -c android.intent.category.LAUNCHER 1
wait_for() {
  for i in $(seq 1 50); do
    if adb logcat -d | grep -q "$1"; then return 0; fi
    sleep 1
  done
  return 1
}
wait_for NEST_READY
wait_for NEST_AUDIO
sleep 4
adb exec-out screencap -p > home.png
adb shell input tap 70 891
sleep 1
adb exec-out screencap -p > ledger.png
adb shell input tap 608 1177
sleep 1
adb exec-out screencap -p > scroll.png
adb shell input tap 350 1190
sleep 1
adb shell input tap 360 380
wait_for NEST_TAP
adb shell input swipe 360 380 360 380 1500
wait_for NEST_SLAM
adb shell input tap 360 380
adb shell 'for i in $(seq 1 24); do input tap 360 380; done'
adb shell input tap 600 891
wait_for NEST_BUY
adb shell input tap 215 820
wait_for NEST_ROSTER_1
adb shell input tap 367 820
wait_for NEST_ROSTER_2
adb shell input tap 499 820
wait_for NEST_ROSTER_3
adb shell input tap 483 60
wait_for FIELD_CAMP
adb shell input tap 211 160
adb shell input tap 300 380
wait_for CAMP_TREK
adb exec-out screencap -p > trek.png
adb shell input tap 55 68
sleep 2
adb exec-out screencap -p > helper.png
adb shell input tap 270 746
wait_for NEST_TAB_1
adb shell input tap 450 746
wait_for NEST_TAB_2
adb shell input tap 359 331
adb shell input tap 319 1160
wait_for HUNT_STARTED
sleep 1
adb exec-out screencap -p > hunt.png
adb shell input tap 65 65
adb shell input tap 65 65
for i in $(seq 1 9); do adb shell input swipe 360 380 360 380 1370; done
adb shell input tap 653 58
wait_for NEST_MENU
adb shell input tap 366 609
wait_for NEST_TOOL_1
adb shell input tap 352 1150
adb shell input swipe 360 380 520 380 300
wait_for NEST_STRIKE_1
adb shell input tap 633 746
wait_for NEST_TAB_3
adb shell input tap 156 752
adb shell input tap 350 1180
wait_for NEST_SKILL
adb shell input tap 624 157
sleep 1
adb exec-out screencap -p > skills.png
adb shell input tap 380 64
sleep 1
adb exec-out screencap -p > fieldcraft.png
adb shell input tap 602 160
adb shell input tap 360 536
sleep 1
adb exec-out screencap -p > discovery.png
adb shell input tap 60 66
wait_for NEST_MAP_CLOSED
adb shell pidof com.petarnikolov.ambernest.fieldcraft
if adb logcat -d | grep -E "SCRIPT ERROR|Fatal signal|FATAL EXCEPTION"; then exit 1; fi

