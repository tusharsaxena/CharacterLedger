# Test and sim mode re-look, 2026-12-14: the fix list

Phase 2a. One row per gap, ranked, each with a stable ID. The IDs are this bundle's (`TS-1` here is not
`docs/test-sim/2026-12-09/`'s `TS-1`); commits that land them start `TS-<n>: `, and their smoke rows continue
the `SM-TS-` numbering at SM-TS-11, under a new *Test and sim mode re-look (TS, 2026-12-14)* section. Matrix
rows are `02_COVERAGE.md`'s. Every row applies to **Forever**, the one client.

**Coverage now:** 49 focus rows. 19 shown by test mode or the trip, 13 reached only by a suite, 11 with no
source at all, 6 not applicable. The stat explanations are well drawn by the sample; the minimize mark and the
title band are chrome that test mode draws like live. The gaps cluster on the **specializations**, which no
test-mode surface draws at all, and on two **simulation fidelity** breaks the batch introduced: a session puts
the player's own specialization and stat level on the sample's rows.

## Owner approval

The owner's instruction for this run, given in the session that started it: **"add test mode/sim mode data
for all the new features you added - e.g. in AbsorbTracker, add sim mode data for the new heal absorbs."**
Under it, the run lead's computed task approves every P1 row, and every P2 or P3 row that closes a gap on one
of the focus features (test-mode data, a held state word, a scenario or step, a characterization case, a smoke
row, a doc line). Rows about older features are **Deferred** for the owner to choose later. The open decisions
below were Claude's to make (no one was there to ask), and are recorded with the reason for each.

