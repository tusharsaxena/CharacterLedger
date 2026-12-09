# Test and sim mode re-look, 2026-12-09: the plan (Phase 2b)

Files 01 to 03 are frozen from this approval on; only the ledger below moves.

## Approval

The fix list in `03_FIX_LIST.md` was approved on 2026-12-09 by the run lead of the
`2026-12-09-ADDON_POLISH` run (Ka0sAddonsCommonTasks), acting on the owner's recorded go-ahead for that
run. The run lead asked Claude to answer the open decisions with its best judgment, to drop an item only
if it is wrong or not worth its cost, and to implement the rest. Work lands on the run's branch,
`feat/2026-12-09-addon-polish` (the command's `feat/<date>-test-sim` gives way to the branch the run was
started on). Commit subjects start `TS: `. No version bump. No GitHub writes: upstream items and side
findings go to the run's `plan-data/gaps/` and `plan-data/side-findings/` files.

## Before the first fix: the red baseline

The Phase 1 commit (`b3c51a9`) added this bundle, and its sample people's names in `01_INVENTORY.md` and
`02_COVERAGE.md` turned `tests/test_sample_names.lua` red (1224 passed, 1 failed, 1 skipped). That suite
skips the frozen bundles by directory and did not yet know `docs/test-sim/`. The first commit adds the
directory to its skip list, as a frozen store like `docs/audits/`, before any fix lands.

## Open decisions, answered (Claude's calls, for the owner)

| # | Decision | Answer | Why |
|---|---|---|---|
| D1 | Which P2 rows to take | All of TS-10 to TS-16 | Each is a state the player meets live and cannot see in test mode today, and each costs a fixture row or one state word. |
| D2 | Which P3 rows to take | TS-17 in part (E10 and E11), TS-18, TS-19, TS-20, TS-21. TS-22 is dropped. | The others are cheap and visible. |
| D3 | TS-17: which event-driven features get a step | **E10** (step #11 raises Stormwind across Honored to Revered) and **E11** (a step that takes Tarnished Undermine Real to its cap). **E4, E8 and E12 are left for later.** | E10 changes one number. E11 is one step with a label the scenario already has (`Currency: %s +%d`). E4 needs a level step that moves every weapon's max, E8 a new step kind and a new learned line, and E12 a statistic that the Statistics window reads only while its category is open. The toasts E4 would show are in test mode already (rows 55 and 56). |
| D4 | The state word's spelling (TS-16) | `/cl test empty`. `/cl test` with no word keeps its toggle. `/cl test empty` turns test mode on in the empty state, or switches a running test mode to it. | One English word that names what it shows. The verb row's usage line names it. |
| D5 | TS-16: what *empty* draws | The live pipelines fed a character with nothing recorded: no skill lines, no stats, no reputations, currencies or statistics, an empty Log, no alts (not even this one) and no pins. What the windows draw from that is whatever the same render path draws for a fresh character. | The sample goes through the same render path (preview-mode). An empty view that the addon fakes would test nothing. |
| D6 | TS-11: the permanent bonus | Skinning +5 from *Enchant Gloves - Skinning* (Forever `ItemSparse` 273516, required level 1; Formula 11166 says "+5 skinning"), `source = "item"`. The simulator's world starts without it, as it starts without the lure, because its gloves have no tooltip to read. | A level-22 Hunter can use it, and it is a skill the sample has. Fishing already carries the lure, and a second segment there would move every pinned-feed string the suites and SM-OPT-12 quote. |
| D7 | TS-12: Exalted, Hostile and the header with a bar | Gnomeregan Exiles at Exalted (42,999), Bloodsail Buccaneers (87) at Hostile, and **Steamwheedle Cartel's own header carries its bar** (`withRep`). | Forever's `Faction` table gives Steamwheedle Cartel (169) a `ReputationIndex` (10), so on Forever it is a header with its own standing. The fix list said a sub-header; a top header with a bar uses the same render path (`hasBar`, `modules/RepData.lua:86`) and is what Forever has, so no invented sub-header. Ironforge stays Revered because the Log's crossing row names it. |
| D8 | TS-8: where Darkmoon Faire goes | At the top level, with no header, beside Bloodsail Buccaneers, both listed before the headers (the panel indents a plain faction under the header before it, `modules/RepData.lua` `depthOf`). | Forever's `Faction` table gives both `ParentFactionID` 0 and has no faction 1169 or *Other*. Probe P12 in `docs/forever-probes.md` has no Result, so SM-TS-5 reads the in-game placement. |
| D9 | TS-8: the statistics | Character (130): Times camped (64222), Talent tree respecs (1149). Wealth (140): Total gold acquired (328), Auctions posted (329). Consumables (145): Beverages consumed (346), Bandages used (344). Combat (141): Largest hit dealt (193). Kills (128): Total kills (1197). Deaths (122): Total deaths (60). The tab's order is Forever's `Ui_order`: Character, Combat, Kills, Deaths. | Each id read from Forever's `Achievement` and `Achievement_Category` tables at 1.60.1.71139 (wago.tools, this run's scratchpad). |
| D10 | TS-7: the Honor Points icon | Keep 1455894. | The DB2 row carries icon 0, so no offline source names one. SM-TS-4 reads it in game. |
| D11 | TS-2: how a detached or merged window's strip docks | `dock = "title"` under a holder the window lays over its top area, sized to the band's height (*Always* and *On hover*) or to the drag strip's (*Never*). The body moves down by the strip's offset. | A detached window is a window by preview-mode's definition (it has a title band). The holder is always shown, so the strip never rides the band and never hides with it; with *Never* it sits at the top edge under the drag strip, which the rule allows ("the strip at its top edge"). The strip is never anchored by hand; only the holder is laid, as `NS.Chrome.TitleBar` lays the main window's. |
| D12 | TS-5: the toast stack | Treated as a HUD display, as the fix list does. Recorded as a standard question in the run's gaps file. | Test mode shows it and the player drags it, so a strip is the safe reading. |

