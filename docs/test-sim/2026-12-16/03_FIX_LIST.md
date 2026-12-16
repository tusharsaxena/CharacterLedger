# Test and sim mode re-look, 2026-12-16: the fix list

Phase 2a. One row per gap, ranked, each with a stable ID. The IDs are this bundle's (`TS-1` here is not
`docs/test-sim/2026-12-14/`'s or `docs/test-sim/2026-12-09/`'s `TS-1`); commits that land them start `TS-<n>: `, and
their smoke rows continue the `SM-TS-` numbering at SM-TS-17, under a new *Test and sim mode re-look (TS, 2026-12-16)*
section of `docs/smoke-tests.md`, each with its Result blank. Matrix rows are `02_COVERAGE.md`'s. Every row applies to
**Forever**, the one client.

**Coverage now:** 33 focus rows (what the release changed since the 2026-12-14 re-look). 24 shown by test mode or the
trip, 5 gaps, 4 not applicable to either mode. The new tooltip layouts, the label tints, all five heat steps, the
summary line, the fold's marker, the bounded title and the arrow's label all draw in test mode. The gaps: test mode's
reputation and currency tooltips draw the **player's** session gains on the sample's rows (P1), and three states the
release recolored or added never draw on the sample ("Your crit chance", an alt's stat explanation, "At war"). Test
mode's windows fade through the fader by reading, with no case to pin it.

## Owner approval

The owner's request for this run, given in the session that started it: **"update test/sim mode data (we'll be
releasing changes soon) for all addons that support it"**. The release carries everything on `master` since the tag
`2.0.0-release`. Under it, the run lead's computed task approves every P1 row, and every P2 or P3 row that closes a
gap on a feature changed since `2.0.0-release` (test-mode data, a held state word, a scenario or step, a
characterization case, a smoke row, a doc line). Rows only about older, unchanged features are **Deferred** for the
owner. The open decisions below were Claude's to make (no one was there to ask), and are recorded with the reason for
each.

