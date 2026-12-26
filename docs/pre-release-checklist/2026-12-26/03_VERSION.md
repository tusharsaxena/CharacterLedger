# CharacterLedger: version proposal, 2026-12-26 (releasing-§3)

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Proposed: **2.2.0 (minor)**; written by c6a1699 "Release 2.2.0" (TOC `## Version: 2.2.0` at HEAD)

## The owner's ruling

- The owner ruled 2.2.0 for every addon (2026-12-26, after the first bumps were pushed and synced): "for all of the addons, make them a minor version increase - so they should all be on 2.2.0 now" (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md). The record names 2.2.0. Here releasing-§3's own proposal is also 2.2.0 (minor), so the ruling and the proposal agree; nothing was re-bumped.

## The commits that set the level

- c1e9faa "IR-R-CharacterLedger: #141: waypoints on the shared provider list, settings migrated": **minor**. A new settings row, Show waypoints with (Automatic, TomTom, Character Ledger's arrow, Chat only), replaces Waypoint method and Arrow source. Not breaking: schema step 23 carries the stored values.

## Raised or lowered from the helper

- The helper ranked 06eb675 "README: Usage in feature sub-sections" minor from its words. Lowered to wording: it restructures the README and adds nothing a player can use. c1e9faa sets the level, so it stays minor.
- The other commits (TS3-1/TS3-2 sample label, PL-R perf work, #140/#142/#161/#162 adoptions, re-vendors, docs, REL restamps and rulings, and the release battery's 76809a8 and c63b7cf refactor and perf ceiling) are fixes or none; c6a1699 "Release 2.2.0" is the bump itself.

## Flags

- "default key(s) removed since the tag with no re-add: method": `waypoints.method` left defaults/Profile.lua and step `{ to = 23, run = waypointProviderShared, perProfile = true }` (core/Database.lua) folds a stored method "chat" into provider "chat" before dropping it. A migration carries the value: not major.
