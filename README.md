# Echoes of the Ascendant • 0.16.0
A small offline action RPG prototype in Bellflower Vale. All meshes are created in GDScript.

## 0.16.0 • Lantern Road

Enter Bellflower’s public Adventurers’ Guild, speak to the registrar and click **Lantern Road** below your rank seal. Begin the story there. **K → Lantern Road** shows progress anywhere. You can keep your normal contract. Use the story page at a registrar to report each completed chapter for gold and public contract credit.

1. Meet Nell south of the hall. Follow her mint minimap ring east to the mine. Stay within nine metres. She waits if separated and resumes from the last checkpoint on reload.
2. Deliver two iron ore and three herbs. Choose Mira’s tools for two ingots and faster smith jobs, or Jun’s clinic for three flasks and six extra HP per field heal. The choice persists.
3. Sell two monster cores at Sunstead’s exchange, then report at the Sunstead branch.
4. Defeat the Glasswind Regent and report at any guild.
5. Defeat Count Vesper and report again. Both hunts require a new victory after their chapters begin.

The story then cycles through another Regent hunt, two forest soups and three ingots. Each turn-in pays different supplies. **N** shows shifts and job support. Resting adventurers remain available for meetings, and active companions pause independent work.

## 0.15.0 • Monster territories

**Glasswind Plains** lies northwest of Bellflower. Find Slimes on Tab and look for the ring of turquoise mushrooms. Eight credited kills from this field summon the Dew Regent. Its red circle marks a delayed splash. Roll out before it lands. Victory awards 35 bonus gold and a boss crest, then resets the hunt. Unrelated slimes do not count. Progress saves, including an active summon, but the Regent returns at full health after reload.

**Castle Vesper** lies farther northwest. Follow the red lanterns from the north edge of Glasswind to the castle gate. Press E to enter with your current companion. No prior boss kill is required.

1. Fight two vampire bats and a vampire in the Bat Gallery.
2. Clear three vampires in the Crimson Chapel. Between rooms you recover up to 22 HP.
3. Defeat Count Vesper in the Throne of Dusk. His melee hits drain life. Dodge the red circles, especially below half health. Victory awards 75 bonus gold and a boss crest.

Press R to retreat. Retreat, defeat or reloading resets the rooms. You can replay the castle independently of the Hollow Crown and Sunken Choir.

## 0.14.0 • Field controls and travel

All ten slots start empty, including when upgrading from 0.13. Press **I** or choose **Inventory** from Esc. Click a slot along the bottom, then click an item to bind it. Repeat for your sword, loaner pick, food, materials or other items. Clear slot removes only the shortcut. Click Done to resume. Assignments save immediately and share live inventory counts.

| Control | Action |
|---|---|
| 1–9, 0 | Select any slot |
| Wheel or right-click | Cycle through stocked slots |
| Left-click | Use equipment or consumables, toss a material, or open inventory on an empty slot |
| X / Shift + X | Toss one / the full stack of a portable item |
| E near a bag | Collect the nearest dropped stack |

Dawn edge takes 0.65 seconds to draw. Tools take 0.28 seconds. Use Q with the sword drawn. H still heals directly. The teleport stone opens the map. Tools and permanent gear stay with you. Bags are local to your current session and uncollected items return to inventory on reload. There is no network transfer yet.

### Where to find minerals

Follow the iron tracker in the field book east to Copperlight Mine. Inside, **blue** seams yield sky ore for Mira, **amber** yields iron, **dark** yields coal and **white** yields salt. Starting from the entrance, the first two right-wall seams are sky ore. Approach and face the rock to see the mineral name and remaining strength. No mineral pickup nodes spawn in town or in open fields.

### Safe areas and travel costs

Bellflower, the four districts and eight outer waystone settlements repel ordinary hostiles. The HUD identifies safe ground. Hunt north beyond the gate or visit Glasswind Plains. Hartfield and the three outer stag habitats have herds that travel, graze, flee and regroup together.