## Dropped, with the reason

| ID | Why |
|---|---|
| TS-22 | Wrong to add. The unknown skill line comes from the 1.12 positional fallback that Forever does not reach (the localization-§4 row in `docs/ARCHITECTURE.md` → `## Documented deviations`). A sample of it would show a state the client never draws. |
| TS-17 (E4, E8, E12) | Not worth the cost now (D3). Left for later, not dropped from the matrix. |

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| — | The sample-names suite skips `docs/test-sim/` (the red baseline) | done | 894a50d |
| TS-1 | Reset all settings ends test mode | done | c978ab3 |
| TS-2 | Detached and merged windows carry the test and sim strips | done | b9eb0c4 |
| TS-3 | The Journal carries the sim strip | done | 6691e23 |
| TS-4 | The Main window style tooltip carries the sim strip | done | 6691e23 |
| TS-5 | The test toasts and the sample arrow carry the HUD strip | done | 8dd1ab2 |
| TS-6 | The step panel has no close mark | done | c978ab3 |
| TS-7 | Honor Points is 1792, cap 25,000, no weekly cap | done | 3f1dc19 |
| TS-8 | Forever's statistic ids and no invented *Other* header | done | 3f1dc19 |
| TS-9 | SM-TEST-1 says Guns has no bonus | done | 1d44680 |
| TS-10 | First Aid at its cap | done | 3f1dc19 |
| TS-11 | A permanent item bonus (Skinning +5) | done | 3f1dc19 |
| TS-12 | Hostile, Exalted and a header with its bar | done | 3f1dc19 |
| TS-13 | Tarnished Undermine Real at its cap | done | 3f1dc19 |
| TS-14 | Three pins on the Professions feed | done | 3f1dc19 |
| TS-15 | A trip step takes Cooking to its cap | done | 0364fc5 |
| TS-16 | `/cl test empty` | done | a87bc22 |
| TS-17 | E10 (Stormwind crosses to Revered) and E11 (a currency reaches its cap) | done | 0364fc5 |
| TS-18 | The strip's line names no data kind | done | 43a317d |
| TS-19 | The Classic tooltip's sim line | done | 6691e23 |
| TS-20 | Log entries days old | done | 3f1dc19 |
| TS-21 | The currency cap toast among test mode's toasts | done | 3f1dc19 |
| TS-1 (G-11) | Follow-up: the local `row.default = false` patch dropped, OptionsComposeMaster minor 2 carries it; the Reset-ends-test-mode case kept (the LibKa0s v1.130.0 re-vendor) | done | 9499015 |
| TS-5 (G-16) | Follow-up, amended by preview-mode v2.129.0: the test and sim toasts carry the TEST / SIM tag in their title, and the stack's HUD strip goes (D12 superseded) | done | 065ceaf |
| TS-5 (G-20) | Follow-up: the sample arrow's strip is WaypointArrow minor 4's `sampleStrip`; `NS.Chrome.HudStrip` removed | done | 69ecc6a |
| — (G-22) | Follow-up: the suites read the secret simulator off `Kit.expose` (kit revision 73), not a threaded kit table | done | 610bb83 |
| — (G-03) | preview-mode v2.129.0's instance and group waiver for a simulator: not taken, nothing owed (the consumer note asks no action unless a host wants it) | n/a | none |
