# Working on Echoes

The goal is a single-player world that feels shared. Other adventurers should pursue their own goals, remember the player and react to events. Keep both camera modes playable, combat real-time and the world functional offline. Use original characters, lore and art. Record sources and redistribution terms for any third-party assets.

## Start a change

1. Read the [roadmap](ROADMAP.md) and [changelog](CHANGELOG.md). Check open issues for related work. Describe one observable result and how to test it.
2. Start from a clean checkout. Run the baseline test below before editing.

```sh
git switch main
git pull --ff-only origin main
git switch -c feature/kite-memory
```

3. Make one focused change. Add a regression check. Update the Unreleased section and any affected controls or save notes.
4. Review `git diff --check` and `git status --short`. Stage only relevant files, commit and run `git push -u origin HEAD`. Open a pull request to main covering behavior, test evidence, save compatibility and outstanding limitations. Include a screenshot for visible changes when possible.

## Code map

| Location | Responsibility |
| --- | --- |
| project.godot and vale.tscn | Window, compatibility renderer and root scene |
| vale.gd, _ready and actor | Map, HUD and initial state |
| adventurer.gd | Character geometry, joints, locomotion, roll and attack poses |
| scenery.gd | Lighting, village details and blossoms |
| _input, _process and walk | Controls, camera placement, movement and timers |
| begin_cut, animate_player, strike, hit and tick_enemy | Damage, credit, respawns and boss state |
| tick_folk and interact | NPC routes, party, gathering and quest transitions |
| ledger.gd | Save validation, migration, field forge and journal |
| choir.gd | Dungeon transitions, encounters and area warnings |
| radar.gd and atlas.gd | Local minimap, regional positions and travel |
| social.gd | Membership, favor gates, companion choice, job routing and ranks |
| frontier.gd | Eight destinations, waystones and regional spawns |
| commission.gd | Public branches, contract objectives, card, levels and skills |
| mirror.gd and appearance.gd | Preview viewport, character settings, hair meshes and armor geometry |
| settlements.gd | Settlement architecture, counters, local prices, hall meetings and supplies |
| cottage.gd | Interior, tenant requests and entrance handling |
| estates.gd and estate_art.gd | Deeds, contracts, timed farming, property panels and site meshes |
| trades.gd | Field book, gathering, animal movement, recipes, meal effects and orders |
| field_art.gd | Station, supply and wildlife geometry |
| vale.gd, check_game, test_expansion, test_world, test_trades and test_estates | Headless progression scenarios |

Extract systems incrementally as they grow. For example, separate save loading and validation before expanding NPC memory. Keep existing behavior covered during each move.

## Test before merging

Use Godot 4.7.2 Standard from the repository root.

```sh
godot --headless --quit-after 6 -- --test
```

Require the PASS line and no script errors or failed assertions. The test uses user://test.json and user://migration-test.json plus a test backup. Require all nine PASS lines. Extra fixtures cover a pre-friendship save and its backup. It directly invokes some actions, bypassing normal cooldowns and movement. It checks state changes, not rendering or full save restoration.

For a manual pass, back up your normal save and move it aside first.

- Start fresh. Talk to Mira, gather two ores and collect two cores. Return and confirm Bellsmith unlocks exactly once.
- Toggle V near a house and in the meadow. Check mirrored slashes, overhead finisher, first-person dip, roll landing, visibility, aim, dodge, pulse cooldown, pause and resume in both views.
- Watch Pip hunt. Earn Kite’s friendship, invite him, choose him in N, then dismiss him. Check credit on shared kills. Get healed by Jun and test recovery after defeat.
- Defeat the Crown. Restart and check class, inventory, party and victory. Confirm the boss stays gone. Restore your backup after testing.
- Record OS, Godot version, commit, steps, expected and observed results. For Linux graphics issues include GPU, driver and Wayland or X11.

- Verify the minimap, J menu, G recall, M audio toggle and lantern orders at night. Enter the Choir with Kite and alone. Test retreat, flask cooldown, boss warning, victory and repeat difficulty.
- Verify old saves are backed up, then restart twice. Confirm NPC levels, bond, orders and gear persist.

- Start with no guild members. Confirm E and G cannot recruit. Use F to accept a favor, revisit its stone, deliver materials, then invite. Test a meeting and solo travel. Observe a full job circuit on the map by closing it between checks.
- Inspect the eight spokes and perimeter roads in both camera modes. Check labels and movement near landmarks. Verify the first town return and linked travel on Tab.

- Check all B pages on a desktop, track each species, test changes to movement near houses, verify the smithy timing marker and kitchen text. Confirm that eating food works in the dungeon. Check both a miss and a perfect smelt.

- Inspect plot signs, travel arrivals, bed selection, scaffolding, finished cottages and roof colors in both camera modes. Hire different crews on two sites. Exit during construction and crop growth, restart and check that materials were charged only once.

- Compare each builder on a first cottage. Verify 72, 77 and 80 gold plus three wood. Check the entrance, furnishings and tenant interactions in both camera modes. Exit the window normally with away progress enabled and verify rent on two subsequent loads.

