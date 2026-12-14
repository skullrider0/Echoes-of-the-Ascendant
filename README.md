# Echoes of the Ascendant • 0.2.0
A small offline action RPG prototype in Bellflower Vale. All meshes are created in GDScript.

## Play
Extract the archive. In Godot 4.7.2 Standard, import project.godot and press F5. Alternatively run `godot --path .` in this directory. Close the window to exit.

Move with WASD, look with the mouse, change camera with V and interact with E. Click for a slash. Click again during the last 0.24 seconds of recovery to queue the next cut. Chain two opposing cuts into an overhead finisher. Q sends out an area pulse every four seconds. Space rolls in your movement direction. First person dips without spinning the camera. Escape pauses.

Talk to Mira at the left edge of the road. Mine two blue deposits, hunt two motes and return. Nearby kills also count. Kite can join or leave your party with E. Jun heals you. Watch for red enemy names before dodging. Follow the road to the red gate after learning the Bellsmith class.

Progress saves automatically in user://vale1.json after interactions and credited kills. Position, health and simulated adventurer levels reset on launch. To replay, close the game and rename that save in Godot's user data folder.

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

This is a source prototype. Characters use articulated procedural meshes. Dialogue and adventurer behavior are scripted. Houses block movement but some scenery has no collision. Audio, interiors, an economy and native release builds are still pending.

- [Development and release guide](DEVELOPMENT.md)
- [Planned milestones](ROADMAP.md)
- [Changes by version](CHANGELOG.md)
- [Report an issue](https://github.com/skullrider0/Echoes-of-the-Ascendant/issues)