- **Free travel** starts within 3.2 m of a linked waystone. Look for the teal crystal near Bellflower spawn or near a district's land board. Approach a district stone to link it. Outer waystones use **E**.
- **Portable travel** costs one stone when leaving from elsewhere outdoors. Enter a public guild hall, approach the registrar and open **Services → Teleport stone**. Each costs 20 gold.
- Open **Tab** and select a linked stone or a town square. Property visits and broker travel use the same departure rules. Owning a property or discovering a broker unlocks the district destination. All arrivals are at waystones. Indoor rooms and the Choir require exiting first.

## 0.12.0 • Raven and the bestiary

Press **C** and click **Raven preset**. Rotate the preview, use Zoom to switch between portrait and full body, then click Save or Cancel. The preset changes cosmetic choices only. It preserves your name, build, equipped items and progression. Equipped armor can cover the ivory coat. Existing characters retain their selected options until saved. Windswept now supports Raven / teal, Ash / rose and Midnight / lilac under Hair color.

![Raven portrait, outfit, upgraded armor and cape above four enemy models](docs/model-preview.jpg)

This software render uses the game meshes with approximate light and an orthographic camera. The first two views use the preset without upgrades. The next two show tier-four armor. Below are the dew slime, rune golem, vampire bat and vampire.

The current game runs offline in single player. The [roadmap](ROADMAP.md) describes quest and AI work followed by the proposed Unraid multiplayer phase.

## Play
Extract the archive. In Godot 4.7.2 Standard, import project.godot and press F5. Alternatively run `godot --path .` in this directory. Close the window to exit.

Move with WASD, look with the mouse, change camera with V and interact with E. Click for a slash. Click again during the last 0.24 seconds of recovery to queue the next cut. Chain two opposing cuts into an overhead finisher. Q sends out an area pulse every four seconds. Space rolls in your movement direction. First person dips without spinning the camera. Escape pauses.

Talk to Mira at the left edge of the road. Mine two blue seams in Copperlight, defeat two slimes and return. Nearby kills also count. Use F to start a friendship favor. Jun heals you. Watch for red enemy names before dodging. Follow the road to the red gate after learning the Bellsmith class.

## 0.11.0 • First steps in Bellflower

The first launch after updating opens the character editor, including for existing saves. Click **Save** or **Keep existing** to start the four-page tutorial. Press **F1** to replay it.

**Middle-click or Esc** opens the main menu. Click the menu you want, then click tabs, cards, rows and actions. Right-click to back out or cancel a pending confirmation. Older keyboard shortcuts remain available. Character names still use text input. Hold **Shift** to sprint.

| Place | Directions from the starting village | Activity |
| --- | --- | --- |
| Hartfield | South, slightly east | Eight stags roam the meadow. Track a stag in Hunting |
| Glasswind Plains | North, slightly west | Hunt dew slimes for cores |
| Fernwood | West | Look for herbs and mushrooms under the canopy |
| Copperlight Mine | East, just south of the guild road | Break iron seams with a pickaxe |

### Your first iron

1. Open **Field book → Gather → Iron**, close the book and follow the pink minimap ring east. Approach the timber arch and press **E**.
2. Assign a pick in I. Entering the mine selects its slot automatically. Walk to a wall, turn toward a gold-flecked rock until the seam prompt appears, then click three times, letting each swing land. Broken sections return after 75 seconds in play. Break two sections and leave with **R**.
3. Gather coal from a dark mine seam or turn two wood into charcoal. Go to the smithy beside Mira, press **E** and click the ingot. An ordinary recipe spends ingredients when the timer finishes. Cancel during the timer to keep them. Precision smelting has a separate strike meter.
4. Two ingots and two wood make the permanent miner’s pick. It breaks a seam in two swings and increases yield. Blue sky ore is a different resource used by Mira.

### Exploring

The overworld has a 474 m movement radius. The four towns and cities lie about 198 m from the center, with eight waystones 428 m out. The map shows both rings. A discovered waystone permits quick return visits. Watch for the wind-up before a golem swings, a bat dives or a vampire lunges. Vampires recover four HP on a damaging hit.

At a blue diamond, press **E** to enter the public hall. Walk to the counter and press **E** to speak to the registrar. Click **Quests** to accept or claim work. **Services** spends public points. **R** exits the building. The 13 branches share an interior layout. Personal guild halls still require recruiting and construction.

