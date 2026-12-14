# Test and sim mode re-look, 2026-12-14: inventory

Run by `/dev-copilot:wow-test-sim-mode-data` (Phase 1). Read-only on addon code. **Focus area:** the
features the 2026-12-13 issue batch added (merged 2026-12-14, `2c53f7c`):

- **Forever profession specializations** (GitHub issue #12, `7ad8a24`, review `ed7c1e9`);
- **stat and weapon-skill row tooltips explaining each value** (GitHub issue #20, `2959be0`, review `ed7c1e9`);
- **every titled window minimizes** (MIN-CL, `8df2cd0`, `57aa381`, `0c1cf24`);
- **the title bar can no longer be hidden** (TB-CL, `60351f4`).

The standards check and the inventory still cover the whole addon (a gap's fix usually lands in shared data).
For the parts that did not move since the last deep re-look, this file cites
`docs/test-sim/2026-12-09/01_INVENTORY.md` (frozen) and records only what changed.

- **Standard:** v2.132.0 (2026-12-14), fetched from `tusharsaxena/WowAddonStandards@master` with `curl`
  into the session scratchpad: the index and, by its Sections list, preview-mode, options-ui, launcher,
  slash-commands, skinning, standalone-windows, frame-layering, compat, clients, client-quirks,
  forever-quirks, events-frames-taint, localization, savedvariables, library-stack, testing,
  automated-tests, documentation and anti-patterns.
- **Sim major:** `LibKa0s-Sim-1.0` version 9.3.13.7 (`Sim.lua` 9, `SimPanel.lua` 13, `SimTimeline.lua` 3,
  `SimPanelRender.lua` 7), read at the vendored tag `v1.133.0` from the sibling checkout
  (`git show v1.133.0:docs/api/Sim/version-9.3.13.7-docs.md`): *The host contract (H1–H10)*, *What the
  library enforces, and what it only documents*, *Sample characters* (and its new *sample "you"*).
- **Provenance:** `CLAUDE.md` names LibKa0s v1.133.0. Every binding tag preview-mode names (v1.103.0,
  v1.105.0, v1.113.0, v1.130.0) is at or below it, so a miss is a finding, not a re-vendor item. The sample
  "you" (`Sim.SampleYou`, Sim 9, LibKa0s#138) owes nothing at the re-vendor, and this addon's test and sim
  data name no player identity (the protagonist is `Sim.Sample("forever")` row 1), so it has nothing to adopt.
- **Clients:** `forever` (`roster_clients.py CharacterLedger`). One client column (clients-§9).
- **Earlier answers:** the newest release record with `## Preview and simulation data` is
  `docs/automated-tests/20261210-233702/ANALYSIS.md` (*Refreshed*, citing the 2026-12-09 bundle's
  commits). The newest re-look is `docs/test-sim/2026-12-09/`: every row it took landed (its `04_PLAN.md`
  ledger). It left E4, E8 and E12 without a scenario step, for cost (its D3); those are carried forward
  as Deferred in `03_FIX_LIST.md`, not rediscovered.
- **Deviations read:** `docs/ARCHITECTURE.md` → `## Documented deviations` (eleven rows). None covers a
  test or sim marker, the sample data, the simulator, the specializations, the explanations or the fold.

## 1.1 What the addon draws (the focus features)

Sources: the four commits above, `docs/module-map.md`, `docs/scope.md`, the README and the render code.

### Surfaces the batch added or changed

| # | Surface | Where |
|---|---|---|
| F1 | The row tooltip's **Specialization** line on a profession row: the held spec ("Specialization \| Gnomish Engineering", "(set by hand)" on a manual one, a master after its school), else a hint once the skill reaches a gate ("available: Gnomish or Goblin", or "at level 30: …" while the level is short) | `modules/Specs.lua` `S.TooltipLines` (`:134-160`), `modules/RowTooltip.lua` `specLines` (`:99-106`) |
| F2 | The same lines in a **Journal Alts cell's** tooltip, from that character's snapshot (`alt.specs`, `alt.level`) | `modules/Journal.lua:960`, `modules/RowTooltip.lua:102` |
| F3 | The **Journal Alts suffix**: a profession cell reads "300/300 · Hammer" (the most specific spec held) | `modules/Journal.lua:935`, `S.Suffix` |
| F4 | The **trainer popup's specialization groups** after the rank groups: each school a group, its quest giver's card with "Quest: … (requires level N and <Skill> M)", its trainers reading "Trains <spec>", a held spec alone as "<spec> (yours)", a note "Needs level N." while the level is short, the masters after Weaponsmith | `modules/TrainerPopup.lua` `withSpecs` (`:641-648`), `S.PopupGroups` |
| F5 | **`/cl spec`**: the list, set by hand, clear; refused in test mode and in a simulation | `S.RunVerb`, `settings/Slash.lua`, `docs/slash-dispatch.md:17` |
| F6 | The row tooltip's **"What it means"** section under a stat or weapon-skill row (`tooltips.row.explain`, on by default): per stat its formula lines, per weapon a same-level and a +3 boss attack table and "At N against the boss" below cap; "~" estimates with their footer; "The client's own readings show outside test and sim modes." when not live | `modules/StatMeaning.lua` (`M.Lines` `:438`, `M.Context` `:401-408`, `build` `:417-435`), `modules/RowTooltip.lua:123` |
| F7 | The **minimize mark** on the six family windows and the Journal (stock mark, inward of settings); folded, the window keeps its title bar, hides body, footer, grip and mode strip, and its **title names the mode** | `modules/WindowFold.lua`, `modules/Window.lua` `renderTitle` (`:750-757`), `modules/Journal.lua` `syncStrip` (`:1330-1344`) |
| F8 | A **detached block's** and a **merged window's** collapse behind the stock mark's two faces (ruling D1 B); their mode strip stays under the band | `modules/Detached.lua:222-224,481-494`, `modules/Groups.lua:842,863` |
| F9 | The detached and merged windows' **title band always shows** (the Title band row and its *On hover* and *Never* are gone; schemaVersion 22 drops a stored value) | `modules/Detached.lua`, `core/Database.lua` (migration 22) |

### Options that change what the focus features draw

- `tooltips.row.explain` (Layout > Character Stats > Window, *Explain stats and weapon skills*), on by default.
- `windows.<family>.minimized`, `journal.minimized` (the fold, per profile, off by default).
- `layout.blocks.<id>.collapsed` (a detached block's fold), every member's for a merged window.
- No setting governs the specializations; the override is per character (`/cl spec`).

### States walked per focus surface

- **Amount:** a profession with no specialization, one held, a school and its master held (two names); a
  popup with no spec group, one, three; an Alts cell with and without a suffix.
- **Values:** a skill below a gate, at it, past it; a level below a gate's `minLevel` and at it; a weapon
  skill below its cap (the "At N" line) and at it (none); a stat of 0 (parry on a Hunter); a defense above
  the cap; a secret or absent client reader.
- **Variety:** per profession (Engineering, Leatherworking, Blacksmithing and none); a school against a
  master; "spell" against "manual"; a one-hand, a two-hand and a ranged weapon; a class with a shield, a
  class with no mana; the player against an alt.
- **Time:** the explanation memo (one second); a spec learned (LEARNED_SPELL_IN_SKILL_LINE).
- **Mode:** test mode (`sample`, `empty`), a simulation, folded and expanded, a detached block collapsed, a
  merged window with every section collapsed, the Explain switch off.
- **Client:** Forever only. Specializations are Forever data (no Retail column, clients-§9).
- **Combat:** a family window's fold is refused in combat (secure overlays), the Journal's is not; a stat
  read that answers secret in combat (forever-quirks-§3) drops its line or falls back to "~".

### Event-driven features the batch added

| # | Feature | Handler |
|---|---|---|
| E16 | A specialization is learned: the snapshot records it, and the row tooltip, the popup and the Alts suffix name it | `LEARNED_SPELL_IN_SKILL_LINE` → `NS.Alts:RequestSnapshot` (`modules/Specs.lua`, end of file) |

The explanations, the fold and the title band are hover- or click-driven, not event-driven. E1 to E15 are
`docs/test-sim/2026-12-09/01_INVENTORY.md`'s.

## 1.2 Inventory of test and sim data

Discovery ran the command's name pattern and switch grep over tracked files outside `libs/`,
`tests/_kit/` and `docs/`. No new data file since 2026-12-09; the new hits are the readers the batch added
(`modules/Specs.lua`, `modules/StatMeaning.lua`, `modules/TrainerPopup.lua`, `modules/RowTooltip.lua`,
`modules/WindowFold.lua`, `modules/Window.lua`, `modules/Journal.lua`) and the suites `tests/test_specs.lua`,
`tests/test_statmeaning.lua`, `tests/test_minimize.lua`.

### A. Test mode

- **The one handler** is unchanged: `NS.ToggleTestMode(state)` (`core/CharacterLedger.lua:79`), the held
  state through `holdState` (`:46-57`), surfaces and lifetime as the 2026-12-09 inventory says (Reset all
  settings ends it since TS-1 of that bundle).
- **State words:** `sample` (the toggle's default) and `empty` (`P.STATES`, `modules/Preview.lua:32`). An
  unknown word prints "Test mode takes no word but `empty`: …" and changes nothing (`:49`).
- **The data set:** `NS.Preview_Forever` (`defaults/Preview_Forever.lua`), a level-22 Dwarf Hunter, built
  through the live pipelines by `NS.Preview.Build` (`modules/Preview.lua`). What it gives the focus features,
  measured headless (a probe suite in a scratch copy of the repo, never in it):
  - **Specializations, own rows:** the sample's professions are Leatherworking 146/150
    (`defaults/Preview_Forever.lua:60`) and Skinning 122/150. Skinning has no specialization; Leatherworking's
    gate is 225 and level 40. **The row tooltip carries no Specialization line and the trainer popup no spec
    group** (measured: 0 lines, 0 groups on each). `S.Mine()` answers nil in test mode by design
    (`modules/Specs.lua:164-170`), so no own row can show a held spec either.
  - **Specializations, alts:** the alts carry no `specs` field (`defaults/Preview_Forever.lua:192-211`), and
    `buildAlts` copies no such field (`modules/Preview.lua:222`). Measured: the Warrior (41, Blacksmithing
    218/225) and the Paladin (60, Blacksmithing 300/300) each draw "Specialization | available: Armor or
    Weapon" in their cell's tooltip, and **no suffix** (`S.Suffix` answers "").
  - **Explanations, own rows:** every stat in the fixture explains through the formulas (no reader is asked
    in test mode, `M.Context`), "~" estimates and the not-live footer draw. Weapon rows: 10 learned weapons,
    all below their 110 cap (measured: Bows 13 lines, Guns 13, Daggers 19 with the dual-wield line,
    Two-Handed Axes 17, Defense 6). **No weapon sits at its cap**, so the "no At-line at cap" state never
    draws. The Hunter has no shield and no `block` value, so the shield-block and block lines never draw.
  - **Explanations, alts:** the alts carry profession skills only, **no weapon skill** (measured), so an
    alt's weapon tooltip at the alt's own level never draws in test mode.
  - **The fold:** test mode draws through the same windows; a folded family window titles
    "<Family> - Test mode" (`modules/Window.lua:750-757`), the folded Journal
    "Character Ledger · Journal - Test mode" (`modules/Journal.lua:1330-1344`).
- **CL-REV's test-mode reads:** the specialization hint and the popup's level note read
  `NS.Preview.Character().level` (`modules/RowTooltip.lua:102`, `modules/TrainerPopup.lua:644-645`); the
  avoidance line takes the cap unless live (`modules/StatMeaning.lua:312-315`).

### B. The unlock preview

Not used (unchanged): unlocking only frees the drags.

### C. The simulator

- Unchanged in shape since 2026-12-09: `core/SimSetup.lua` (the seam, three guarded header toggles),
  `modules/Simulator.lua` (descriptor, one scenario). The scenario now has **13 steps**
  (`H.Timeline`, `modules/Simulator.lua:237-254`): six skill-ups around a lure on and off and a mount up and
  down, a seventh to Cooking's cap, a reputation gain into Revered and two currency gains, the second to its
  cap. Its comment (`:231-236`) names the three features with no step (E4, E8, E12) and why.
- **Providers** (`:101-190`, registered at `:480`): skill lines, level, class, race, name, weapon enchant,
  main-hand tooltip, speed and the tree reads. **No provider answers `NS.Compat.SpellKnown`**
  (`core/Compat.lua:312`), so during a session the specialization detection reads the player's real
  spellbook, and `S.Mine()` reads the player's stored record (`NS.Alts:Key()` is the AceDB key, the real
  character). Measured: with the player's record holding Dragonscale (by hand), a running session's sample
  Leatherworking row (146/150) draws **"Specialization | Dragonscale Leatherworking (set by hand)"**, and its
  trainer popup lists **one** group (the player's "(yours)"). The player's own data on the sample's row.
- **Stats in a session:** the stat readers (`modules/StatData.lua:27-47`) are globals, not Compat members;
  only `UnitSpeed` goes through the seam. So a session's Character Stats window draws the **player's own**
  stat values, scanned at the world's level (`NS.Compat.PlayerLevel`, 22). The explanation then reasons at
  level 22 over the player's numbers. Measured with a defense of 300: the Defense stat's lines read
  "Same-level mob | misses 12.6%" and "No crits from a +3 boss at | 250", a level-22 character's numbers
  (the defense clamped to 5 × 22 = 110) beside the player's 300; at level 60 the same reading gives
  5.0% and 440.
- **Spec steps:** none. **Fold steps:** none (the fold is a click).

### D. One-shot previews and showcases

Unchanged: the skin picker's preview is test mode itself. No showcase screen, no `debug hold`.

### E. Sample people

Unchanged: `Sim.Sample("forever")` rows 1 (the protagonist), 5, 3 and 2 (the alts). No person literal outside
`tests/` (`tests/test_sample_names.lua`). The specialization NPCs in the popup are real game NPCs with real
npc ids (`defaults/Specializations_Forever.lua`), not sample people: preview-mode's invented-content and
invented-id rules do not bind them.

### F. Suites (the focus features)

| Suite | Cases | Touching test or sim mode | Red if the data stopped reaching the renderer? |
|---|---|---|---|
| `tests/test_specs.lua` | 12 | `:185` the gate hint reads the sample's level in test mode (a hand-built Engineering 230/300 entry, not the sample's own data) | yes for the level read; no sample row is involved |
| `tests/test_statmeaning.lua` | 14 | `:168` an alt's weapon lines use its level, test mode asks no reader; `:187` test mode's avoidance takes the cap, an alt and test mode memo apart | yes (each reads the built lines) |
| `tests/test_minimize.lua` | 18 | `:282` folded in test mode, a family window shows no strip and its title says the mode | yes |
| `tests/test_testsim.lua` | 29 | `:111-158` (TS-2) the strips on a detached and a merged window, re-pinned by TB-CL under the band | yes |

**Not covered by any case:** a session drawing no live specialization; a folded family window's title during
a session; the folded Journal's title in either mode; a detached block collapsed through its mark, or a merged
window with every section collapsed, keeping its strip in either mode; the explanation readers' secret path
driven by the kit's secret simulator (`tests/test_statmeaning.lua:104` marks a plain number secret through a
hand-made `issecretvalue`, not `T.secret`).

### G. Smoke rows (the focus features)

| ID | What it runs in test or sim mode | Results |
|---|---|---|
| SM-SPEC-7 | `/cl spec` set refused in test mode | blank |
| SM-CL20-4 | `/cl test`: the sample's stat tooltips explain, with the not-live footer; an alt's weapon cell uses its level (live alts: the sample's alts have no weapons) | blank |
| SM-MIN-5 | test mode and a session, folded Professions window: no strip, the mode in the title | blank |
| SM-TB-3 | `/cl test` with a block detached: the strip under the band | blank |
| SM-SPEC-1..6, -8, SM-CL20-1..3, -5, SM-MIN-1..4, -6..9, SM-TB-1..2 | live only | blank (SM-SPEC-8 passed, owner 2026-12-14) |

### H. Docs

- README usage (`README.md:67`, the test and sim paragraph: state words and the trip's steps).
- `docs/scope.md:25` (the trip), `docs/slash-dispatch.md:17` (`spec`) and `:19` (`test`, its state words),
  `docs/testing.md:35-37`, `docs/module-map.md:41` (the fixture row) and `:90` (the simulator row).
- `modules/Simulator.lua:231-236`, the scenario's no-step list (E4, E8, E12).

## 1.4 The client split

A `forever` addon: one column. The batch adds no Retail surface. Ids the focus features name:

| Data | Source | Verdict |
|---|---|---|
| Specialization spells 20219, 20222, 10656, 10658, 10660, 9788, 9787, 17039, 17040, 17041 | `defaults/Specializations_Forever.lua`, `spellVerified = wowf@1.60.1.71139` (SpellName rows, the frozen seed tables) | checked by the seed contract (`docs/validate-seeds.md`), not re-derived here |
| Specialization NPCs and quests | the same file; quests `foreverdb@v2026.11.27.57`; NPC places unverified until SM-SPEC-1..5 | owned by the seed contract and the smoke rows |
| Statistic, currency and faction ids of the sample | `docs/test-sim/2026-12-09/` (Forever 1.60.1.71139) | unchanged since |

Every fix proposed here names only ids already in `defaults/Specializations_Forever.lua` or the catalog
(weapon skill keys), so no new id needs an offline check.

## 1.5 Secret values and combat

- **Neither mode shows a combat-only state** (unchanged): test mode ends on combat and refuses in it; a
  session stops and refuses (`core/CharacterLedger.lua:61-70,94-107`).
- **The explanation readers** (`M.Api`, `modules/StatMeaning.lua:43-49`) turn a secret answer away like a
  missing one. The case covering it (`tests/test_statmeaning.lua:104`) marks a plain number secret with a
  hand-made `issecretvalue`; the kit's simulator (`T.installSecretValue`, `T.secret`) is not used, so a reader
  path that compared or added the value before the check would still pass. Marked `K` with plain numbers:
  a P3 row. In game: SM-CL20-5.
- **The fold in combat:** a family window's fold is refused in combat (secure overlays), covered by
  `tests/test_minimize.lua:243` and SM-MIN-4; neither mode reaches combat. The Journal folds in combat
  (`:299`).
- **Specializations:** read out of combat only (a tooltip, a popup); `C_SpellBook.IsSpellKnown` is not among
  the reads forever-quirks-§3 lists as secret.

## 1.7 The baseline

Run once, foreground, through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the scratchpad, on
`feat/2026-12-14-test-sim` at `2c53f7c`:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 229 files |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` (Forever only; `tests/client_pin.lua` pins it) | 1321 passed, 0 failed, 1 skipped (1322) |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 40 passed |

Green. Phase 2 can measure what it changes.
