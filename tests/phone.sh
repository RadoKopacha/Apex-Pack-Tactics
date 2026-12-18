set -eu
trap 'adb logcat -d > phone.log; grep -E "NEST_|HUNT_|GUIDE_| E godot|SCRIPT ERROR|FATAL EXCEPTION" phone.log | tail -30 || true' EXIT
adb install -r Amber-Nest.apk
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell wm size 720x1280
adb shell wm density 280
adb logcat -c
adb shell monkey -p com.petarnikolov.ambernest.alphafield -c android.intent.category.LAUNCHER 1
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
adb shell input tap 360 380
wait_for NEST_TAP
adb shell input swipe 360 380 360 380 1500
wait_for NEST_SLAM
adb shell input tap 360 380
adb shell 'for i in $(seq 1 35); do input tap 360 380; done'
adb shell input tap 600 891
wait_for NEST_BUY
adb shell input tap 215 820
wait_for NEST_ROSTER_1
adb shell input tap 286 820
wait_for NEST_ROSTER_2
adb shell input tap 400 820
wait_for NEST_ROSTER_3
adb shell input tap 516 820
wait_for ERA_LEDGER
sleep 1
adb exec-out screencap -p > eras.png
adb shell input tap 350 180
sleep 1
adb shell input tap 265 613
wait_for GUIDE_STUDY_9
sleep 1
adb exec-out screencap -p > specimen.png
adb shell input tap 640 1150
adb shell input tap 360 1150
adb shell input tap 60 65
adb shell input tap 483 60
wait_for FIELD_CAMP
adb shell input tap 660 160
adb shell input tap 340 1070
wait_for DIG_ACTION_0
adb exec-out screencap -p > quarry.png
adb shell input tap 211 160
adb shell input tap 300 380
wait_for CAMP_TREK
adb exec-out screencap -p > trek.png
adb shell input tap 55 68
sleep 2
adb exec-out screencap -p > helper.png
adb shell input tap 270 746
wait_for NEST_TAB_1
sleep 1
adb exec-out screencap -p > upgrades.png
adb shell input tap 450 746
wait_for NEST_TAB_2
sleep 1
adb exec-out screencap -p > grounds.png
adb shell input tap 359 331
wait_for PACK_PICKER
sleep 3
adb exec-out screencap -p > pack.png
adb shell input tap 319 1160
wait_for HUNT_STARTED
sleep 1
adb exec-out screencap -p > hunt.png
adb shell input tap 65 65
wait_for HUNT_TO_MAP
sleep 1
adb shell input tap 65 65
wait_for HUNT_TO_NEST
sleep 1
for i in $(seq 1 12); do adb shell input swipe 360 380 360 380 1370; done
sleep 2
adb shell input tap 653 58
sleep 3
if ! adb logcat -d | grep -q NEST_MENU; then adb shell input tap 653 58; fi
wait_for NEST_MENU
sleep 1
adb exec-out screencap -p > calls.png
adb shell input tap 366 609
wait_for NEST_TOOL_1
adb shell input tap 352 1150
adb shell input swipe 360 380 520 380 300
wait_for NEST_STRIKE_1
sleep 2
adb shell input tap 633 746
sleep 3
if ! adb logcat -d | grep -q NEST_TAB_3; then adb shell input tap 633 746; fi
wait_for NEST_TAB_3
sleep 1
adb shell input tap 144 354
adb shell input tap 350 1180
wait_for NEST_SKILL
adb shell input tap 624 157
adb exec-out screencap -p > skills.png
adb shell input tap 60 66
wait_for NEST_MAP_CLOSED
sleep 1
adb shell input tap 360 746
wait_for NEST_MINE
sleep 3
adb exec-out screencap -p > mine.png
adb shell input tap 80 50
adb shell pidof com.petarnikolov.ambernest.alphafield
if adb logcat -d | grep -E "Invalid polygon data|SCRIPT ERROR|Fatal signal|FATAL EXCEPTION"; then exit 1; fi