## 0.10.0 • Skills and discoveries

Press **T** in the field to pause and open Skills. Use **Q / E** to change trees, **arrows** to select, **Enter** to learn and **X** to refund. Close with **T** or **Esc**. See the [full guide to all 325 regular skills](SKILLS.md).

Try gathering iron three times. The first harvest teaches Magnetite automatically. By the third you have received bonus iron and earned a Gathering point. Open Gathering, select Red Seam in the iron row and press Enter to start finding extra coal, too.

The two Discoveries pages show progress toward 50 additional secrets. Press Enter on a revealed skill to equip or remove it. You can use five at a time.

## 0.9.0 • Adventurers’ Guild and character creation

Start on the ground in Bellflower. Press **C** to customize your character or **K** to inspect your public guild card. To find the first staffed counter, walk up the road from spawn toward the red gate. Look right beside the road for the teal-roofed guild building with two gold diamonds. The minimap marks nearby desks with blue diamonds.

### Public contracts

You have an adventurer card from the start. No private guild, deed, recruitment or membership fee is required. There are staffed branches in Bellflower, Sunstead, Briarwick, Highglass and Tidecross. Every outer region also has a public hall near its waystone. All thirteen locations share your card.

1. Enter the public hall with **E**, walk up to the registrar and press **E** again. Choose **1** for monster defeats, **2** for gathering, **3** for hunting, **4** for smithing, **5** for cooking or **6** for farming. The board displays your current level, required actions and gold offered.
2. Close with **K** or **Esc**. Only new actions count. Gathering counts patches harvested, smithing and cooking count completed recipes, farming counts ripe beds harvested. Gathering extra items from a single action still counts once.
3. Check progress anywhere with **K**. Return to any public branch and press **E**, then **Enter** to collect the reward. To abandon the active contract use **X** then **Enter**. Only one job can be active.
4. Two completed contracts give one adventurer level. Rank starts at F and advances every three levels through E, D, C, B, A and S. Required quantities and payouts scale with your level. Contract levels do not rescale enemies.
5. Spend the first 15 level-up points on the card with **7** for Swordcraft (+2 attack), **8** for Warding (−1 incoming damage) and **9** for Prospecting (+1 mineral per harvest). Each has five ranks. Choices are permanent in this build. Your class follows Mira’s quest from Wanderer to Bellsmith. The field book lists profession levels and the journal shows gear upgrades.

**N** still manages private friendships and recruitment. **P → G** builds private halls. Public contracts and private member jobs progress separately.

### Character atelier

Press **C** outside other menus. Use **↑ / ↓** to choose a feature, **← / →** to change it, **Q / E** to rotate, and **Tab** for a face close-up. Press **N** to edit the name, Backspace to erase and Enter to finish typing. Press **Enter** again to save your appearance. **Esc** outside name entry discards the draft.

The editor includes face shape, skin, eyes, brows, nose, mouth, markings, hair, ears, facial hair, body frame, height, coat, scarf, trim and mantle. Appearance choices do not change stats. Armor remains equipped when you edit. Starweave upgrades in J change the torso and shoulders. Steel lining adds bracers, trail boots add greaves and the charm adds a gem. Gear is equipped automatically. Inspect it in third person or the editor. First person uses a separate cuff and blade model.

## 0.8.0 • Guild halls and monster exchanges

**Tab** shows the four settlements. Open **L** to compare prices. Use **Left / Right** to choose a settlement, then **T** to track its broker on foot. Follow the orange ring and HUD compass. Approaching a counter unlocks **L → 0** travel to that district’s waystone. At the counter use **E** to trade. Press **1–4** to sell one item or **5–8** for a stack. Check the offer and press **Enter** to confirm. Any other key cancels the quote.

| Settlement | District | Personal property | Guild hall | Member supplies |
| --- | --- | --- | --- | --- |
| Sunstead | Market town | Honeyfield villa | Sun court | Wheat |
| Briarwick | Orchard town | Orchard Hill lodge | Oak longhouse | Wood |
| Highglass | Citadel city | Moonrise Vale manor | Crystal keep | Sky ore |
| Tidecross | Canal city | Deltabank house | Tide pagoda | Salt |