- Test a single-item sale, stack cancellation and price comparison away from the counter. Build a hall on undeveloped land, check nonmember exclusion, then return after a member completes a job. Walk through each district and check both camera modes near counters, cottages and halls.

- Test E at all public branches, accept a gathering contract before joining a private guild, then turn it in elsewhere. Check that harvest quantity bonuses count as one action. Verify the card after resuming. Check C in both camera modes and inspect the face, mantle and boots during rolls.

## Save compatibility

card_version 1 adds contract progress, skill allocations, a name and look0 through look17. Keep the option indices in appearance.gd stable. Names use a dedicated string check before numeric validation. District-era saves are backed up with .v08.bak. Stable desk order is Bellflower, four settlements in district order, then eight regions clockwise from north.

district_version 1 adds a fourth estate, market discovery bits, trophy counts and two per-plot fields for hall tier and stores. Project 6 is a guild hall and may run without a personal deed. Keep the estate count separate from the three-builder pool. Preserve the district index order across rates, art, contracts and saves. An estate_version 2 save without district data gets a .v07.bak backup.

Estate version 2 adds prepaid duration, labor and tenant favor counts. Existing version 1 jobs with zero recorded duration remain prepaid. The .v06.bak copy precedes the first version 2 write. The optional away_since timestamp is consumed once at startup. Use a temporary XDG_DATA_HOME when testing migrations outside the built-in test mode.

estate_version 2 stores fields prefixed lot0 through lot2, shared seed counts and farming harvests. Worker and project IDs are one-based with zero for idle. Check estates.gd defaults and validation before adding projects or changing caps. Progress uses whole active-play seconds. First load of a trades-era save creates a .v05.bak sibling.

trade_version 1 adds flat numeric keys via trades.gd defaults. Values are initialized before ledger validation. A social_version save without trade_version gets a .v04.bak backup. Keep the meal IDs stable because buff stores the one-based index and remaining stores whole seconds.

The social_version 1 extension uses numeric npc0 through npc3 fields for Mira, Kite, Jun and Pip. Friendship runs from 0 (unknown) to 4 (invited). The active field is one-based with 0 for solo. The party flag mirrors Kite only for legacy bond logic. Unextended schema-1 saves are backed up to .v03.bak and start solo. The visited bit mask follows clockwise compass order starting at north.

Schema 1 adds the defaults in ledger.gd EXTRA. Loading a legacy file first creates a .v02.bak sibling. Writes use a temporary sibling followed by rename. A load error disables saving for that session. Arena progress and timers are intentionally transient.

The original unversioned JSON stores ore, cores, quest (0 new, 1 accepted, 2 forged), party, won and kills. Preserve user://vale1.json and the project name unless providing migration. For new fields, supply defaults for missing keys. Test fresh, partially complete and victorious saves. Before changing existing fields, add a versioned migration and a backup. Never overwrite an unreadable save during recovery. Use synthetic fixtures in Git.

## Publish an update

1. Use a patch increment for fixes and a minor increment for new playable systems during 0.x. Move Unreleased entries to a dated version and match the README version.
2. Test the merged commit from a clean checkout. Record which platforms actually ran. For desktop builds, install matching Godot export templates, create Linux and Windows presets and test each export on its target platform before labeling it verified.
3. Tag the tested commit with an unused version, for example `git tag -a v0.1.1 -m "Bellflower fixes"` then `git push origin v0.1.1`. Create a GitHub Release with changes, known issues, save instructions and available builds. Label source-only releases clearly.
4. If a regression ships, document it, revert the responsible change through a pull request and issue a new patch. Keep existing tags intact. Give players the previous version and matching save recovery steps.

## 0.10.0 skill system

Keep row and column order stable in talent_catalog.gd. Each row contains an event, a player-facing action and five name:effect:interval entries. Add successful action hooks through talents.fire. Batch identical sales with the amount parameter. The returned damage applies only to the current hit. Give new inventory effects a numeric save default first. Update SKILLS.md when tuning values.

The additive talent_version 1 schema uses tree0 through tree64 as five-bit masks, ev_ counters, two 25-bit discovery masks and slot0 through slot4 holding one-based IDs or zero. Keep SECRET order stable. Timed effects and shields expire on restart. The ledger backs up a card save without talent_version to .v09.bak before conversion. Old contracts count for shared points, while practice and discovery counters start fresh.

For a manual pass, open T in both cameras, check long clues, refund a branch, try a locked Bellsmith node, then load a save with five discoveries equipped. Check a bulk sale against the equivalent single sales.

## 0.11.0 interface and world

Run both checks from the project root in Godot 4.7.2. A failed GDScript assertion can still return a successful process exit. Read the entire log.

```sh
godot --headless --quit-after 6 -- --test
godot --headless --script test_interface.gd --quit-after 180
```

Expect nine gameplay PASS lines and five interface PASS lines with no script errors. The interface scenario uses user://interface-test.json and recreates that test file. It injects mouse coordinates in the 1280 × 720 design viewport. Check actual DPI scaling, text sizes, lighting, depth, both cameras, audio and frame pacing on desktop.

