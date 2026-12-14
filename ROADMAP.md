# Proposed milestones

[0.16.0](CHANGELOG.md) adds Lantern Road and companion routines. The game is still offline and single player.

## Completed • First quest and AI expansion

Lantern Road covers escort checkpoints, a lasting supply decision, a local sale, two boss targets and rotating jobs. NPCs rest between shifts, share job benefits, remember the shipment and respond to combat warnings. Keep testing route clearance as towns expand.

## Next • Unraid co-op for 4–8 players

1. Build a headless Godot server with a persistent world directory, backups, clean shutdown and an Unraid container template. Keep single-player saves separate and test restore before migration.
2. Have the server schedule and broadcast timed settlement invasions. Synchronize the targeted settlement, invaders, expiry and safe-zone restoration for joining clients. Give each player a stable identity. The server validates movement, combat, quest credit, crafting, purchases and loot. Keep cosmetic selections and equipment synchronized when players join late or reconnect.
3. Provide repeated residential plots with stable settlement, template and plot IDs. Allow different players to own the same style of house. Give each plot independent storage, farms, rent, workers, access rights and upgrades. Keep private guild halls and public branches distinct.
4. Test four and eight concurrent players, competing deed purchases, simultaneous harvesting, a reconnect during construction and a full server restart. Confirm each player returns to the correct home with no duplicated items or lost progress.

## Ongoing checks

Review desktop performance in both cameras, including the mine and Choir. Check character editing on Bazzite, build migration tests and preserve offline play. Future art work can add custom skeletal rigs and town-specific interiors.
