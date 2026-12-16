# Test and sim mode re-look, 2026-12-16: inventory

Run by `/dev-copilot:wow-test-sim-mode-data` (Phase 1), read-only on addon code, before the release that carries
everything on `master` since the tag `2.0.0-release` (`40dec48`, 2026-12-13). The owner's request: "update test/sim
mode data (we'll be releasing changes soon) for all addons that support it".

**Focus.** `git log 2.0.0-release..HEAD` holds two kinds of player-visible change:

- **Already re-looked** by `docs/test-sim/2026-12-14/` (frozen; every approved row landed, its `04_PLAN.md`
  ledger): Forever profession specializations (CL-12, GitHub issue #12, `7ad8a24`), the stat and weapon-skill
  explanations (CL-20, GitHub issue #20, `2959be0`, review `ed7c1e9`), every titled window minimizes (MIN-CL,
  `57aa381`, `0c1cf24`), the title bar no longer hideable (TB-CL, `60351f4`). This file cites that bundle for them
  and records only what moved since.
- **New since that bundle**, the focus here:
  - **CL-TIP** (`a4a1277`, `63d686c`): every skill and stat row tooltip laid out as option A (name and numbers,
    a muted kind line, the bar, "What it means" / "What it gives you" with sub-headings and indented rows, footnotes
    after a divider, one-line click hints); a weapon's crit row never negative ("Your crit chance" with the
    character's own crit, else "Crit chance lost"); an alt's stat explains at its own level.
  - **FF-2** (`9cdbdb9`, review `41ae523`): windows and displays fade through LibKa0s's fader (General > Window).
  - **FF-3** (`9112ddd`): the folded mode word is the library fold's own marker (`spec.marker`).
  - **R8-CL1** (`4f2b5d4`): a family window's title is bounded by its title-bar marks; folded, it is sized to its text
    so the mode word follows it.
  - **R8-CL2** (`552b444`): tooltip roles (option A) everywhere, a skill's tooltip as option B (heading bands, the
    weapon table's two columns, the green cap sentence, one-line notes and hints); tree rows gain click hints; the LDB
    Classic tooltip follows the palette.
  - **R8-CL3** (`3fe50af`): *Arrow source* (`waypoints.provider`): TomTom, or Character Ledger's arrow even with
    TomTom loaded; test mode's sample arrow label follows it.
  - **R8B-CL1** (`9544e4a`): the weapon table's header row on a line of its own, its columns measured.
  - **R8B-GRIP** (`3e4c7bf`): a locked window hides its resize grip through the library's `isLocked`.
  - **R9-CL2** (`40ff549`): a gap above and below the tooltip's green summary line.
  - **R9-CL1** (`1e294ad`): labels tinted by who acts (`you`, `youSub`, `them`, `themSub`), numbers on a five-step
    heat scale (`cl.heat1..5`); `good`, `warn` and `bad` read the scale; tree rows and the LDB gain take them
    (`docs/tooltip-colors.md`).
  - Not player-visible: the re-vendors (`7a60d1d` v1.134.0, `dbf0774` v1.135.0, `c7811dc`, `4f7f3b9`), the seed
    tool peel (CL-21, `0796932`), the smoke sign-offs.

The standards check and the inventory still cover the whole addon.

- **Standard:** v2.134.0 (2026-12-16), fetched from `tusharsaxena/WowAddonStandards@master` with `curl` into the
  session scratchpad: the index and, by its Sections list, preview-mode, options-ui, launcher, slash-commands,
  skinning, standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks, events-frames-taint,
  localization, savedvariables, library-stack, testing, automated-tests, documentation and anti-patterns.
- **Sim major:** `LibKa0s-Sim-1.0` version 9.3.13.8 (`Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua` 13,
  `SimPanelRender.lua` 8), read at the vendored tag `v1.135.0` from the sibling checkout
  (`git show v1.135.0:docs/api/Sim/version-9.3.13.8-docs.md`): *The host contract (H1–H10)*, *What the library
  enforces, and what it only documents*, *Sample characters*. New at this version: the step panel fades through the
  Widgets fader and its `IsPanelShown` answers the logical state (`LK-FADE`); the host owes nothing for it.
- **Provenance:** `CLAUDE.md:43` names LibKa0s v1.135.0. Every binding tag preview-mode and its neighbours name
  (v1.103.0, v1.105.0, v1.113.0, v1.130.0, v1.134.0 for the fade and the fold's marker, v1.135.0 for the grip) is at
  or below it, so a miss is a finding, not a re-vendor item.
- **Clients:** `forever` (`roster_clients.py CharacterLedger`). One client column (clients-§9).
- **Earlier answers:** the newest release record with `## Preview and simulation data` is
  `docs/automated-tests/20261210-233702/ANALYSIS.md` (*Refreshed*, citing the 2026-12-09 bundle). The newest re-look
  is `docs/test-sim/2026-12-14/`; it deferred its TS-9 (a session's Character Stats window draws the player's own
  stats) and TS-10 (2026-12-09's E4, E8, E12 with no step). Both are carried forward as Deferred in `03_FIX_LIST.md`.
- **Deviations read:** `docs/ARCHITECTURE.md` → `## Documented deviations` (ten rows). None covers a test or sim
  marker, the sample data, the simulator, the tooltips, the fade, the fold or the grip.

## 1.1 What the addon draws (the focus features)

### Surfaces the release changed since the last re-look

| # | Surface | Where |
|---|---|---|
| F1 | A **stat row tooltip**, option A: name and value, the muted kind line ("Bar scale: …"), the bar, "What it gives you" (a primary stat) or "What it means", each target group under a `sem.info` sub-heading with indented rows, a rate on its own line, footnotes after a divider, one-line click hints | `modules/RowTooltip.lua` `statLines`, `modules/StatMeaning.lua` |
| F2 | A **skill row tooltip**, option B: heading bands (`cl.headerBg`), a weapon's two-column table (same-level target, +3 boss; header row on its own line, columns measured, R8B-CL1), the green cap sentence between two spacers (R9-CL2), notes and hints on one line each | `modules/RowTooltip.lua` `skillLines` (`:380`), `NS.StatMeaning.WeaponTable` |
| F3 | The weapon table's **crit row**: "Your crit chance" (the character's own crit plus the target's change, clamped at 0%, heat band `better`) when the crit is known, else "Crit chance lost" (`critLost`), "Crit chance gained" or "Crit chance change" by sign | `modules/StatMeaning.lua` `critCols` (`:639-652`), `ownCrit` (`:484-488`) |
| F4 | An **alt's** weapon and stat tooltips at the alt's own level ("Their cap (Lv N)"), asking none of the player's readers | `modules/StatMeaning.lua` `M.Context` (`:554-562`), the Journal Alts cells |
| F5 | **Label tints** by who acts (`you`, `youSub`, `them`, `themSub`) and the **heat scale** (`heat1..5`) on every number with a good or bad sense; `good`/`warn`/`bad` on the same scale (Below cap fine/low/far below, a currency at its cap, a session gain or loss, At war) | `NS.StatMeaning.BANDS`/`Heat`/`HeatSigned`, `RT.TONES` (`modules/RowTooltip.lua`), `core/SkinSetup.lua` tokens, `docs/tooltip-colors.md` |
| F6 | **Tree row tooltips** (reputation, currency, statistic): roles and tints, click hints after a divider (a header folds, a leaf links and has a menu); a reputation's "At war" red; a reputation's or currency's "This session" gain green, loss red | `modules/RepData.lua:311-341`, `modules/CurrencyData.lua:314-344`, `modules/StatisticsData.lua` |
| F7 | The **LDB tooltip**: Classic style's headers and footer keys in the palette; a skill's session gain "+N" in `cl.heat1` | `modules/BrokerTooltip.lua` |
| F8 | **Fades**: the six family windows, the Journal, the trainer popup, detached and merged windows fade in and out (General > Window: on/off, 0 to 1 s); the library's windows (step panel, console, arrow) follow the same config | `core/WidgetsSetup.lua` `NS.Fade`, `settings/General.lua` |
| F9 | The **fold's marker**: a folded family window or Journal shows the library fold's "Test mode" (amber) or "Simulation" (cyan) after its plain title; a mode changed while folded takes at once; detached and merged windows fold by host logic and keep their strips | `modules/WindowFold.lua`, `modules/Window.lua`, `modules/Journal.lua`; `modules/Detached.lua`, `modules/Groups.lua` |
| F10 | The **title bounded** by the title-bar marks: centered while it clears them, else from the left inset to the leftmost mark, one line, truncated; folded with the mode word, sized to its text | `modules/Window.lua` (R8-CL1) |
| F11 | **Arrow source**: TomTom (default) or Character Ledger's arrow; the test-mode sample arrow's label names TomTom's arrow only when TomTom will be used | `modules/Waypoints.lua` `Wp:TomTom`, `modules/WaypointArrow.lua` `sampleLabel` (`:310-315`) |
| F12 | **The grip**: hidden while a window is locked, and while folded; lock routes re-sync it | `NS.Chrome.MakeResizable`/`SyncGrip`, the four window kinds |

### Options that change what the focus features draw

- `tooltips.row.explain` (on by default), the row tooltip's Font size (`tooltips.*.fontSize`; R8B-CL1's measured
  columns), the skin (High Contrast's undimmed sub tints; every `cl.label*` and `cl.heat*` token is a skin token).
- `general.fade`, `general.fadeIn`, `general.fadeOut` (General > Window, FF-2); Master opacity and Detached windows
  opacity as resting alphas.
- `waypoints.provider` (R8-CL3) with `waypoints.arrow` (the arrow off) and TomTom loaded or not.
- `windows.<family>.locked`, `journal.locked`, a block's own lock (the grip); `windows.<family>.minimized`,
  `journal.minimized`, `layout.blocks.<id>.collapsed` (the fold).

### States walked per focus surface

- **Amount:** a tooltip with and without a session line, a bonus, a table; an Alts Stats cell with a snapshot (a value)
  and without (a dash).
- **Values:** every heat step of every band (`worse`, `better`, `critsYou`, `missesYou`, `glanceDmg`, `critLost`,
  `critGained`, signed); Below cap fine (gap ≤ 10), low (11 to 24), far below (≥ 25); a currency below and at its cap; a
  session gain and loss; a faction at war; a crit known and unknown.
- **Variety:** a one-hand, a two-hand and a ranged weapon; a stat and a skill; the player and an alt; a reputation, a
  currency, a statistic and a header.
- **Time:** a fade in, a fade out, a toggle reversing a fade-out; a mode switched while folded.
- **Mode:** test mode (`sample`, `empty`, `specs`), a simulation, folded and expanded, locked and unlocked, every skin
  (High Contrast's sub tints), Font size small and large, Arrow source either way.
- **Client:** Forever only (no Retail column, clients-§9).
- **Combat:** tooltips draw in combat, where both modes are ended; a reader answered secret drops its line (TS-7 of
  2026-12-14); a fade-out finishes at once when combat starts (the library's).

### Event-driven features the release added

None new since 2026-12-14. Every focus change is hover-, click- or setting-driven (a tooltip, a fade, a fold, a lock,
a provider). The fishing trip's existing steps already exercise what reads a session: its skill-ups give the LDB gain
(F7, `cl.heat1`), its reputation gain into Revered and its two currency gains give the tree tooltips' "This session"
lines through the session log's override (`modules/Simulator.lua:385`). E16 stays in the no-step list (2026-12-14).

## 1.2 Inventory of test and sim data

Discovery ran the command's name pattern and switch grep over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. No new data file and no new builder since 2026-12-14; the new hits are readers (`modules/RowTooltip.lua`,
`modules/StatMeaning.lua`, `modules/WaypointArrow.lua`, `modules/WindowFold.lua`, `core/WidgetsSetup.lua`) and the
suites `tests/test_fade.lua`, `tests/test_grip_lock.lua`, `tests/test_header_buttons.lua` (R8-CL1 cases),
`tests/test_tooltip_fonts.lua`, `tests/test_round7.lua` (R8-CL3 cases).

What each source draws for the focus features was measured headless: a probe suite run in a scratch copy of the repo
(never in it) that turned test mode on and read `NS.RowTooltip.Lines` for every own skill and stat row, every tree row
and the Journal Alts cells, recording each line's `tone`, `rightTone` and `colTones`.

### A. Test mode

- **The one handler** is unchanged: `NS.ToggleTestMode(state)` (`core/CharacterLedger.lua:80-92`), the held state
  through `holdState` (`:47-58`), the words `sample`, `empty`, `specs` (`modules/Preview.lua` `P.STATES`). On, it
  shows the main window and the Journal it opened, the test toasts and the sample arrow (`showTestSurfaces`,
  `:25-32`); off, it hides what it opened (`:34-41`). Since FF-2 `MainWindow.Show`/`Hide` and `Journal.Show`/`Hide` go
  through `NS.Fade`, and `W.IsShown()` is the fader's logical state (`modules/Window.lua:954`), so
  `openedForTest` reads the logical state too.
- **The data set:** `NS.Preview_Forever` (`defaults/Preview_Forever.lua`), unchanged since TS-2/TS-4 of 2026-12-14.
  What it gives the focus features (measured):
  - **Tooltip layouts (F1, F2):** every own stat draws option A, every weapon option B; 12 green summary lines between
    spacers (10 weapons below cap, the Defense skill and the Defense stat: "No crits from a +3 boss at 250 defense",
    the level-22 value).
  - **Tints and heat (F5):** all four label tints and **all five heat steps** draw on the sample's own rows (`heat1`:
    Two-Handed Axes' "their damage", Melee and Spell Hit's Same-level target; `heat2`: Daggers' It dodges, Guns' You
    miss; `heat3`: It dodges at 1/110; `heat4`: You miss and Crit chance lost; `heat5`: It parries, Glancing white
    hits). Below cap: **fine** (Guns 5, Two-Handed Axes 3, Defense 10) and **far below** (Bows 29, Daggers 36, the
    1/110 weapons) on own rows; **low** only on an alt (the Warrior's Maces 188/205, gap 17, measured).
  - **The crit row (F3):** every own weapon draws **"Crit chance lost"**. `ownCrit` reads `NS.StatData` only when the
    context is live (`modules/StatMeaning.lua:484-488`), and test mode's context is not, so **"Your crit chance"
    never draws in test mode** although the sample carries `meleeCrit = 7.42` and `rangedCrit = 9.12`
    (`defaults/Preview_Forever.lua:96`). Measured on Bows: "Crit chance lost | ~1.2% | ~3.0%".
  - **Alts (F4):** the Warrior's Swords and Maces explain at level 41 ("Their cap (Lv 41)", "Below cap | 17 · low").
    **No alt carries stats**: `buildAlts` (`modules/Preview.lua:270-290`) copies skills and specs only, and the fixture's
    alts have no `stats` (`defaults/Preview_Forever.lua:193-213`), so every alt's Stats cell is a dash and **an alt's
    stat explanation at its own level never draws** (measured: the Warrior's stat cells answer no value).
  - **Tree rows (F6):** roles, tints and click hints draw on every sample faction, currency and statistic;
    Tarnished Undermine Real at 165/165 draws Cap in `warn`. **No sample faction is at war**: `faction()`
    (`modules/Preview.lua:158-164`) passes no `atWarWith`, so "At war" never draws.
  - **"This session" on a tree row (F6):** the sample's Log carries Stormwind +25, Ironforge +25, Honor Points +34 and
    Darkmoon Prize Ticket −8 inside its session (`defaults/Preview_Forever.lua:109-134`; `NS.Preview.Log():KindGainsFor`
    answers 25, 34 and −8, measured). But the reputation and currency tooltips read **`NS.SessionLog`** directly
    (`modules/RepData.lua:323-326`, `modules/CurrencyData.lua:337-338`), not `NS.Preview.Log()` as the Journal, the
    alerts and the skill rows do (`modules/Blocks.lua:890`, `modules/Alerts.lua:122`). Measured with the player's live
    log holding Ironforge +300 and Tarnished Undermine Real −5: in test mode the **sample's** Ironforge tooltip reads
    "This session | +300" (green) and its Tarnished Undermine Real "This session | −5" (red), while the sample's own
    Stormwind, Honor Points and Darkmoon Prize Ticket draw no session line. The player's live data on the sample's rows.
  - **The LDB gain (F7):** the broker reads the sample's `d.log:Gains()` (`modules/Preview.lua:307-317`), so the "+N"
    draws in `cl.heat1` in test mode.
  - **Fades (F8):** test mode's main window and Journal fade in on and out off, through the same `NS.Fade` routes as
    live. No case toggles test mode while a fade runs (see F).
  - **The fold (F9, F10):** a folded family window or Journal shows the fold's "Test mode"; detached and merged windows
    keep their amber strip under the band (TS-6 of 2026-12-14).
  - **Arrow source (F11):** the sample arrow names the trainer when Arrow source is Character Ledger's arrow, or when
    TomTom is not loaded; with TomTom loaded and Arrow source TomTom it reads "Sample: TomTom's arrow points to real
    waypoints" (`modules/WaypointArrow.lua:310-315`).
  - **The grip (F12):** test mode leaves the lock alone; a window's grip follows its lock in test mode as live.

### B. The unlock preview

Not used (unchanged): unlocking only frees the drags (and, since R8B-GRIP, shows the grips).

### C. The simulator

- Unchanged in shape: `core/SimSetup.lua` (the seam), `modules/Simulator.lua` (descriptor, the one scenario
  `fishingTrip`, 13 steps, its no-step list E4, E8, E12, E16 at `:231-236`). Providers as 2026-12-14 plus `SpellKnown`
  (TS-1 of that bundle).
- **What a session gives the focus features:** the stat rows are the player's own and explain live (TS-5 of
  2026-12-14), so their tints and heat are the player's; the weapon rows are the world's (level 22, not live), so their
  crit row is "Crit chance lost" as in test mode. The session log is overridden by the session's own list
  (`modules/Simulator.lua:385`, `NS.SessionLog:Override`), so the tree tooltips' "This session" lines read the trip's
  gains (Stormwind into Revered, Honor Points, Tarnished Undermine Real to its cap): the simulator is right where test
  mode is wrong. The world's factions are `P.FactionRows()` (fresh copies), so an at-war sample faction would draw in a
  session too.
- The step panel fades through the library (Sim 9.3.13.8); nothing for the host.

### D. One-shot previews and showcases

Unchanged: the skin picker's preview is test mode itself. No showcase screen, no `debug hold`.

### E. Sample people

Unchanged: `Sim.Sample("forever")` rows 1 (the protagonist), 5, 3 and 2 (the alts); no person literal outside
`tests/` (`tests/test_sample_names.lua`). Nothing proposed here adds a person.

### F. Suites (the focus features)

| Suite | Cases on the focus | Touching test or sim mode | Red if the data stopped reaching the renderer? |
|---|---|---|---|
| `tests/test_statmeaning.lua` | CL-TIP, R8-CL2, R9-CL1, R9-CL2 cases (`:327-703`) | none: each builds its own entry or uses `withSession(nil)` | yes for the model; no sample row is read |
| `tests/test_tooltip_fonts.lua` | R8B-CL1's header row, columns and sweep; R9-CL1's column tone | none | yes |
| `tests/test_testsim.lua` | `testsim 12-14 TS-4` reads the Warrior's weapon cells in test mode through the Journal (option B's table text, `:716-735`) | yes | yes |
| `tests/test_fade.lua` | 13 cases; two turn test mode on only for the sample's rows (`:201`, `:232`) | no case toggles test mode under live fades | n/a |
| `tests/test_minimize.lua` | the fold's marker in test mode, in a session, a mode changed while folded (FF-3, TS-6) | yes | yes |
| `tests/test_header_buttons.lua` | R8-CL1, `:338` folded in test mode, the title sized so the word follows | yes (test mode) | yes |
| `tests/test_round7.lua` | R8-CL3 test mode: Arrow source on our arrow with TomTom loaded names the trainer; FB-SM-05 the TomTom label | yes | yes |
| `tests/test_grip_lock.lua` | 8 cases | none (the lock is not a mode state) | n/a |
| `tests/test_reputations.lua`, `tests/test_currencies.lua` | the session line's tones (`test_reputations.lua:405-420`) and At war, on hand-built entries | none | no sample row is read |

**Not covered by any case:** a tree row tooltip's session line in test mode (the P1 above); "Your crit chance" on a
sample weapon; an alt's stat cell and its explanation in test mode; "At war" on a sample faction; test mode toggled
while its windows fade.

### G. Smoke rows (the focus features)

| ID | What it runs in test or sim mode | Results |
|---|---|---|
| SM-FOLD-1, -2, -3 | test mode and a session, folded family window and Journal; a mode changed while folded | pass (owner-marked 2026-12-16) |
| SM-R8CL-3 | `/cl test`, a narrow family window folded: the title and "Test mode" | pass (owner-marked 2026-12-16) |
| SM-R8CL-5 | `/cl test` with Arrow source on our arrow and TomTom loaded: the sample names the trainer | pass (owner-marked 2026-12-16) |
| SM-ROWTIP-1..6, SM-R8CL-7..15, SM-R9CL-1..8 | live only (the owner's own character); SM-R9CL-6 asks for a faction at war and a session gain and loss on a tree row, which the owner's character has to supply | pass (owner-marked 2026-12-16) |
| SM-FADE-1..10, SM-GRIP-1..5 | live only | pass (owner-marked 2026-12-16) |
| SM-TS-11..16 | the 2026-12-14 re-look's rows | pass (`001e749`, on the owner's word) |

### H. Docs

- README usage (`README.md:67`, the test and sim paragraph: the state words, the trip's steps).
- `docs/scope.md`, `docs/slash-dispatch.md:19` (`test`) and `:20` (`sim`), `docs/testing.md`, `docs/module-map.md`
  (the fixture row, `modules/Detached.lua:50`, `modules/Groups.lua`), `docs/tooltip-colors.md` (the R9 bands; it names
  no test-mode source for any state).
- **Not documented:** that a detached or merged window, which folds by host logic behind the stock mark, keeps its
  strip as its marker while collapsed. Only `docs/smoke-tests.md:2110-2113` and `docs/test-cases.md:1325` say so;
  preview-mode, *A minimized window keeps a marker*, asks that such a window's marker be named in its docs.

## 1.4 The client split

A `forever` addon: one column. The release adds no Retail surface. Ids the proposed fixes name: none new. The
at-war flag goes on Bloodsail Buccaneers (87), already in the fixture and checked against Forever's DB2 at
1.60.1.71139 by `docs/test-sim/2026-12-09/` (`tests/test_testsim.lua` TS-8). Alt stats are numbers keyed by
`NS.STAT_DEFS`, no game id. No id needs an offline check.

## 1.5 Secret values and combat

- **Neither mode shows a combat-only state** (unchanged): test mode ends on combat and refuses in it; a session stops
  and refuses (`core/CharacterLedger.lua:62-75,95-103`).
- **The heat scale** (`NS.StatMeaning.Heat`) reads only numbers the model computed after `M.Api` turned a secret
  reader away (`tests/test_statmeaning.lua:109`, on the kit's secret simulator since TS-7 of 2026-12-14); `Heat` answers
  nil for a non-number (`:607`). `K` with secrets; in game SM-CL20-5.
- **The fade:** the library finishes every fade-out at once when combat starts; no frame here is protected (FF-2's
  commit), so no fade-in-only case. Neither mode reaches combat.
- **The grip:** the lock is not combat-gated on these windows; a family window's fold is refused in combat (secure
  overlays), unchanged.

## 1.7 The baseline

Run once through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the scratchpad, on
`feat/2026-12-16-pre-release` at `bd03c7e`:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 231 files |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` (Forever only; `tests/client_pin.lua` pins it) | 1389 passed, 0 failed, 1 skipped (1390) |

Green. Phase 2 can measure what it changes.