- interface.gd handles pointer hit regions and HUD drawing. Register interactions in the same draw pass as their visual control. Keep timed actions in trades.gd, independent of frame rate.
- branch.gd uses one public interior with the current branch ID. Keep the saved order in commission.gd stable. guild_book.gd presents rank, objectives, trophies, services and party state.
- ironvale.gd owns seams, camera bounds and pick models. geology.gd creates the shared rock materials. Keep mineral deposits clear of branches and test E interaction from both sides of new landmarks.
- wilds.gd places encounters, trails, woodland and grass instances. Change the road length, waystone locations, world bounds, minimap and atlas together. Keep interior coordinates beyond the world boundary.
- bestiary.gd animates creatures. profiles.gd builds cross sections shared with character models. Keep damage resolution in the simulation.
- Saves add one boolean, introduced. Missing values open the editor with current choices. Keep existing and Save both dismiss the one-time prompt. The tutorial, temporary picks, seams, unfinished crafting and room positions reset at launch.

## 0.12.0 model pipeline

The two test commands above remain current. The interface suite covers the Raven preset, seven hair options, independent flashes and shared mesh resources. Keep appearance indices stable. New hair colors occupy indices 8–10. Older builds cannot read saves using those indices. Select a legacy color and save before rolling back.

- portrait.gd creates eyes and the swept hairstyle. Keep blink pivots independent of brows, glasses and face details. At extreme frame and height settings, inspect zoom and full-body views.
- regalia.gd attaches armor, sleeves and cloak to existing pivots. atelier_mesh.gd provides tapered curves and raised plates. Check turning, sprint, roll, mining, equipment and cape clipping in both camera modes.
- creature_mesh.gd combines static parts per bone, grouping glow separately. Cache keys include the visual variant. Add any new animated joint to both capture and reconstruction. Never share a mutable pose or flash material across enemies.
- docs/model-preview.jpg is an offline projection of the constructed meshes. Desktop verification should cover material colors, alpha, glow, edge aliasing and performance in a dense pack.

## 0.13.0 field systems

Run the two previous checks and this third scenario. Expect five additional PASS lines and no errors.

```sh
godot --headless --script test_field.gd --quit-after 100
```

The scenario recreates user://field-test.json. It covers hostile placement, invasion cleanup, herd behavior, mineral location, paid and free travel, inventory use and both camera tool models.

- belt.gd owns slot selection and draw state. Tool presentation follows the current character rig. Slot selection resets on launch. Keep attack validation at impact as well as at input.
- roads.gd handles all overworld travel. Use roads.travel for new menu paths. Keep choir.warp for interior transfers, respawns and approved travel. Save defaults add teleport_stones and the four-bit town_links mask. Existing discoveries, deeds and halls also grant destination access.
- roads.start_invasion(zone, seconds) is a local simulation hook. Zone 0 is Bellflower, 1–4 follow district order and 5–12 follow clockwise waystone order. Only one event may run at a time. The game has no network scheduler. End or expire events before unloading a world. Raid state resets on restart.
- ironvale.gd assigns minerals to mine walls. Keep mineral keys out of wild patch tables. herd.gd coordinates each group's route, spacing and alarm. Individual animals retain health, movement and respawn state.

## 0.14.0 inventory

Keep belt.gd ITEMS append-only. quick_0 through quick_9 store one-based item IDs with zero for empty. Older saves default to empty slots. Live drops debit inventory once. Save a snapshot that credits outstanding bags without changing live counts. Reload reconstructs the pack without spawning bags. Replace this local recovery rule with authoritative shared ownership before enabling network transfers.

Run the same three tests above. The field scenario also assigns a pick by clicking, checks ore and ingot stacks, reloads the saved totals and recovers both bags. On desktop check the full inventory, item art and throw arc in both camera modes.

## 0.15.0 territories

Run `godot --headless --script test_dominions.gd --quit-after 80` alongside the three previous scenarios. Expect three new PASS lines, 22 in total. Check both cameras at the gate and in all rooms on desktop.

The additive counters dew_marks, dew_wins and vesper_wins default to zero. Only marked Glasswind population members contribute to the hunt through credited kills. A saved threshold restores the Regent on startup. Castle rooms temporarily use the Choir arena coordinates and combat target list. Always call leave on retreat or defeat to restore the original enemies. Castle progress within a run is transient.

## 0.16.0 Lantern Road

Run `godot --headless --script test_lanterns.gd --quit-after 100` in addition to the four previous suites. Expect 25 PASS lines overall. The new scenario uses user://lantern-test.json. Check the full escort route visually and review both story choices in the book.

The six lantern_ counters in lanterns.gd default to zero. Step 0 is the offer, 1–5 are story chapters and 6–8 rotate. Path stores the last reached waypoint. Choice 1 supports Mira, 2 supports Jun. Sales count completed Sunstead core sales. Target snapshots the next required victory and runs counts repeatable turn-ins. Existing assignments stay separate.

NPC departure windows in world hours are Mira 06–20, Kite 05–23, Jun 07–21 and Pip 08–22. In-progress trips finish before rest. A colleague ahead in completed jobs reduces work time per stop. The world regression advances the in-game clock over the original 720 seconds of simulation.