The two towns have a striped spice arcade and apple press respectively. The cities feature crystal spires and a canal bridge. These are compact, open-world districts. Personal cottages have local exterior details, rugs and roof colors. Deltabank adds Tavi the innkeeper as a tenant. The other three properties retain their tenants.

### Local prices in gold per item

| Broker | Core | Wild sigil | Choir shard | Boss crest |
| --- | ---: | ---: | ---: | ---: |
| Sunstead | **8** | 6 | 10 | 24 |
| Briarwick | 4 | **14** | 9 | 26 |
| Highglass | 5 | 8 | **19** | 30 |
| Tidecross | 6 | 10 | 14 | **48** |

Prices are fixed by location. Credited monster defeats still award cores and gold. Regional enemies also drop wild sigils, Choir foes drop shards, and the Hollow Crown and Glass Cantor drop crests. Reserve cores for Mira, friendship quests and crafting before selling.

### Guild construction and visits

1. Complete a friendship favor and invite at least one resident with **F**. Check membership with **N**.
2. Press **P** and select a plot using the arrow keys. The guild site is separate from the private deed. Use **2** to cycle hourly builders, then **G** on the land page to request a quote. Press **Enter** to prepay. Guild and home projects share the local construction slot and builder pool.
3. After completion, **P → 0** visits the district. The hall is north of the garden, with its entrance on the south side. Press **E** at the door. Only recruited members gather for the visit. Their contracts pause during the meeting and resume when you leave with **R**.
4. Speak to a member with **E** to check their assignment. At the back counter press **E** to collect supplies. Each independent job completed by a guild member adds one local item to every tier 1 hall, up to 20 per hall. Traveling companions do not complete independent jobs.
5. Recruit a second member. Use **P → G** again to upgrade to tier 2. Each completed member job now deposits two items, with storage for 40. Hall upgrades add height and storage chests. Halls do not generate rental income.

## 0.6.0 • Homesteads

Press **P** to manage property. **Left / Right** cycles plots. **Tab** switches between land and farming while this menu is open. The map marks each plot with a square. You can also walk to the sign at the south end of a plot and press **E**.

| Plot | Deed | Rent per minute per cottage tier |
| --- | --- | --- |
| Honeyfield | 35 gold | 3 gold |
| Orchard Hill | 75 gold | 6 gold |
| Moonrise Vale | 120 gold | 9 gold |
| Deltabank | 150 gold | 12 gold |

### First harvest

1. Earn 35 gold. One option is to gather six sky ore and fill three lantern orders with J then 4 three times.
2. Open P on Honeyfield. Press **1** to review the deed, then **Enter** to buy. Each deed includes two beds and two seeds of each crop.
3. Press **Tab** and **1** to select wheat. Press **0** to visit. Walk north from the sign toward a raised bed on the right.
4. Press **E** to plant, then **E** again to water. Watering is needed only once. Close menus and play for 45 seconds. Press **E** at the ripe crop to harvest. Crops never wither.
5. Use your harvest at the kitchen or sell it after constructing a farm shop. Harvesting raises Farming to a maximum of Lv 10. Base yield is three, with one extra at Lv 3, another at Lv 6 and one more while Harvest Pie is active.

| Farming page | Seed | Base growth | Sale per item |
| --- | --- | --- | --- |
| 1 | Wheat | 45s | 3g |
| 2 | Berry | 65s | 4g |
| 3 | Herb | 75s | 5g |
| 4 | Mushroom | 90s | 6g |

**5** buys four selected seeds for four gold. **6** sells one selected ingredient from the shared pack through the selected property's shop. The page lists crops and times for each bed. The selected seed is shared between plots and defaults to wheat on launch.

### Construction crews

Press **P**, then **2** to compare builders. A game hour is 20 seconds of active play. A project takes its base seconds divided by builder speed, rounded up to the next whole second. Multiply those seconds by the hourly rate and divide by 20. Round the final wage up once to whole gold. Base costs and materials are separate.

| Builder | Speed | Gold per game hour | Tier 1 cottage hours | Wages | Total with 32g base |
| --- | ---: | ---: | ---: | ---: | ---: |
| Ren | 1× | 16 | 2.50 | 40g | 72g |
| Tala | 1.6× | 28 | 1.60 | 45g | 77g |
| Orrin | 2.5× | 48 | 1.00 | 48g | 80g |

