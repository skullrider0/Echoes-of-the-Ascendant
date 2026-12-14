# Proposed milestones

[0.12.0](CHANGELOG.md) updates the characters and creature models. The phases below are plans. The current build is offline and single player.

## Next • More quests and improved AI

- Author linked quests across Bellflower, the mine and outer settlements. Include dialogue choices, gathering and trade objectives, escort work and repeatable contracts with distinct rewards.
- Give NPCs daily schedules, more reliable routes, memories of completed favors and reasons to work together. Improve combat movement, group awareness and retreat behavior.
- Verify that two different quest outcomes persist after reloading, companions return from distant jobs and independently progressing NPCs can finish a job without blocking the player.

## Then • Unraid co-op for 4–8 players

1. Build a headless Godot server with a persistent world directory, backups, clean shutdown and an Unraid container template. Keep single-player saves separate and test restore before migration.
2. Give each player a stable identity. The server validates movement, combat, quest credit, crafting, purchases and loot. Keep cosmetic selections and equipment synchronized when players join late or reconnect.
3. Provide repeated residential plots with stable settlement, template and plot IDs. Allow different players to own the same style of house. Give each plot independent storage, farms, rent, workers, access rights and upgrades. Keep private guild halls and public branches distinct.
4. Test four and eight concurrent players, competing deed purchases, simultaneous harvesting, a reconnect during construction and a full server restart. Confirm each player returns to the correct home with no duplicated items or lost progress.

## Ongoing checks

Review desktop performance in both cameras, including the mine and Choir. Check character editing on Bazzite, build migration tests and preserve offline play. Future art work can add custom skeletal rigs and town-specific interiors.
