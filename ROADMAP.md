# Proposed milestones

These are planning targets. See [the changelog](CHANGELOG.md) for implemented work.

| Target | Focus | Playable acceptance check |
| --- | --- | --- |
| 0.2.1 | Stability | Recover from malformed saves safely, verify both cameras near scenery and test a full run on Bazzite |
| 0.3 | NPC memory and routines | Kite remembers a shared victory after restart. Jun follows a daily schedule. Pip retains levels and comments on the player's progress |
| 0.4 | Crafting and professions | Choose a recipe and material, equip the result and see a measurable difference in combat. Add a noncombat progression route |
| 0.5 | Anime art and combat | Replace articulated primitives with original rigged characters. Show readable attack cues, hit reactions and first-person animations |
| 0.6 | Simulated guild life | Adventurers compete for contracts, trade items and generate event-based chat. Show a leaderboard derived from actual activity |
| 0.7 | Second region | Complete a dungeon with a companion, change a settlement through a decision and revisit the consequences |

## Suggested next issue

Protect existing saves before adding NPC history. Test a truncated file, an original mid-quest file and a completed save. A failed load should preserve the original bytes and show a recovery message. Confirm a valid save still loads after restarting twice.
