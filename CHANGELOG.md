# Changelog

## Unreleased

No pending changes recorded.

## 0.16.0 — 2026-12-14

- Added Lantern Road to the public guild, with five linked chapters and three recurring assignments independent of the ordinary contract slot.
- Added courier checkpoints, a permanent shipment choice and location-specific trade credit.
- Added NPC shifts, assistance from colleagues, improved travel speed, danger avoidance and regrouping at low player health.

## 0.15.0 — 2026-12-14

- Added a repeatable Glasswind slime hunt, persistent summon progress and the crowned Dew Regent.
- Added a lantern trail, Castle Vesper, three combat rooms, Count Vesper and separate boss rewards.
- Added map and combat indicators and a dedicated encounter regression suite.

## 0.14.0 — 2026-12-14

- Replaced preset slots with ten empty shortcuts. Open I to bind inventory items or clear a slot.
- Added material icons, one-item and full-stack tosses, labeled bags, pickup and recovery on reload.
- Updated combat, gathering and mining to follow the selected item in any slot.

## 0.13.0 — 2026-12-14

- Added a ten-slot hotbar with tool models, cooldowns, inventory counts and a timed sword draw.
- Moved all four mineable resources into regenerating rock walls. Updated the map, starter guidance, regional resources and gathering tracker.
- Added four deer herds with grazing, shared threat response and regrouping.
- Protected 13 settlement areas. Added an invasion entry point for future world events. No automatic invasion schedule is enabled.
- Centralized waystone travel, added 20-gold single-use teleport stones at public registrars and removed free remote broker and property visits.

## 0.12.0 — 2026-12-14

- Added the optional Raven preset, three two-tone hair colors, new swept locks, layered eyes, blinking, shaped armor, gauntlets, boots and pleated cloaks.
- Rebuilt slimes, golems, bats and vampires with continuous wing membranes, articulated plates, fins, facial features and clothing. Mesh resources are shared while damage flashes and poses remain independent.
- Added a model preview and expanded interface tests. The save schema is unchanged. Older builds require switching to a legacy hair color before downgrading.

## 0.11.0 — 2026-12-14

- Added first-launch customization, a replayable tutorial, compact HUD, pointer controls, illustrated recipes and cancellable timers.
- Moved public contract counters inside 13 branch halls. Added six guild tabs, rank seals, quest selection, rewards and skill services.
- Expanded the movement radius from 102 to 474 m. Added sprinting, distant settlements, woodland gathering, deer, slime plains and a mine with twelve regenerating wall sections.
- Added procedural stone and metallic inclusions, reshaped character profiles, new creature rigs, animated attacks and hit reactions.
- Added an isolated interface scenario alongside the gameplay tests. Desktop graphics and frame pacing still require review.

## 0.10.0 — 2026-12-14

- Added 75 universal, 50 class and 200 profession passives. First practice teaches profession roots automatically. Branch points and refunds are separate from guild card upgrades.
- Added 50 discoveries with clues and five shared slots. Count bulk broker sales per item.
- Added the T menu, skill reference, saved counters and a one-time .v09.bak for existing card saves.

## 0.9.0 — 2026-12-14

- Added five public Adventurers’ Guild counters and eight outposts separate from personal guilds. Added six repeatable level-matched jobs, ranks F through S, the K card and three upgradeable skills.
- Added the C character editor with a rotating preview, name and 18 appearance choices. Updated character faces, layered hair, coats and visible auto-equipped gear. World geometry is unchanged apart from public desks.
- Added a 0.8 backup and persistence for contracts and customization. Eight headless scenarios passed. A separate restart test covered all desks and a resumed gathering job. Live desktop rendering remains unverified.

## 0.8.0 — 2026-12-14

- Added Sunstead, Briarwick, Highglass and Tidecross, distinct regional buildings, a fourth deed and a new tenant.
- Added member-only, two-tier guild halls. Guild members gather inside and provision halls by completing independent work.
- Added wild sigils, Choir shards and boss crests, with distinct regional rates for these and existing cores. L compares rates and tracks brokers.
- Seven headless scenarios passed. A separate 0.7 migration and restart test verified all four counters and halls. Desktop visual review is pending.

## 0.7.0 — 2026-12-14

- Replaced flat builder fees with prepaid hourly wages based on actual construction duration. Existing contracts retain their original price.
- Added furnished rental cottages, three named tenants, nine requests and persistent rent increases.
- Added optional away progress for jobs, crops and rent, capped at one game day per normal shutdown.
- Six headless scenarios and a separate 0.6 restart check passed. Desktop rendering and play feel remain unverified.

## 0.6.0 — 2026-12-14

- Added a P property menu, three deeds and three named contractors with separate fees and work speeds.
- Added visible construction sites, three cottage tiers, roof colors, rent collection, garden expansions, wells, farm shops and greenhouses.
- Added four farm crops, planting, watering, growth, sales and farming ranks. Produce shares the existing cooking inventory.
- Added a 0.5 migration backup. Headless purchase, crop, sale, rent and restart scenarios passed. Live visual testing is pending.

## 0.5.0 — 2026-12-14

- Added a village smithy and kitchen, seven forge recipes, optional timed smelting, five dishes and four rotating supply orders.
- Added 54 regrowing patches, 18 roaming animals and four professions. B opens the field book and Tab shows regional resources on the world map.
- Preserved existing Bellsmith upgrades and guild progress. Version 0.4 saves receive a migration backup before the first write.
- Headless gameplay and legacy restart checks passed. Live desktop rendering and timing feel remain unverified.

## 0.4.0 — 2026-12-14

- Expanded the overworld from radius 29 to 102 with eight themed destinations, roads, 16 extra ore veins, 16 regional enemies and linked waystones.
- Added Tab travel, live NPC tracking, the N roster, scheduled meetings and four personal favors. F handles friendship and invitation separately.
- Replaced instant recruitment with an empty starting guild and one optional active companion. Preserved legacy history and added a pre-migration backup.
- Added independent contracts and two three-rank skill branches per resident. Level now follows contract and skill progression. Retired Jun’s old village-only routine.
- Headless progression, migration and independent simulation checks passed. Desktop visual checks are pending.

## 0.3.0 — 2026-12-14

- Added the repeatable Sunken Choir, guard waves, Glass Cantor, escape and clear rewards.
- Added the field forge, ranked blade and coat, lantern commissions, gold and healing flasks.
- Added persistent NPC kill counts, Kite’s shared history and bond bonus, Jun’s daily route and a day/night cycle.
- Added a guild journal, minimap, damage numbers, sound cues and companion recall.
- Added versioned save migration with a legacy backup and write protection on load failure.

Both headless scenarios passed. Rendered desktop playtesting is pending.

## 0.2.0 — 2026-12-14

Added articulated characters, directional rolls, buffered three-cut combos, blade trails and impact sparks. Damage now resolves during the swing. First person uses a separate view model and a steady camera dip. Added flowering trees, building trim and warmer lighting. Save format unchanged.

Headless checks cover roll posture and one damage event per cut. Offline pose projections reviewed. Live rendering and input feel still need a desktop playtest.

## 0.1.0 — 2026-12-14

Initial source prototype. Bellflower Vale includes two camera modes, real-time combat, gathering, a Bellsmith quest, a boss, a recruitable companion and scripted adventurers. Local saves retain quest and party progress. Adventurer levels reset at launch.

Headless scenario passed on Godot 4.7.2. Visual review and desktop export tests are pending.
