# Echoes of the Ascendant • 0.5.0
A small offline action RPG prototype in Bellflower Vale. All meshes are created in GDScript.

## Play
Extract the archive. In Godot 4.7.2 Standard, import project.godot and press F5. Alternatively run `godot --path .` in this directory. Close the window to exit.

Move with WASD, look with the mouse, change camera with V and interact with E. Click for a slash. Click again during the last 0.24 seconds of recovery to queue the next cut. Chain two opposing cuts into an overhead finisher. Q sends out an area pulse every four seconds. Space rolls in your movement direction. First person dips without spinning the camera. Escape pauses.

Talk to Mira at the left edge of the road. Mine two blue deposits, hunt two motes and return. Nearby kills also count. Use F to start a friendship favor. Jun heals you. Watch for red enemy names before dodging. Follow the road to the red gate after learning the Bellsmith class.

## 0.5.0 • Hearth and Hammer

**First outing.** From spawn turn around and follow the road south. Use **E** near the wood pile, berry bush, iron, grain, coal and herbs. A pair of hares lives past the last houses. Walk back north to the village. The smithy is west of spawn, the kitchen east. Press **Tab**, then **0** for a quick return from the overworld.

**B** opens the field book. Use **Left / Right** or **Tab** inside the book to turn pages. Press **B** to close. The world pauses while browsing. The compass uses north at the top. A pink ring marks a tracked resource, including at the edge of the minimap.

| Page | Actions |
| --- | --- |
| Gathering | 1–8 track iron, coal, wood, herb, berry, wheat, mushroom or salt. 9 clears the marker |
| Blacksmithing | Stand beside the smithy and use 1–7 for recipes or 8 for a timed smelt |
| Cooking | Stand beside the kitchen and use 1–5 to prepare meals |
| Meal pack | Use 1–5 to eat a stored meal anywhere, including the Choir |
| Hunting & orders | 1–3 track hare, stag or boar. 4 clears tracking. 5 fills the current village order for 25 gold |

### Where to gather and hunt

| Destination | Supplies | Game |
| --- | --- | --- |
| Frostwatch | Iron, herb, berry | Stag |
| Sunspire Quarry | Iron, coal | Boar |
| Amber Bazaar | Wheat, salt, berry | Hare |
| Reedwater | Salt, herb, wood | Boar |
| Firefly Grove | Mushroom, herb, berry | Stag |
| Windmill Downs | Wheat, wood | Hare |
| Ashen Keep | Coal, iron, wood | Boar |
| Starfall Ruins | Mushroom, coal, salt | Stag |

Use **E** at a supply patch. New patches regrow after 35 seconds. Existing sky ore is separate from iron. Look for pale green squares on the minimap for patches and peach dots for game. Hares and stags flee when approached. Boars flee when hit. Use your regular attacks. Hides and meat are collected automatically. Game returns after 48 seconds. Hunting advances separately from the monster leaderboard.

### Your first tools

Smelt **2 iron + 1 coal** for an ingot. You can also turn **2 wood into 2 coal**. For an optional precision smelt press **8** at the smithy, then **Space** when the white marker reaches green. A perfect hit yields two ingots. A miss still yields one. Esc cancels before spending materials.

Make a sickle with one ingot and two wood or a pick with two ingots and two wood. Each increases its resource category by one. Trail boots improve movement, steel lining reduces incoming damage and a Smith Lv 3 starsteel charm increases attack damage. These are permanent, automatically applied upgrades. J still handles Bellsmith blade and coat tempering.

### Food and profession ranks

Berry bread heals 30 HP. A skewer or hunter’s stew raises damage, forest soup reduces damage taken and harvest pie increases gathering yields. These dishes also heal. Eating another timed dish replaces the previous bonus. Bread leaves it intact. Meals have a five-second cooldown during play.

Every four successful actions grant a profession level up to Lv 10. Gather Lv 4 adds one item per harvest. Hunt improves damage against game and grants extra meat at Lv 4. Smith widens the timing window. Cook extends food effects and doubles portions at Lv 4.

## 0.4.0 • Roads beyond Bellflower

**Start solo.** Nobody joins your guild automatically. The first time a pre-0.4 save loads, the old party flag is cleared. Your existing quests, gear, Kite bond and shared Crown victory remain. New friendships, invitations and your chosen companion persist after saving.