| ID | Priority | Status |
|---|---|---|
| TS-1 | P1 | **APPROVED** |
| TS-2 | P2 | **APPROVED** (focus: specializations) |
| TS-3 | P2 | **APPROVED** (focus: specializations) |
| TS-4 | P2 | **APPROVED** (focus: weapon-skill explanations) |
| TS-5 | P2 | **APPROVED** (focus: stat explanations) |
| TS-6 | P3 | **APPROVED** (focus: the minimize mark) |
| TS-7 | P3 | **APPROVED** (focus: stat explanations) |
| TS-8 | P3 | **APPROVED** (focus: the docs of TS-1 to TS-6) |
| TS-9 | P2 | **DEFERRED** (older feature: the Character Stats window in a session) |
| TS-10 | P3 | **DEFERRED** (older features: 2026-12-09's E4, E8, E12) |

## P1: wrong or unsafe

| ID | Gap | Cells | Kind | Files | Characterization test (red without the fix) | Smoke |
|---|---|---|---|---|---|---|
| TS-1 | **A session draws the player's own specialization on the sample's rows.** `S.Mine()` stands aside in test mode only (`modules/Specs.lua:164-170`); in a session it merges the player's stored record (`NS.Alts:Key()` is the AceDB key) with `NS.Compat.SpellKnown`, which the world does not answer (no provider, `modules/Simulator.lua:101-190`). Measured: the player's record holding Dragonscale by hand, a running session's sample Leatherworking (146/150) draws "Specialization \| Dragonscale Leatherworking (set by hand)" and its trainer popup one "(yours)" group. Fidelity (preview-mode, *Kept current at every release*) and Sim doc H1. Fix: `S.Mine()` answers nil while `NS.Sim:IsActive()`, as in test mode; and the world answers `SpellKnown` (a provider answering false: the level-22 sample holds no spec), so no read in a session reaches the spellbook. | SP1, SP2, SP12, SP15 | standard (fidelity) | `modules/Specs.lua`, `modules/Simulator.lua`; the case in `tests/test_testsim.lua` | `-- red under: S.Mine reading the stored record in a session`. A session running, the player's record `specs = { dragonscale = "manual" }`, `C_SpellBook.IsSpellKnown` answering true for 10656: the sample's Leatherworking row tooltip carries no "Specialization" line, `S.PopupGroups("leatherworking", e, "Alliance", 22)` answers none, `NS.Compat.SpellKnown(10656)` is false; after the stop the player's own line is back (red today: the line and one group, measured) | new SM-TS-11 |

## P2: a player-visible gap

| ID | Gap | Cells | Kind | Files | Characterization test (red without the fix) | Smoke |
|---|---|---|---|---|---|---|
| TS-2 | **The sample alts hold no specialization,** so the held line, "(set by hand)" and the Journal Alts suffix never draw in test mode. Fix (D3): the Paladin (row 2, level 60, Blacksmithing 300/300) carries `specs = { weaponsmith = "spell", hammersmith = "manual" }`; the Warrior (row 5, 41, 218/225) stays without one, so its "available: Armor or Weapon" hint still draws. `buildAlts` copies an alt's `specs` into its record; the fixture's field doc names it. | SP5, SP6, SP8, SP9 | data | `defaults/Preview_Forever.lua`, `modules/Preview.lua` | `-- red under: buildAlts dropping specs`. Test mode on: the Paladin's record answers `S.Suffix(specs, "blacksmithing") == " · Hammer"` and its Alts cell text ends "300/300 · Hammer"; its cell tooltip carries "Specialization \| Weaponsmith · Master Hammersmith (set by hand)"; the Warrior's cell has no suffix and keeps "available: Armor or Weapon" (red today: suffix "", measured) | new SM-TS-12 |
| TS-3 | **No own row reaches a specialization gate,** so the "at level N" hint, the popup's spec groups and their "Needs level N." note never draw in test mode, and CL-REV's sample-level read (SP17) has no sample row to act on. Fix (D1, D2): a held state word, **`/cl test specs`**: the sample with Leatherworking at Expert, 225/225, its Log's four Leatherworking rows rebased to end at 225; the same level-22 character, so the row tooltip reads "Specialization \| at level 40: Dragonscale, Elemental or Tribal" and the trainer popup lists the three schools' Alliance quest givers (Peter Galen, Sarah Tanner, Caryssia Moonhunter), each "Needs level 40.". | SP4, SP10, SP11, SP17 | state | `modules/Preview.lua` (`P.STATES`, the fixture variant), `core/CharacterLedger.lua` (the usage line it prints), `settings/Slash.lua` (the verb's description), `locales/enUS.lua` (both lines, in file order) | `-- red under: P.STATES without specs`. `/cl test specs`: `P.State() == "specs"`, the Leatherworking entry is 225/225, its row tooltip carries the "at level 40" line, `S.PopupGroups` answers three groups each noted "Needs level 40."; `/cl test sample` puts 146/150 back; an unknown word names all three words (red today: the word is refused, the state stays "sample") | new SM-TS-13 |
| TS-4 | **No weapon sits at its cap and no alt has a weapon skill,** so the at-cap state (no "At N against the boss" line) and an alt's weapon lines at its own level never draw in test mode. Fix (D4): the Warrior alt (row 5, level 41, weapon cap 205) carries Swords 205/205 and Maces 188/205. | SX10, SX14 | data | `defaults/Preview_Forever.lua` | `-- red under: the Warrior's weapon skills removed`. Test mode on, the Warrior's Swords cell tooltip (its alt context, level 41): "Against a Lv 41 target (defense 205)" and no "At 205 against the boss"; Maces: "At 205 against the boss" (red today: the record has no Swords, measured) | new SM-TS-14 |
| TS-5 | **A stat explanation in a session reasons at the world's level over the player's own stats.** The stat readers are globals, not Compat members (`modules/StatData.lua:27-47`), so a session's stat rows carry the player's numbers while `M.Context` takes the world's level 22 and asks no reader. Measured with a defense of 300: "Same-level mob \| misses 12.6%" and "No crits from a +3 boss at \| 250", a level-22 character's numbers. Fix (D5): in a session a **stat** row is the player's own reading (the world answers only the speed), so `M.Context` gives it the live context: the player's real level read through `NS.SimSeam:Live` and the client readers; weapon-skill and Defense-skill rows, the world's, keep the world's level and no reader. | SX17 | standard (fidelity) | `modules/StatMeaning.lua`; the case in `tests/test_statmeaning.lua` | `-- red under: M.Context taking the seam's level for a stat row in a session`. A session running, the real level 60, `UnitDefenseSkill` answering 300: the Defense stat's lines read "No crits from a +3 boss at \| 440" and "Same-level mob \| misses 5.0%"; a weapon skill row in the same session still reads "Against a Lv 22 target" (red today: 250 and 12.6%, measured) | new SM-TS-15 |

## P3: depth

| ID | Gap | Cells | Kind | Files | Characterization test | Smoke |
|---|---|---|---|---|---|---|
| TS-6 | **The fold's marker is pinned for a family window in test mode only.** Cases for: a folded family window during a session titles "<Family> - Simulation" and shows no strip; the Journal folded in test mode and in a session names the mode and hides its strips; a detached block collapsed through its minimize mark, and a merged window with every section collapsed, keep their strip under the band in test mode (amber) and in a session (cyan). Characterization: expected green on arrival. | MN3, MN4, MN5, MN6 | suite-only | `tests/test_minimize.lua` (or `tests/test_testsim.lua`, whichever stays under the 1500-line cap) | `-- red under: renderTitle dropping the sim word; syncStrip not naming the mode; D.PlaceStrips skipped while collapsed` | new SM-TS-16 (the Journal and a detached and a merged window folded, in test mode and in a session) |
| TS-7 | **The explanation readers' secret path is tested with a plain number** marked by a hand-made `issecretvalue` (`tests/test_statmeaning.lua:104`). Move it onto the kit's simulator (`T.installSecretValue`, `T.secret`) so a reader path that touched the value before the check would fail. | SX16 | suite-only | `tests/test_statmeaning.lua` | `-- red under: M.Api calling tonumber or comparing before isSecret` | none (SM-CL20-5 checks it in game) |
| TS-8 | **Docs:** the scenario's no-step list names E16 and why (`modules/Simulator.lua:231-236`, `docs/scope.md`); `/cl test specs` in the README's test-mode paragraph, `docs/slash-dispatch.md:19`, `docs/scope.md` and `docs/testing.md`; `docs/module-map.md:41` (the fixture's alts carry specializations and weapon skills) and `:90` (the world answers `SpellKnown`); the touched files' header comments. | SP16 | doc | as listed | none | none |

## Deferred (older features, for the owner to choose later)

| ID | Gap | Why deferred | Cost if taken |
|---|---|---|---|
| TS-9 | **A session's Character Stats window draws the player's own stats,** not the sample's: only the speed is simulated (`modules/StatData.lua:27-47` reads globals; `UnitSpeed` alone goes through the seam), and the scan takes the world's level. A player watching the trip sees their own Strength under the cyan strip beside a level-22 summary. TS-5 makes the explanation honest about it; this row would make the window draw the sample. | The Character Stats window predates the batch (P2, older feature). | Route the stat readers through `NS.Compat` and give the world the fixture's `stats` (a provider each), keeping the mount step's speed; a characterization case per reader. Medium. |
| TS-10 | The three event-driven features 2026-12-09 left without a step: E4 (a weapon gap toast), E8 (a skill trained), E12 (a statistic changing). | Carried forward from `docs/test-sim/2026-12-09/04_PLAN.md` D3, with its reasons; older features. | As that bundle's D3 says. |

## Not proposed, with the reason

| Cells | Why |
|---|---|
| SP1, SP2, SP3, SP12 (own row: a held spec, "(set by hand)", "available", "(yours)") | Every specialization gate asks level 30 or 40, and the sample is level 22, whose weapon caps (110), ranks and Log all hang on that level. Holding a spec needs a second sample character. The same line forms draw on an alt (TS-2) and the hint on the sample's own row (TS-3), through the same `S.TooltipLines`. |
| SP13 ("Trains <spec>") | Engineering only, and the sample Hunter's two professions are Leatherworking and Skinning. Swapping one would move every Skinning row, bonus (TS-11 of 2026-12-09) and pin the suites quote. |
| SX3 (shield and no-mana class lines) | The sample is a Hunter, and the alts carry no stats (FB-33). A class line is another sample character. |

## Open decisions, answered (Claude's calls)

| # | Decision | Answer | Why |
|---|---|---|---|
| D1 | The state word's spelling (TS-3) | **`specs`**: `/cl test specs`. `/cl test` keeps its toggle; `sample` and `empty` keep theirs. The unknown-word line names the three. | One word, the one the `spec` verb already uses; it names what the state shows. |
| D2 | What `specs` draws | The sample with Leatherworking at **Expert, 225/225** (Expert asks level 20, the sample is 22), the Log's Leatherworking rows rebased to end at 225; nothing else moves. | A held state rather than a default change: raising the default sample's Leatherworking would move the Log, the pins, the next-rank line and every case and smoke row that quotes 146/150. 225 is the Leatherworking gate, and level 22 is under its level 40, so it draws the "at level N" hint and the popup's notes, the states no other source reaches. |
| D3 | Which alt holds what (TS-2) | The **Paladin**: Weaponsmith from the spellbook and Master Hammersmith by hand. The **Warrior** keeps none. | The Paladin meets both gates (300 ≥ 250, level 60 ≥ 50), so it shows a school and its master, the master as the suffix ("· Hammer") and "(set by hand)" in one tooltip. The Warrior keeps today's "available" hint, so no state is lost. |
| D4 | The weapon skills (TS-4) | The **Warrior**: Swords 205/205 and Maces 188/205. | A level-41 Warrior's cap is 205; one weapon at it and one below it draw both states at the alt's own level, a level unlike the sample's 22. |
| D5 | TS-5's fix | The stat row's explanation goes live in a session (the player's level and readers), not the world's. The sample-stats alternative is TS-9, deferred. | The stat values in a session are the player's own, so the honest explanation is the live one. Simulating the stats instead means routing every stat reader through Compat while keeping the mount step's speed live in the world: an older surface's change, left to the owner. |
| D6 | TS-1's shape | Both halves: `S.Mine()` stands aside in a session, and the world answers `SpellKnown` false. | The first keeps the stored record (SavedVariables) off the sample's rows; the second keeps every Compat read in a session on the world (H1). `/cl spec` in a session then lists "No specialization recorded.", as it does in test mode, and still refuses a set. |
| D7 | IDs | `TS-1` to `TS-10` for this bundle; smoke rows `SM-TS-11` to `SM-TS-16`. | The 2026-12-09 run's commits used the bare `TS:` subject, so `TS-<n>:` subjects are new; its smoke rows took SM-TS-1 to -10. |

## Trade-offs weighed

- **One data set against many states.** TS-2 and TS-4 add fields to alts the Journal already lists (no new
  row in any window). TS-3 is a state word because the gate state contradicts the default sample's Log and
  next rank.
- **Overflow without noise.** TS-4 adds two weapon cells to one alt column; the Alts tab already scrolls. No
  window grows.
- **Determinism.** Every addition is a static fixture field; the state word rebases by a fixed offset.
- **A scenario against a suite case.** No step is added: E16 cannot draw at level 22 (02, the no-step list).
  TS-6 and TS-7 are cases.
- **Per-client scenarios.** Forever only; none.
- **Test churn.** TS-2 and TS-4 move the alt records `tests/test_preview.lua` and the Journal suites read
  (the Warrior gains two weapon skills; the Paladin a `specs`), and any count of the Alts weapon sub-tab. TS-3
  changes the unknown-word line `tests/test_testsim.lua:602` and `:613` quote. TS-1 changes nothing pinned
  today (no case starts a session with a stored spec). TS-5 changes nothing pinned (no case explains a stat in a
  session). Phase 2b re-runs a grep over `tests/` for the fixture's alt fields and the usage line.

## Side findings (reported, left alone)

- Beyond TS-9 (deferred above), none. The probes for this bundle (a scratch copy only) found no render error.

## Upstream items

None. Nothing here is the library's: the specialization reads, the explanation context and the fixture are
the addon's.

## Deferred carry-overs

TS-10 above (2026-12-09's E4, E8, E12, its D3).
