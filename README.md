# Amber Nest 0.12
Portrait Godot 4.4.1 idle game by Петър Николов. Open game/project.godot. Hold the egg to slam, tap amber cracks for crew attacks, feed helpers and merge groups of ten. Offline earnings cover up to eight hours at base production.

## Endless progression
Helpers cost ceil(base × 1.15^purchases). Every 25 copies doubles that species' output. Alphas count as ten original purchases. Tap, crew and critical upgrades have no designed level cap.

Each Asteroid reset claims the difference between floor(cube root(lifetime DNA / 50,000)) and previously claimed levels. Each level gives one shard and a permanent additive 1% to taps and crew production. Spending shards never reduces prestige. Skills, mastery, shinies and relics survive. The bottom nodes become repeatable +10% compounding mastery purchases after unlocking them. Numbers use double precision with scientific notation for large values.

## Build
GitHub Actions runs tests/check.gd with disposable save data and tests/phone.sh on Android 14. The APK uses a temporary debug signature and an independent application ID for 0.2. Older installs keep their own saves.

Economy references [Building pricing](https://cookieclicker.wiki.gg/wiki/Buildings) and [Prestige](https://teemo.dev/game-design/cookie-clicker/wiki/mechanics/heavenly-chips/).
## Wildlife audio
The Android workflow runs tests/calls.py before Godot imports the project. Local builds require pip install numpy soundfile and python tests/calls.py before opening Godot to include animal calls. The game plays the samples offline. These are sound design references, not reconstructions of extinct species.

Public domain US Fish and Wildlife Service recordings from Wikimedia Commons, trimmed, normalized and pitch shifted in game:
* [Alligatorbellow1.ogg](https://commons.wikimedia.org/wiki/File:Alligatorbellow1.ogg)
* [Loons.ogg](https://commons.wikimedia.org/wiki/File:Loons.ogg)

## Events
Clear all six falling rocks to win a shard. Break the giant meteor with eight taps for a shard, DNA and a rush. Gold Bloom multiplies egg income eightfold for 12 seconds. The Skills view pauses falling targets while helpers keep earning.

The Giants & hunters roster unlocks purchases of Velociraptor, Stegosaurus, Brachiosaurus, Spinosaurus and T. rex. Both rosters keep working together.

## Nest calls
Fill the meter with eight taps, then swipe for Shell echo, Sun bloom or Herd call. The first 500 lifetime DNA use lower slam, critical, meteor and echo yields. First helper costs 30 DNA. During speed boosts, attacks pay at full rate while the visible animation completes before another starts.

All recruited helpers earn DNA. Four at a time visit the egg. Pick a roster to bring its members forward. Ascension shifts each species' color palette. Wild plumage adds gold markings.

## Field camp
The Camp button opens the museum, expeditions, artifacts, egg mutations and hidden records. One helper leads a daily expedition (UTC, device clock) without reducing nest production. Return after 15 minutes, one hour or four hours to claim it. Three Asteroid resets halve the duration of future expeditions. Five enable fusion of five shards into a +5 percentage point artifact upgrade. Best finds equip automatically.

40 egg strikes call a guardian after active events finish. Beat the timer to earn bones, shards, DNA and a random artifact. First through fourth wins unlock Crystal, Volcanic, Frozen and Cosmic eggs. Each complete skeleton adds 25% and each secret adds 5% to permanent production. The Ancients page adds nine skills and the third roster adds five species. Helpers share foreground positions as the nest fills. All 15 can produce at once. Three original synthesized music loops change by biome.

This debug package uses a new application ID for 0.5 and a separate save.

Wilds and Eclipse add 18 permanent nodes after Ancients. The tree now has 36 skills across four chapters.

## 0.6
Hunt replaces Hatchery. Select a region and up to three owned species. Tap weak points and time evasions. Horns affect damage, armor reduces automatic attacks and breaking the tail delays enemy moves. Territory income persists through ascension. Meat boosts nest output and scales boost hunt HP. The final hunt awards an eclipse skin. Ankyloraptor is a fictional hybrid.

Tap a portrait for evolution and stats. Select quantity on the right, then hold a buy button for three seconds to repeat. In Upgrades, open Keepsakes & saves to copy or import a version 6 save code. Save the code outside the game before uninstalling. Version 0.5 cannot export. This APK installs separately.

## 0.7
Twenty illustrated portraits, detailed dinosaur animation, an ink and parchment field journal with carved wood tabs, an evolutionary tree, transitions and critical hit lettering. Transfer progress via Upgrades → Keepsakes & saves before removing your older install.
## 0.8
New field ledger pages, illustrated habitat and egg, and 20 full body dinosaur studies. Tap a figure to see its plate. Transfer saves from 0.7 through Keepsakes & saves.
## 0.9
Twenty high resolution species illustrations across five plates replace the small sprites. The same artwork appears at the nest, in combat and in the annotated ledger.
## 0.10
Tap a species in the left margin to open its scroll. Browse all twenty with Prev and Next. Each sheet pairs a full body study with an ink profile and anatomical callout.

## 0.11
Watercolor accents for tabs, purchases, dossiers, hunts and skills. Transfer progress from 0.10 through Keepsakes & saves.

## 0.12
The Skills screen now holds two books. Evolution retains the 36 original skills. Fieldcraft adds 36 skills with independently accessible Hunt, Pack, Nest and Discovery branches. Old NEST6 codes automatically expand. The illustrated dinosaurs use joint based motion with separate attack and recovery poses.