| ID | Priority | Status |
|---|---|---|
| TS-1 | P1 | **APPROVED** (fidelity; the tree tooltips' session line, retinted by R9-CL1) |
| TS-2 | P2 | **APPROVED** (changed since 2.0.0: CL-TIP's crit row, R9-CL1's `better` band) |
| TS-3 | P2 | **APPROVED** (changed since 2.0.0: CL-TIP's alt stat explanation) |
| TS-4 | P2 | **APPROVED** (changed since 2.0.0: R9-CL1's "At war" red) |
| TS-5 | P3 | **APPROVED** (changed since 2.0.0: FF-2's fade of test mode's windows) |
| TS-6 | P3 | **APPROVED** (changed since 2.0.0: MIN-CL's host-logic fold, FF-3's marker rule; the docs of TS-1 to TS-5) |
| TS-7 | P2 | **DEFERRED** (older feature: the Character Stats window in a session; 2026-12-14's TS-9) |
| TS-8 | P3 | **DEFERRED** (older features: 2026-12-09's E4, E8, E12; 2026-12-14's TS-10) |

## P1: wrong or unsafe

| ID | Gap | Cells | Kind | Files | Characterization test (red without the fix) | Smoke |
|---|---|---|---|---|---|---|
| TS-1 | **Test mode's reputation and currency tooltips draw the player's live session gains on the sample's rows, and never the sample's own.** `sessionGain` (`modules/RepData.lua:323-326`) and the currency `lines` (`modules/CurrencyData.lua:337-338`) read `NS.SessionLog`, where every other session reader asks `NS.Preview.Log()` (`modules/Blocks.lua:890`, `modules/Alerts.lua:122`, the Journal). Measured: live Ironforge +300 and Tarnished Undermine Real −5 draw as "This session \| +300" (green) and "−5" (red) on the sample's rows in test mode; the sample's Log gains (Stormwind +25, Ironforge +25, Honor Points +34, Darkmoon Prize Ticket −8) draw nothing. Fidelity (preview-mode, *Kept current at every release*). Fix (D1): both read `NS.Preview.Log()` (the sample's in test mode, the live log otherwise, which a session overrides); an Alts row still reads none. | C5 | standard (fidelity) | `modules/RepData.lua`, `modules/CurrencyData.lua`; the case in `tests/test_testsim.lua` | `-- red under: a tree tooltip reading NS.SessionLog in test mode`. The live log holding Ironforge (47) +300 and Tarnished Undermine Real (3469) −5, test mode on: the sample's Stormwind (72) tooltip carries "This session \| +25" in `good`, Honor Points (1792) "+34" in `good`, Darkmoon Prize Ticket (515) "−8" in `bad`, Ironforge "+25" (not +300), Tarnished Undermine Real no session line; test mode off: Ironforge "+300" again (red today: +300 on the sample, no line on Stormwind, measured) | new SM-TS-17 |

## P2: a player-visible gap

| ID | Gap | Cells | Kind | Files | Characterization test (red without the fix) | Smoke |
|---|---|---|---|---|---|---|
| TS-2 | **"Your crit chance" never draws in test mode.** The weapon table's crit row reads the character's crit only when the context is live (`ownCrit`, `modules/StatMeaning.lua:484-488`), so every sample weapon draws "Crit chance lost", though the sample carries `meleeCrit = 7.42` and `rangedCrit = 9.12` (`defaults/Preview_Forever.lua:96`). Fix (D4): in test mode `ownCrit` reads the sample's own stat model (a reader on `NS.Preview`, e.g. `P.Stat(key)` over the built `statIndex`); live unchanged; in a session unchanged ("Crit chance lost": the weapon is the world's and the stats the player's). | RT4 | data (the read path to existing data) | `modules/StatMeaning.lua`, `modules/Preview.lua` | `-- red under: ownCrit asking NS.StatData only when live`. Test mode on: the sample's Bows table carries "Your crit chance" with about 7.9% and 6.1% (9.12 less the targets' 1.2 and 3.0), each `heat4`, and no "Crit chance lost"; Daggers reads the melee crit (7.42 based); no client reader is asked (the existing count of `tests/test_statmeaning.lua:169` stays); in a running session Bows still reads "Crit chance lost" (red today: "Crit chance lost \| ~1.2% \| ~3.0%", measured) | new SM-TS-18 |
| TS-3 | **No sample alt carries stats,** so an alt's stat explanation at its own level (CL-TIP) and an Alts Stats cell with a value never draw in test mode; every alt's Stats cell is a dash. Fix (D3): the **Warrior** (row 5, level 41) carries a melee stat set (suggested: strength 128, agility 74, stamina 141, intellect 24, spirit 46, attackPower 366, meleeCrit 6.1, meleeHit 3, armor { 43.2, 2950 }, defense 205, dodge 5.3, parry 5.0, block 5.2); `buildAlts` builds it through `NS.StatData.Build(alt.stats, alt.level)` and `NS.Alts.StatsOf`, as `ownRecord` does; the Mage and the Paladin keep none, so the dash still draws. | RT8, RT9 | data | `defaults/Preview_Forever.lua` (the alt and the field doc), `modules/Preview.lua` (`buildAlts`) | `-- red under: buildAlts dropping an alt's stats`. Test mode on, the Journal's Alts tab, the Defense stats sub-tab: the Warrior's Defense cell reads 205 and its tooltip explains at level 41 ("Same-level mob" with Misses you 5.0% and Crits you 5.0%, the green "No crits from a +3 boss at 345 defense") asking no client reader; the Mage's cell is a dash (red today: the Warrior's cell is a dash, measured) | new SM-TS-19 |
| TS-4 | **"At war" never draws:** no sample faction is at war, and `faction()` (`modules/Preview.lua:158-164`) passes no `atWarWith`. R9-CL1 made it the heat scale's red (`cl.heat5`). Fix (D2): Bloodsail Buccaneers (87, Hostile) carries `atWar = true`; `faction()` copies it as `atWarWith`. The simulator's world reads `P.FactionRows()`, so a session draws it too. | C6 | data | `defaults/Preview_Forever.lua` (the faction and the field doc), `modules/Preview.lua` (`faction`) | `-- red under: faction() dropping atWar`. Test mode on: the sample's Bloodsail Buccaneers tooltip carries "At war" in tone `bad`, whose token is `cl.heat5`; Darkmoon Faire's carries none; during a session the world's Bloodsail Buccaneers carries it too (red today: no "At war" line, measured) | new SM-TS-20 |

## P3: depth

| ID | Gap | Cells | Kind | Files | Characterization test | Smoke |
|---|---|---|---|---|---|---|
| TS-5 | **Test mode's windows fade, unpinned.** `showTestSurfaces` and `hideTestSurfaces` (`core/CharacterLedger.lua:25-41`) show and hide the main window and Journal through `NS.Fade`, and `openedForTest` reads the logical `W.IsShown()` (`modules/Window.lua:954`), but no case toggles test mode under live fades (standalone-windows, *Fading in and out*, Testing bullet). A case under `W.FadeMode("live")`, stepped with `W.FadeStep`: `/cl test` with both windows closed fades them in (each `IsShown` true at once, alpha rising, the amber strip shown with the window); `/cl test` off fades them out; `/cl test` again inside that fade-out reverses both and keeps them as test mode's (a later off hides them); restore with `W.FadeMode(nil)`. Expected green on arrival. | W1 | suite-only, smoke | `tests/test_fade.lua` (or `tests/test_testsim.lua`, whichever stays under the 1500-line cap) | `-- red under: showTestSurfaces reading frame:IsShown(), which stays true through a fade-out, so a toggle inside it never shows the window again` | new SM-TS-21 |
| TS-6 | **Docs.** (a) The detached and merged windows fold by host logic and keep their strip under the band as their marker while collapsed: name it in `docs/module-map.md`'s `modules/Detached.lua` and `modules/Groups.lua` rows (preview-mode, *A minimized window keeps a marker*: a host-logic fold's marker named in its docs; D5). (b) For TS-1 to TS-4: `docs/module-map.md`'s fixture row (the Warrior's stats, Bloodsail Buccaneers at war) and `modules/RepData.lua`/`modules/CurrencyData.lua` rows (the session line reads the displays' log); the fixture's field doc (`alts.stats`, a faction's `atWar`); `docs/tooltip-colors.md` a line naming where test mode draws each meaning tone (At war, a session gain and loss, Below cap low on the Warrior's Maces). (c) `docs/testing.md`, the regenerated `docs/test-cases.md` and the README badge for the new cases. Each touched file's header comment. | W6 | doc | as listed | none | none |

## Deferred

| ID | Gap | Why deferred | Cost if taken |
|---|---|---|---|
| TS-7 | **A session's Character Stats window draws the player's own stats,** not the sample's (carried forward from `docs/test-sim/2026-12-14/03_FIX_LIST.md` TS-9 with its reason). Its explanations are honest about it since that bundle's TS-5. | An older feature, unchanged since 2.0.0 (the stat values, not their tooltips); the owner's to choose. | As that bundle says: route the stat readers through `NS.Compat` and give the world the fixture's `stats`. Medium. |
| TS-8 | The three event-driven features 2026-12-09 left without a step: E4 (a weapon gap toast), E8 (a skill trained), E12 (a statistic changing). | Carried forward from `docs/test-sim/2026-12-09/04_PLAN.md` D3 and `docs/test-sim/2026-12-14/03_FIX_LIST.md` TS-10, with their reasons; older features. | As that bundle's D3 says. |

## Not proposed, with the reason

| Cells | Why |
|---|---|
| RT6 ("Crit chance gained" / "change") | Needs a weapon skill above the target's defense, a bonus past the cap; Forever's sample has no racial (GitHub issue #10) and inventing an item bonus would add a fake source to the Bonuses breakdown. A `K` case pins it (`tests/test_statmeaning.lua:589`). |
| A reputation's session **loss** | Drawn by the same line with the same tone as the currency loss TS-1 makes visible (Darkmoon Prize Ticket −8); a second loss row would add a Log entry and move the Log's counts for no new state. |
| A currency's "This week" row | R9-CL1 tinted it `you`, the tint the Amount and Cap rows on the same tooltip already draw. The sample has no weekly-capped currency, and naming one needs a Forever currency id with a weekly cap checked against the client's DB2; no new color state is lost. |
| W7's "Simulation" word on a narrow folded window | The same sizing path as "Test mode" (`modules/Window.lua`, R8-CL1), pinned for test mode (`tests/test_header_buttons.lua:338`) and seen in a session by SM-FOLD-1. |

## Open decisions, answered (Claude's calls)

| # | Decision | Answer | Why |
|---|---|---|---|
| D1 | TS-1's shape | Both tree readers ask `NS.Preview.Log()` (falling back to `NS.SessionLog` where the preview module is absent), with `alt` still reading none. | The one log every other display reads: the sample's in test mode, the live one otherwise, which a session already overrides (`modules/Simulator.lua:385`), so the simulator path does not change. |
| D2 | A held state word, or the default sample? | The **default sample** for TS-2 to TS-4; **no new state word**. | Each adds a state without displacing one: Bloodsail Buccaneers stays Hostile and gains the flag; the Mage and the Paladin keep the dash; the crit row reads data the sample already carries. A word is for a state that contradicts the default (preview-mode trade-off *One data set against many states*). |
| D3 | Which alt carries stats (TS-3) | The **Warrior** (row 5, level 41): a melee set with a block value. | A level unlike the sample's 22 (so "at its level" is visible), the alt that already carries weapon skills (TS-4 of 2026-12-14), and a class whose stats differ from the Hunter's. Defense at its 205 cap gives the green summary at a level-41 number (345). |
| D4 | TS-2 in a session | Unchanged: "Crit chance lost". | A session's stat rows are the player's own (TS-9 of 2026-12-14, deferred as TS-7 here) and its weapon rows the world's level-22 sample; a crit from one on the other would mix two characters. |
| D5 | The collapsed detached and merged windows' marker | The **strip**, kept under the band, documented (TS-6), not a title word. | Their fold is host logic behind the stock mark (standalone-windows, *The minimize mark*, ruling D1 B), with no `W.Fold` to carry the library marker; the band stays shown, so the strip under it is readable without hovering, one marker per mode. The standard asks such a window's marker to be named in its docs, which it is not today. |
| D6 | IDs | `TS-1` to `TS-8` for this bundle; smoke rows `SM-TS-17` to `SM-TS-21`. | The 2026-12-14 run used `TS-1`..`TS-10` subjects prefixed `TS-<n>: `, and its smoke rows took SM-TS-11 to -16; the 2026-12-09 run took SM-TS-1 to -10. |

## Trade-offs weighed

- **One data set against many states.** D2: every addition rides the default sample, because none contradicts it.
- **Overflow without noise.** TS-3 fills one alt column of the Alts Stats sub-tabs; no window grows. TS-4 adds one line
  to one tooltip.
- **Determinism.** Every addition is a static fixture field or a read of one.
- **A scenario against a suite case.** No step is added: the trip already drives every session state the release
  changed (C4, C5, C7). TS-5 is a case and a smoke row.
- **Per-client scenarios.** Forever only; none.
- **Test churn.** TS-2 changes the text of the sample's own weapon tooltips in test mode; no case pins "Crit chance
  lost" on a sample weapon (the only test-mode case reading the crit row is the Warrior alt's, `tests/test_testsim.lua:716`,
  whose alt context has no crit and stays). TS-3 changes the Warrior's Alts Stats cells; `tests/test_journal.lua:191`
  builds its own alts and stays. TS-4 adds a line to Bloodsail Buccaneers' tooltip; `tests/test_testsim.lua` TS-12 reads
  its standing only. TS-1 changes nothing pinned (no case reads a tree tooltip in test mode). Phase 2b greps `tests/` for
  the alt records, "Crit chance lost" and Bloodsail before each commit.

## Side findings (reported, left alone)

- None beyond TS-1. The probes (a scratch copy only) raised no render error; in the headless mock a reputation's
  Standing reads empty because `NS.Compat.FactionStandingLabel` reads a client global the mock lacks, not a defect.

## Upstream items

None. The session line's log, the crit read, the fixture and the docs are the addon's; the fader, the fold's marker
and the step panel behave as the library documents them.

## Deferred carry-overs

TS-7 and TS-8 above (2026-12-14's TS-9 and TS-10; 2026-12-09's D3).
