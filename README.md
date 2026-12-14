# Echoes of the Ascendant • 0.3.0
A small offline action RPG prototype in Bellflower Vale. All meshes are created in GDScript.

## Play
Extract the archive. In Godot 4.7.2 Standard, import project.godot and press F5. Alternatively run `godot --path .` in this directory. Close the window to exit.

Move with WASD, look with the mouse, change camera with V and interact with E. Click for a slash. Click again during the last 0.24 seconds of recovery to queue the next cut. Chain two opposing cuts into an overhead finisher. Q sends out an area pulse every four seconds. Space rolls in your movement direction. First person dips without spinning the camera. Escape pauses.

Talk to Mira at the left edge of the road. Mine two blue deposits, hunt two motes and return. Nearby kills also count. Kite can join or leave your party with E. Jun heals you. Watch for red enemy names before dodging. Follow the road to the red gate after learning the Bellsmith class.

## 0.3.0 • The Sunken Choir

Already beat the Hollow Crown? Walk under the red gate and press **E**. New players should finish Mira’s quest first. Call Kite from town with **G**, then press **E** near Kite to invite or dismiss. The gold ring on the north-up minimap points to Mira or the gate. Cyan dots are ore, green dots are people and red dots are enemies.

| Input | Action |
| --- | --- |
| J | Open or close the guild journal. Gameplay pauses while open |
| 1 / 2 in journal | Temper your blade or coat after unlocking Bellsmith. Each has four ranks |
| 3 / 4 in journal | Buy a healing flask or trade two ore for 12 gold. The first twelve orders light the road |
| H | Drink a flask for 45 HP. Six-second cooldown |
| G | Call Kite in town |
| R | Retreat from the Choir |
| M | Toggle synthesized sound cues |

Each credited kill pays five gold. Fight near recruited Kite for five shared kills to grant Kite five bonus damage. The journal ranks your credited kills against the adventurers’ own finishing blows. Jun walks between the gathering grounds, market and infirmary over an eight-minute day.

The Choir has two waves of guards followed by the Glass Cantor. Recover 18 HP between waves. Leave the violet circle before it fills. The Cantor attacks more frequently below half health. Clearing the instance earns 45 gold, four ore and a flask. Difficulty rises for five clears. Retreat or defeat resets the waves. You keep collected loot.

## Saves

Progress saves automatically to user://vale1.json after interactions, credited kills, purchases and every 30 seconds of gameplay. Quit normally to save NPC progress. Position, health and active dungeon waves reset on launch. The first load of an unversioned save makes a sibling vale1.json.v02.bak copy before migration. If saving is disabled, close the game, preserve the problematic file and restore a known good backup. To replay, close the game and rename that save in Godot's user data folder.

## Get updates

For a first checkout, run these commands in a terminal with Git installed.

```sh
git clone https://github.com/skullrider0/Echoes-of-the-Ascendant.git
cd Echoes-of-the-Ascendant
godot --path .
```

Close the game and editor before updating. Back up vale1.json using Godot's Project > Open User Data Folder before closing the editor. In the checkout run `git status --short`. If it lists changes, save your work in a separate commit or copy before proceeding. Run `git pull --ff-only origin main` on main and reopen the project. If Git reports divergent history, keep your checkout and clone into a fresh folder.

For ZIP installs, download [main as a ZIP](https://github.com/skullrider0/Echoes-of-the-Ascendant/archive/refs/heads/main.zip), extract into a fresh folder and import project.godot. Keep the old folder until your save loads. Both copies share the same save location. To roll back, close the game, restore the matching save backup and launch the older copy.

## Project status

This is a source prototype. Characters use articulated procedural meshes. Dialogue and adventurer behavior are scripted. Houses block movement but some scenery has no collision. Interiors, an open market and native release builds are still pending.

- [Development and release guide](DEVELOPMENT.md)
- [Planned milestones](ROADMAP.md)
- [Changes by version](CHANGELOG.md)
- [Report an issue](https://github.com/skullrider0/Echoes-of-the-Ascendant/issues)