### Befriend and recruit

1. Stand near a resident and press **F** to start a personal favor. **E** handles normal services, Mira’s Bellsmith quest and world objects.
2. Press **Tab** to find their requested destination. Press **E** at its central waystone after accepting the favor, even if you've already unlocked it.
3. Return to that person with **one sky ore and one mote core**. Press **F** to deliver them and earn friendship. Press **F again** only if you want to invite them to your guild.
4. Inside the Bellflower town ring, press **N** and choose **1–4** to travel with one recruited member, or **0** to go solo. **G** cycles through available members and solo. Leaving the party keeps your friendship and guild perks.

Can't find someone? The map shows live positions. In **N**, press **5** for Mira, **6** for Kite, **7** for Jun or **8** for Pip to arrange a meeting. Close the menu so they can walk home. They wait there for a minute. A companion already traveling with you must be dismissed to resume independent work.

### What the residents do

| Resident | Favor location | Independent jobs | Skills and effects |
| --- | --- | --- | --- |
| Mira | Sunspire Quarry (NE) | Extract quartz, repair Ashen Keep (W) | Tempering reduces gear costs. Armorsmith blocks damage |
| Kite | Frostwatch (N) | Scout the pass, defeat an enemy in Starfall Ruins (NW) | Pathfinder improves movement. Duelist boosts Kite’s attacks |
| Jun | Firefly Grove (S) | Collect glowcaps, treat crews at Reedwater (SE) | Botany improves flasks. Remedies strengthens Jun’s field heals |
| Pip_07 | Amber Bazaar (E) | Stock the market, escort grain at Windmill Downs (SW) | Appraisal adds gold per kill. Caravans raises lantern payouts |

Each resident travels, works at a series of points, then returns home for credit. Kite’s ruin hunt requires a local kill. These are scripted routines. A branch gains ranks after its first, third and sixth completed contracts. Each new rank raises character level, with another level every four total contracts. Kill counts are tracked separately. Open **N** for assignments and skills.

Guild perks stay active when traveling solo. Jun heals in the field only as your active companion. Kite and Pip fight alongside you. Mira provides passive benefits. Active companions pause their own contract. Other residents progress during unpaused play, including while you are inside the Choir. The simulation stops when the game closes.

### Exploration and controls

Press **Tab** for a north-up map. Visit the eight outer waystones on foot. **E** links a stone and grants ten gold once. On the map use **1–8** to travel to linked stones or **0** to return to Bellflower. The map is unavailable inside the dungeon. The minimap shows nearby ore in cyan, enemies in red and people in green. Its gold ring points toward Mira or the red gate.

| Key | Action |
| --- | --- |
| J | Field journal, inventory and forging |
| 1 / 2 in J | Temper blade or coat after unlocking Bellsmith |
| 3 / 4 in J | Buy a flask or exchange two ore for gold. First twelve orders light the road |
| H | Drink a flask. Six-second cooldown |
| M | Toggle synthesized sound cues |
| R | Retreat from the Choir |

### The Sunken Choir

Once the Hollow Crown falls, walk under the red gate and press **E**. Defeat two waves of guards and the Glass Cantor. Recover 18 HP between waves. Leave the violet circle before it fills. The Cantor attacks more frequently below half health. Clearing the instance earns 45 gold, four ore and a flask. Difficulty rises for five clears. Retreat or defeat resets the waves. You keep collected loot.

## Saves

A 0.4 save gets a vale1.json.v04.bak backup on first migration. Inventory, permanent equipment, professions, completed orders and remaining meal effect time persist. Tracking, cooldowns and patch depletion reset on launch.

Progress saves automatically to user://vale1.json after interactions, credited kills, purchases and every 30 seconds of gameplay. Quit normally to save NPC progress. Position, health and active dungeon waves reset on launch. The first load of an unversioned save makes a sibling vale1.json.v02.bak copy before migration. A schema-1 save from 0.3 gets a vale1.json.v03.bak copy. NPC contract stages and ranks persist, but exact walking positions and temporary meetings reset. If saving is disabled, close the game, preserve the problematic file and restore a known good backup. To replay, close the game and rename that save in Godot's user data folder.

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
