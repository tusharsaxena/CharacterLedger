# Test and sim mode re-look, 2026-12-14: coverage and the standards check

Phase 1. Rows are the focus features of `01_INVENTORY.md` §1.1, one per state that draws differently.
Columns: **T** test mode (`sample`, or `empty` where named), **S** the `fishingTrip` scenario, **K** the
suites, **M** the smoke rows. The unlock preview (`U`) and one-shot previews (`P`) do not apply to these
features (inventory groups B and D), so they have no column. One client (Forever), so one column per
source. The marks are the command's: `T`, `S:<scenario>#<step>`, `K:<file>:<line>`, `M:<ID>`, `—` (not
covered, a gap) and `n/a` (with the reason).

## Profession specializations (GitHub issue #12)

| # | Feature or state | T | S | K | M | Note |
|---|---|---|---|---|---|---|
| SP1 | Own row: a held spec, "Specialization \| <name>" | n/a | — (TS-1: draws the player's) | K:test_specs:151 | M:SM-SPEC-2 | A level-22 sample holds no spec (every gate asks level 30 or 40), so no own sample row can; SP5 draws the same line form |
| SP2 | Own row: "(set by hand)" | n/a | — (TS-1) | K:test_specs:151 | M:SM-SPEC-2 | As SP1; SP6 draws it |
| SP3 | Own row: "available: …" (gate and level met) | n/a | n/a | K:test_specs:151 | M:SM-SPEC-1, -3, -4 | Needs level 30 or 40; SP7 draws the same form on an alt |
| SP4 | Own row: "at level N: …" (gate met, level short) | — | — | K:test_specs:151, :185 | M:SM-SPEC-1 | The sample's Leatherworking (146) is under its 225 gate. **Gap** (TS-3) |
| SP5 | Alt cell: a held spec | — | n/a | K:test_specs:168 | M:SM-SPEC-5 | The sample alts carry no `specs`. **Gap** (TS-2) |
| SP6 | Alt cell: "(set by hand)" | — | n/a | K:test_specs:168 | — | **Gap** (TS-2) |
| SP7 | Alt cell: "available: Armor or Weapon" | T (Warrior 218/225, Paladin 300/300; measured) | n/a | K:test_specs:168 | M:SM-SPEC-5 | |
| SP8 | Journal Alts suffix "· <short>" | — | n/a | K:test_specs:168 | M:SM-SPEC-5 | **Gap** (TS-2) |
| SP9 | Journal Alts suffix: a master over its school ("· Hammer") | — | n/a | K:test_specs:168 | M:SM-SPEC-5 | **Gap** (TS-2) |
| SP10 | Popup: the gate's spec groups, quest givers' cards with their quest note | — | — | K:test_specs:242 | M:SM-SPEC-1, -3, -4 | **Gap** (TS-3) |
| SP11 | Popup: "Needs level N." while the level is short | — | — | K:test_specs:242 | M:SM-SPEC-1 | **Gap** (TS-3) |
| SP12 | Popup: a held spec alone, "(yours)"; the masters after Weaponsmith | n/a | — (TS-1: draws the player's) | K:test_specs:265 | M:SM-SPEC-4 | As SP1: a level-22 sample holds none |
| SP13 | Popup and card: "Trains <spec>" (Melbin Powderfuse, Vazario Linkgrease) | n/a | n/a | K:test_specs:202 | M:SM-SPEC-1 | Engineering only; the sample Hunter's professions are Leatherworking and Skinning |
| SP14 | `/cl spec` list, set, clear; refused in test mode and a session | n/a | n/a | K:test_specs:282 | M:SM-SPEC-7 | A verb, not a display |
| SP15 | A session draws no live specialization on the sample's rows | n/a | **—** | — | — | Measured: the player's "Dragonscale Leatherworking (set by hand)" and one "(yours)" group on the sample's Leatherworking. **P1** (TS-1) |
| SP16 | A spec learned (E16, LEARNED_SPELL_IN_SKILL_LINE) | n/a | n/a | K:test_specs:109 | M:SM-SPEC-2 | No step, and why: the world is a level-22 character under every gate, and a session's snapshot writes nothing (H4), so the step would draw nothing. The no-step list says so (TS-8) |
| SP17 | The gate hint at the sample's level, not the player's (CL-REV) | — | — | K:test_specs:185 | — | The case builds its own Engineering 230 entry; no sample row reaches a gate. Closed by TS-3 |

## Stat and weapon-skill explanations (GitHub issue #20)

| # | Feature or state | T | S | K | M | Note |
|---|---|---|---|---|---|---|
| SX1 | Primary stats through the formulas, "~" estimates, the "~" footer and the not-live footer | T (sample stats) | S (any step; see SX17) | K:test_statmeaning:168 | M:SM-CL20-4 | |
| SX2 | Client-reader lines (crit and AP from Agility, health per Stamina, regen readers) | n/a | n/a | K:test_statmeaning:86, :120 | M:SM-CL20-1 | By design no reader is asked for a sample (the readings are the player's) |
| SX3 | Class lines: a shield class's block value from Strength; no mana for a warrior or rogue | n/a | n/a | K:test_statmeaning:120 | M:SM-CL20-1 | The sample is a Hunter; another class is another sample character |
| SX4 | AP, hit, spell hit (its 1% floor), crit, armor, defense with crushing and boss crit immunity | T | S | K:test_statmeaning:69, :137 | M:SM-CL20-2 | |
| SX5 | Dodge and parry against a +3 boss at the cap (CL-REV); block | T (dodge 6.8, parry 0) | S | K:test_statmeaning:187 | M:SM-CL20-2 | Block: the Hunter has none (SX3) |
| SX6 | Resistances | T (Nature 10, others 0) | S | K:test_statmeaning:78 | M:SM-CL20-2 | |
| SX7 | Speeds in yards per second | T | S:fishingTrip#5, #8 (mount, dismount) | — | — | |
| SX8 | Durability | T | S | K:test_statmeaning:228 | — | |
| SX9 | A weapon below its cap: both tables and "At N against the boss" | T (Bows 81, Guns 105, Daggers 74 …) | S:fishingTrip#6, #7 (Guns, Bows) | K:test_statmeaning:150 | M:SM-CL20-3 | |
| SX10 | A weapon at its cap: no "At …" line | — | — | K:test_statmeaning:150 | M:SM-CL20-3 | Every sample weapon is below 110. **Gap** (TS-4) |
| SX11 | Kinds: one-hand (dual-wield line), two-hand, ranged (no parry, glancing or dual-wield) | T (Daggers, Two-Handed Axes, Bows) | S | K:test_statmeaning:150 | M:SM-CL20-3 | |
| SX12 | An unlearned weapon explains nothing | T (Fist Weapons, Polearms, Thrown) | S | K:test_statmeaning:150 | — | |
| SX13 | The Defense skill row | T (100/110) | S | K:test_statmeaning:69 | M:SM-CL20-2 | |
| SX14 | An alt's weapon cell at the alt's level | — | n/a | K:test_statmeaning:168 | M:SM-CL20-4 | The sample alts carry no weapon skill. **Gap** (TS-4) |
| SX15 | Explain off: no section | T (the setting) | S | K:test_statmeaning:211 | M:SM-CL20-4 | |
| SX16 | A secret or absent reader: the line left out, or "~" | n/a | n/a | K:test_statmeaning:104 (plain number marked secret) | M:SM-CL20-5 | Combat-only; no case uses the kit's secret simulator. **P3** (TS-7) |
| SX17 | A stat row's explanation during a session | n/a | **—** | — | — | Measured: the player's stats explained at the world's level 22 ("No crits from a +3 boss at 250" over a 300 defense). **Gap** (TS-5) |
| SX18 | The one-second memo | n/a | n/a | K:test_statmeaning:237 | — | Not a display state |
| SX19 | Melee hit's dual-wield "~" line (`IsDualWielding`) | n/a | n/a | K:test_statmeaning:137 | M:SM-CL20-2 | A reader, so live only (SX2) |

## The minimize mark and the title bar (MIN-CL, TB-CL)

| # | Feature or state | T | S | K | M | Note |
|---|---|---|---|---|---|---|
| MN1 | A family window's minimize mark folds and expands it | T | S | K:test_minimize:156 | M:SM-MIN-1 | |
| MN2 | Folded in test mode: no strip, "<Family> - Test mode" | T | n/a | K:test_minimize:282 | M:SM-MIN-5 | |
| MN3 | Folded during a session: no strip, "<Family> - Simulation" | n/a | S (any step) | **—** | M:SM-MIN-5 | **P3** (TS-6) |
| MN4 | The Journal folded in test mode or a session: no strip, the mode in its title | T | S | **—** | **—** | **P3** (TS-6) |
| MN5 | A detached block collapsed through its mark keeps its strip under the band | T | S | **—** | **—** | **P3** (TS-6) |
| MN6 | A merged window with every section collapsed keeps its strip under the band | T | S | **—** | **—** | **P3** (TS-6) |
| MN7 | A family window's fold refused in combat | n/a | n/a | K:test_minimize:243 | M:SM-MIN-4 | Combat ends test mode and stops a session |
| MN8 | The fold is the profile's (reload, profile switch) | n/a | n/a | K:test_minimize:229 | M:SM-MIN-2 | A stored setting; neither mode writes it |
| MN9 | No Widgets library: the addon's own mark folds | n/a | n/a | K:test_minimize:351 | — | A load shape, not a mode state |
| MN10 | A folded window dragged keeps its title bar's point | n/a | n/a | K:test_minimize:195 | M:SM-MIN-9 | |
| TB1 | A detached or merged window's band always shows; the strip under it | T | S | K:test_testsim:111-158 | M:SM-TB-3 | |
| TB2 | A stored *Never* or *On hover* is dropped (schemaVersion 22) | n/a | n/a | K:test_minimize:373 | M:SM-TB-2 | A migration |
| TB3 | No Title band row, default or string | n/a | n/a | K:test_minimize:399 | M:SM-TB-1 | Removed surface |

## Totals (Forever, the one client)

| | Rows | Shown by T or S | `K` only | `—` (gap) | `n/a` |
|---|---|---|---|---|---|
| Now | 49 | 19 | 13 | 11 | 6 |
| After the approved rows | 49 | 31 | 12 | 0 | 6 |

Counted per row by its best mark: shown by T or S wins over K, a row with no T, S or K is `—`. The `K` only
rows are SP1, SP2, SP3, SP12, SP13, SP14, SP17, SX3, SX16, SX18, MN8, MN9, MN10 (SP17 moves to T with TS-3).
The `n/a` rows are SP16, SX2, SX19, MN7, TB2, TB3. The `—` rows are SP4, SP5, SP6, SP8, SP9, SP10, SP11,
SP15, SX10, SX14, SX17. MN3 to MN6 are shown by T and S today; their missing `K` and `M` cells are P3 depth
(TS-6), not gaps.

## Event-driven features with no scenario step

| # | Feature | Step, or why not |
|---|---|---|
| E16 | A specialization learned | Not possible: the world is the level-22 sample, under every gate (level 30 or 40), and a session's snapshot writes nothing (H4), so nothing would draw. Recorded in the scenario's no-step list (TS-8). |
| E4, E8, E12 | (2026-12-09) a weapon gap, a skill trained, a statistic changing | Carried forward as Deferred: `docs/test-sim/2026-12-09/04_PLAN.md` D3; older features. |

## The standards check (v2.132.0)

Each rule cited, never restated. Only the surfaces the focus features touch, and the rules a fix here meets.

| Rule | What it asks of these surfaces | State |
|---|---|---|
| preview-mode, *Kept current at every release*, Coverage | Every display element the release adds that the preview draws appears in the placeholder data | **Not met** for the specializations: no Specialization line, popup group or Alts suffix draws in test mode (SP4 to SP11). Met for the explanations but for the cap and alt states (SX10, SX14). The fold and the band are chrome, drawn in test mode as they are live |
| preview-mode, *Kept current at every release*, Fidelity | The data and scenarios still drive the current render path | **Not met** in a session: the specialization reads (`S.Mine`, `Compat.SpellKnown`) answer the player's data on the sample's rows (SP15); a stat explanation reasons at the world's level over the player's stats (SX17) |
| preview-mode, *The in-game simulator*, Compat routing; Sim doc H1 | Every client read the simulation answers is a Compat member read at call time | `SpellKnown` is a wrapped Compat member with no provider, so it answers live; the record read is SavedVariables. TS-1 gives the world an answer and keeps the stored record out of a session's display |
| preview-mode, *Where the strip sits*, "A minimized window keeps a marker" | Folded: the strip hides, the mode word in the title bar | Met by the family windows and the Journal (`modules/Window.lua:750-757`, `modules/Journal.lua:1330-1344`); pinned for test mode on the family windows only (MN2); TS-6 pins the rest |
| preview-mode, *Where the strip sits*, in a window | The strip under the title bar on every window drawing test or simulated data | Met by the detached and merged windows under their always-shown band (TB1); a collapsed block keeps it (MN5, MN6: measured by reading `D.Render`, pinned by TS-6) |
| standalone-windows, *The minimize mark* (title bar never player-hideable) | No setting hides a title bar | Met (TB-CL, `60351f4`) |
| preview-mode, invented-id bullet | No invented game-content id reaches a client read | Met: the popup's specialization NPCs and quests are real ids; the proposed data names catalog skill keys and existing spec ids only |
| preview-mode, *Sample characters*, rules 1 to 6 | Every named person from the library | Met: TS-2 and TS-4 add fields to existing `Sim.Sample` rows, no person |
| preview-mode, the test-mode bullet; options-ui-§15 | One switch; a held state word | Met; TS-3 adds a third word to the one handler, as `empty` did |
| slash-commands (the verb's usage line) | The `test` row names its words | TS-3 updates `docs/slash-dispatch.md:19` and the verb's localized description |
| localization | New labels through the locale table, names never | TS-3's two lines go through `locales/enUS.lua`; the spec names are data (`defaults/Specializations_Forever.lua`), as today |
| savedvariables; Sim doc H4 | Session-only stores; a session writes nothing | Met: TS-1 removes a read, writes nothing; TS-2 to TS-4 are fixture data built into `modules/Preview.lua`'s session-only `data` |
| testing-§12 (a test that cannot fail) | A secret case must be able to fail | `tests/test_statmeaning.lua:104` marks a plain number with a hand-made `issecretvalue`; TS-7 moves it onto the kit's simulator |
| testing-§5; documentation | The case inventory and badge; where the re-look is recorded | Phase 2b regenerates `docs/test-cases.md` and the badge; `docs/test-sim/` is already in the Documentation map |
| anti-patterns #97, #118, #126, #128 | Markers present and docked; every start shows the panel; no addon-held names | No new finding on the focus surfaces |