A first cottage also uses three wood. Select a project and press **Enter** to prepay the full quote. Any other key cancels before payment. Each builder and property handles one project at a time. The panel tracks worked hours and prepaid wages. Existing 0.6 jobs finish at the original flat fee with no additional charge.

| Land page | Action |
| --- | --- |
| 3 | Build a rental cottage or upgrade it through tier 3. Each tier adds the plot's base rent |
| 4 | Expand from two to six beds |
| 5 | Add a spring well that automatically waters existing and future crops |
| 6 | Build a farm shop for produce sales |
| 7 | Build a greenhouse after expanding. Growth speed doubles |
| 8 | Cycle through four roof colors for free |
| 9 | Collect accrued rent. Each plot holds up to 300 gold |
| 0 | Travel to the selected owned plot outside the Choir |

### 0.7.0 • Tenants and away progress

After a cottage is finished, travel to the plot with **P → 0**. Walk to the cottage door and press **E**. Nell lives at Honeyfield, Bram at Orchard Hill Sora at Moonrise Vale and Tavi at Deltabank. Approach the tenant and press **E** to hear a request. Press **E** again to give the item from your pack. Each of three favors adds one gold per active minute to that property's rent. **R** leaves immediately. You can also use **E** near the interior door.

Properties advance during unpaused gameplay. Press **O** in the property menu to enable optional away progress. Close the game window normally to record departure. The next load credits elapsed real seconds up to 480 seconds, one game day, for construction, crop growth and rent only. Force-stopping the process may skip the departure save. The option starts off.

## 0.5.0 • Hearth and Hammer

**First outing.** From spawn turn around and follow the road south. Use **E** near the wood pile, berry bush and grain. A pair of hares lives past the last houses. Walk back north to the village. The smithy is west of spawn, the kitchen east. Press **Tab**, then **0** to return from a linked waystone or spend a teleport stone.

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
| Frostwatch | Wood, mushroom, berry | Stag |
| Sunspire Quarry | Wood, mushroom, herb | Boar |
| Amber Bazaar | Wheat, wood, berry | Hare |
| Reedwater | Berry, mushroom, wood | Boar |
| Firefly Grove | Mushroom, herb, berry | Stag |
| Windmill Downs | Wheat, wood | Hare |
| Ashen Keep | Wood, herb | Boar |
| Starfall Ruins | Mushroom, herb, berry | Stag |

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
3. Return to that person with **one sky ore and one monster core**. Press **F** to deliver them and earn friendship. Press **F again** only if you want to invite them to your guild.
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

Press **Tab** for a north-up map. Visit the eight outer waystones on foot. **E** links a stone and grants ten gold once. On the map use **1–8** to travel to linked stones or **0** to return to Bellflower. The map is unavailable inside the dungeon. The minimap shows nearby waystones in gold, enemies in red and people in green. Its gold ring points toward your current starter objective.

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

A 0.8 save is copied to vale1.json.v08.bak before adding appearance and public card data. Existing characters keep their original class, equipment and professions, and start at public rank F. A 0.7 save is copied to vale1.json.v07.bak before adding district data. A 0.6 save is backed up to vale1.json.v06.bak before conversion to hourly contracts. An existing 0.5 save gets a vale1.json.v05.bak copy before migration. Deeds, construction time, worker assignments, uncollected rent, seeds and bed states persist. A 0.4 save gets a vale1.json.v04.bak backup on first migration. Inventory, permanent equipment, professions, completed orders and remaining meal effect time persist. Tracking, cooldowns and patch depletion reset on launch.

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

This is a source prototype. Characters use articulated procedural meshes. Dialogue and adventurer behavior are scripted. Houses block movement but some scenery has no collision. Interiors for other buildings, an open market and native release builds are still pending.

- [Development and release guide](DEVELOPMENT.md)
- [Planned milestones](ROADMAP.md)
- [Changes by version](CHANGELOG.md)
- [Report an issue](https://github.com/skullrider0/Echoes-of-the-Ascendant/issues)
