# Amber Nest
Portrait idle game for Android by Петър Николов. Open game/project.godot in Godot 4.4.1. Tap or hold the fossil egg. Aim for amber lightning to make your crew strike. Feed requests by tapping their bubbles. After buying ten of a species, tap the left side of its row to merge.

Volcano unlocks at 2,500 lifetime DNA per era, Meteor Twilight at 30,000. The Asteroid becomes available at 50,000 under Upgrades. It clears crew, upgrades and DNA. Shiny bonuses and shard purchases persist. Offline production uses base earnings for up to eight hours.

GitHub Actions runs tests/check.gd in an isolated profile (it writes a test save), verifies the debug APK signature and checks touch interaction on Android 14. Debug signing keys are temporary. Reinstalling after a signature change can erase saves.

## 1.1
Skills are bought with DNA from the top of each path down. They stay unlocked across Asteroid resets. The new Android package installs alongside 1.0 with its own save.
