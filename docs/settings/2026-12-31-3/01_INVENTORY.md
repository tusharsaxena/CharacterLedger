# 01 - Inventory: Ka0s Character Ledger, 2026-12-31, third run

- **Addon:** Ka0s Character Ledger 2.2.0 (`CharacterLedger.toc`), branch `feat/2026-12-30-pre-release`, read at `7f67502`.
- **Vendored LibKa0s:** v1.152.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.154.0
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `e0d5927`, equal to `origin/master`. The last run read the same commit.
- **Clients:** WoW Forever only.
- **Follows:** `docs/settings/2026-12-31-2/` and, for the tables, `docs/settings/2026-12-30/`.
- **Why again:** code changed after the last run. The standard did not, so only what the changed files can affect was read again.
- **How it was read:** every row out of the live schema (`NS.Schema`) of a headless load, compared line by line with the last run's dump. The searches for looks, sizes, timers and thresholds ran on the lines changed in `core/`, `modules/` and `settings/` since `50ff69d`.
- **Requests:** no open issue on GitHub, and no comment in the CurseForge journal.

## What changed since the last run

| Commit | Read again | What a player sees |
|---|---|---|
| `2bd98c9` Seeds | defaults/SkillCatalog_Forever.lua, locales/enUS.lua, modules/Journal.lua | a Poisons row under Other skills, and its two *Hide* boxes; Galestrider Riding counts as Riding |
| `d6bf764`, `5501b5b`, `86cd9ba` Debug trace | 29 files in modules/, core/Bus.lua, settings/Schema.lua | nothing outside the debug console and the diagnostics report |
| `94cc801` TS5-1 | defaults/Preview_Forever.lua, modules/Preview.lua | test mode has a Rogue among its characters |
| `17bde84` SM-37 | modules/RowTooltip.lua, core/CharacterLedger.lua | *Show row tooltips* and *Show click hints* take effect when they were changed while the addon was off |
| `1aee644` SM-39 | modules/GroupsSnap.lua | a dragged window no longer aims at a block that is fading out |

## Settings rows

633 rows, 609 of them drawn; the last run had 631 and 607. The other 631 are the same, line for line. The two new ones:

| Page | Section | Path | Type | Label | Label chars | Tooltip | Default | Composed by | Read by |
|---|---|---|---|---|---|---|---|---|---|
| Rows | Other skills | `skills.hidden.poisons` | bool | Hide Poisons | 12 | Leave this row out of the window and the detached blocks. The row menu's Hide sets it too. | off | the addon, one pair for each skill | the Skills window and the detached blocks |
| Rows | Other skills | `broker.tooltip.hiddenSkills.poisons` | bool | Hide Poisons in the LDB tooltip | 31 | Leave this row out of its feed's LDB tooltip. The tooltip's row menu's Hide sets it too. | off | the addon, one pair for each skill | the feed's LDB tooltip |

The page draws the pair as one line with two eyes, between Lockpicking and Riding.

## Density (options-ui-§34)

The Rows tabs are host lists and are not counted, so the last run's table stands. The tabs it lists over a ceiling are kept by the owner's ruling (D-8, 2026-12-31).

## Elements and knobs

The searches find no new look, size, timing or threshold. The one new constant, `SL.NOTE_MAX` (modules/SharedList.lua), limits a debug line and reaches no player.

| Mark | Last run | Now |
|---|---|---|
| A row, a token, a library field or a slash option | 41 | 41 |
| Fixed by design (`docs/settings-panel.md`) | 24 | 24 |
| No control and no record | 0 | 0 |
| Cannot apply | 1 | 1 |

Each register row's value was read against the code again. All are as written, and no *Re-open when* has come true.

## Baseline

| Check | WoW Forever |
|---|---|
| `lua tests/run.lua`, serial and with 4 jobs | 1518 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 242 files |
| `python3 -m pytest tools/seeds` | 40 passed |
| `lua tests/perf.lua` | 63 budget checks, 0 over |
