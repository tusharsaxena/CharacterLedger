# Test and sim mode re-look, 2026-12-16: coverage and the standards check

Phase 1. Rows are the focus features of `01_INVENTORY.md` §1.1 (what the release changed since
`docs/test-sim/2026-12-14/`), one per state that draws differently. Columns: **T** test mode (`sample` unless a word
is named), **S** the `fishingTrip` scenario, **K** the suites, **M** the smoke rows. The unlock preview (`U`) and
one-shot previews (`P`) do not apply (inventory groups B and D). One client (Forever), so one column per source. The
marks are the command's: `T`, `S:<scenario>#<step>` (or `S` where every step draws it), `K:<file>:<line>`, `M:<ID>`,
`—` (not covered, a gap) and `n/a` (with the reason). The rows the 2026-12-14 bundle walked (SP, SX, MN, TB) are not
repeated; all of them are covered or n/a after its fixes (its `04_PLAN.md`), and the smoke rows they owed have passed.

## Row tooltips: option A and B (CL-TIP, R8-CL2, R8B-CL1)

| # | Feature or state | T | S | K | M | Note |
|---|---|---|---|---|---|---|
| RT1 | A stat's tooltip, option A (kind line, bar, "What it gives you", sub-headings, indented rows, footnotes, hints) | T (every sample stat) | S (the player's own stats, live, TS-5 of 2026-12-14) | K:test_statmeaning:369, :454 | M:SM-ROWTIP-3, -4; SM-R8CL-7 | |
| RT2 | A skill's tooltip, option B (heading bands, one-line notes and hints) | T (every sample skill) | S | K:test_statmeaning:327, :538 | M:SM-R8CL-8, -9 | |
| RT3 | The weapon table: header row on its own line, two measured columns, the widest boss value at the largest Font size | T (10 weapons; any Font size) | S | K:test_tooltip_fonts (R8B-CL1 cases) | M:SM-R8CL-13, -14 | |
| RT4 | The crit row as **"Your crit chance"** (the character's crit known; heat band `better`) | **—** | n/a | K:test_statmeaning:350 | — | Measured: every sample weapon draws "Crit chance lost"; `ownCrit` asks `NS.StatData` only live (`modules/StatMeaning.lua:484-488`), though the sample carries meleeCrit 7.42 and rangedCrit 9.12. **Gap** (TS-2). In a session the weapon is the world's and the stats the player's, so a known crit would mix the two: n/a there |
| RT5 | The crit row as "Crit chance lost" (no crit known) | T (every sample weapon, measured) | S | K:test_statmeaning:350 | M:SM-ROWTIP-5 | |
| RT6 | "Crit chance gained" / "Crit chance change" | n/a | n/a | K:test_statmeaning:589 (`critGained`, `HeatSigned`) | — | Needs a skill over the target's defense: a bonus past the cap, which Forever's sample has none of (no racial, GitHub issue #10) |
| RT7 | An alt's weapon tooltip at its level ("Their cap (Lv 41)", the table at Lv 41 / Lv 44 boss) | T (the Warrior's Swords and Maces, measured) | n/a | K:test_testsim:716 | M:SM-ROWTIP-5, SM-TS-14 | Alts stand aside in a session |
| RT8 | An **alt's stat** tooltip at its level, with none of the player's readers | **—** | n/a | K:test_statmeaning:432 | M:SM-ROWTIP-5 (live alts) | No sample alt carries stats (`modules/Preview.lua:270-290`, `defaults/Preview_Forever.lua:193-213`). **Gap** (TS-3) |
| RT9 | The Alts Stats sub-tab: a value for an alt with a snapshot, a dash for one without | dash only | n/a | K (FB-33 cases) | — | The value state needs RT8's data. **Gap** (TS-3) |
| RT10 | Tree row tooltips: roles, a header's fold hint, a leaf's link and menu hints after a divider | T (every sample faction, currency, statistic; measured) | S | K:test_statmeaning:546 | M:SM-R8CL-10 | |
| RT11 | The LDB Classic tooltip's palette | T | S | K (R8-CL2 cases) | M:SM-R8CL-11 | |
| RT12 | The next owner after a sweep (no stale band, rule or column) | n/a | n/a | K:test_tooltip_fonts (R8B-CL1 sweep) | M:SM-R8CL-12, -15 | A tooltip's teardown, not a mode state |

## Tooltip colors (R9-CL1, R9-CL2)

| # | Feature or state | T | S | K | M | Note |
|---|---|---|---|---|---|---|
| C1 | Label tints: `you`, `youSub`, `them`, `themSub` | T (all four, measured) | S | K:test_statmeaning:612, :654, :674 | M:SM-R9CL-2..4 | |
| C2 | The heat scale: `heat1` to `heat5` on a number | T (all five steps on own rows, measured) | S | K:test_statmeaning:589 | M:SM-R9CL-2..4 | |
| C3 | Below cap: fine, low, far below | T (fine: Guns, Two-Handed Axes, Defense; far below: Bows, Daggers, the 1/110 weapons; low: the Warrior's Maces 188/205) | S | K:test_statmeaning:612 | M:SM-R9CL-5 | |
| C4 | A currency at its cap: Cap in `warn` | T (Tarnished Undermine Real 165/165) | S:fishingTrip (the second currency gain to its cap) | K (R9-CL1 tree cases) | M:SM-R9CL-6 | |
| C5 | A reputation's or currency's **"This session"**: a gain `good`, a loss `bad` | **—** (draws the player's live gains on the sample's rows, never the sample's own) | S (the session log's override: the trip's reputation and currency gains) | K:test_reputations:405-420 (hand-built entries) | M:SM-R9CL-6 (live) | Measured: live Ironforge +300 drawn on the sample's Ironforge; the sample's Stormwind +25, Honor Points +34, Darkmoon Prize Ticket −8 never drawn. **P1** (TS-1) |
| C6 | A reputation **"At war"** in `bad` (the heat's red) | **—** | **—** | K:test_reputations:410 (hand-built) | M:SM-R9CL-6 (live) | No sample faction is at war; `faction()` passes no `atWarWith`. **Gap** (TS-4) |
| C7 | The LDB gain "+N" in `cl.heat1` | T (the sample Log's gains) | S (each skill-up step) | K (R9-CL1 broker case) | M:SM-R9CL-7 | |
| C8 | High Contrast: sub tints undimmed | T (any skin via the picker) | S | K:test_skin_defaults | M:SM-R9CL-8 | |
| C9 | The green summary line between two spacers (a weapon's cap sentence; Defense skill and stat) | T (12, measured) | S | K:test_statmeaning:574 | M:SM-R9CL-1 | |

## Window chrome (FF-2, FF-3, R8-CL1, R8B-GRIP)

| # | Feature or state | T | S | K | M | Note |
|---|---|---|---|---|---|---|
| W1 | **Test mode's windows fade**: on fades in the main window and Journal it opened, off fades them out, a second toggle inside the fade-out reverses it | T | n/a | **—** | **—** | Routed through `NS.Fade` and `W.IsShown()` logical (`modules/Window.lua:954`), but no case toggles test mode under `W.FadeMode("live")`, and no smoke row runs test mode with a fade. **P3** (TS-5) |
| W2 | The step panel fades (library, Sim 9.3.13.8) | n/a | S | library's suite | — | The host owes nothing |
| W3 | A folded family window: the fold's "Test mode" / "Simulation" after its plain title | T | S | K:test_minimize (FF-3 cases) | M:SM-FOLD-1 | |
| W4 | The folded Journal's marker | T | S | K:test_minimize (TS-6) | M:SM-FOLD-2 | |
| W5 | A mode changed while folded | T | S | K:test_minimize (FF-3) | M:SM-FOLD-3 | |
| W6 | A detached block collapsed, a merged window all collapsed: the strip stays under the band | T | S | K:test_minimize (TS-6) | M:SM-TS-16 | Compliant marker; **not named in the docs** (preview-mode, *A minimized window keeps a marker*). **P3 doc** (TS-6) |
| W7 | A narrow window's title bounded; folded, sized so the mode word follows | T | S | K:test_header_buttons:338 (test mode) | M:SM-R8CL-3 | The sim word takes the same sizing path (no own case; see *Not proposed*) |
| W8 | A locked window's grip hidden, folded and expanded while locked | n/a | n/a | K:test_grip_lock (8 cases) | M:SM-GRIP-1..5 | The lock is not a mode state; neither mode moves it |
| W9 | Fade off, 0 s; opacity as resting alpha | n/a | n/a | K:test_fade | M:SM-FADE-4..6 | Settings, not mode states |

## Waypoints (R8-CL3)

| # | Feature or state | T | S | K | M | Note |
|---|---|---|---|---|---|---|
| A1 | Arrow source TomTom, TomTom loaded: the sample arrow reads "Sample: TomTom's arrow points to real waypoints" | T | n/a | K:test_round7 (FB-SM-05) | — | The trip sets no waypoint |
| A2 | Arrow source Character Ledger's arrow, TomTom loaded: the sample names the trainer | T | n/a | K:test_round7 (R8-CL3 test mode) | M:SM-R8CL-5 | |
| A3 | The arrow off: "Sample: Character Ledger's arrow is off" | T | n/a | K:test_round7 | — | Unchanged by R8-CL3 |

## Totals (Forever, the one client)

| | Rows | Shown by T or S | Gap: not shown, or shown wrong | `n/a` to both modes |
|---|---|---|---|---|
| Now | 33 | 24 | 5 | 4 |
| After the approved rows | 33 | 29 | 0 | 4 |

Each row counted once. **Shown** has a T or S cell that draws the state through the real render path. **Gap** has
none (RT4, RT8, RT9, C6: a suite case or a live smoke row at best, which a player in test mode never sees), or a T cell
that draws the player's data in the sample's place (C5, the P1). **`n/a`** cannot draw in either mode, with the reason
in its note (RT6, RT12, W8, W9); each has a `K` case, and W8 and W9 a smoke row. W1 is shown but has neither a case
nor a smoke row: P3 depth (TS-5), not a gap. W6 is shown and pinned; its doc line is TS-6.

## Event-driven features with no scenario step

| # | Feature | Step, or why not |
|---|---|---|
| — | None added since 2026-12-14 | The release's changes are hover-, click- and setting-driven. The trip's existing steps already drive what reads a session (C4, C5, C7). |
| E16 | A specialization learned | In the scenario's no-step list (TS-8 of 2026-12-14): the level-22 world is under every gate and a session's snapshot writes nothing. |
| E4, E8, E12 | (2026-12-09) a weapon gap, a skill trained, a statistic changing | Carried forward as Deferred: `docs/test-sim/2026-12-09/04_PLAN.md` D3, `docs/test-sim/2026-12-14/03_FIX_LIST.md` TS-10. |

## The standards check (v2.134.0)

Each rule cited, never restated. Only the surfaces the focus features touch, and the rules a fix here meets.

| Rule | What it asks of these surfaces | State |
|---|---|---|
| preview-mode, *Kept current at every release*, Coverage | Every display element the release adds or changes that the preview draws appears in the placeholder data | **Not met** for three states: "Your crit chance" (RT4), an alt's stat explanation and the Alts Stats value (RT8, RT9), "At war" (C6). Met for the layouts, the tints, all five heat steps and the summary line |
| preview-mode, *Kept current at every release*, Fidelity | The data still drives the current render path | **Not met** for the tree rows' session line: test mode's reputation and currency tooltips read the live `NS.SessionLog` (`modules/RepData.lua:324`, `modules/CurrencyData.lua:337`), so the sample's own gains never draw and the player's do (C5). The simulator meets it (the log's override) |
| preview-mode, the test-mode bullet, *same render path* | Placeholder values in, real widget out | Met: every proposed fix feeds the sample through the existing readers (`NS.Preview.Log()`, the stat model, `P.FactionRows`) |
| preview-mode, *A display fades in and out*; standalone-windows, *Fading in and out*; anti-pattern #134 | Every show and hide of a window, a test or sim mode's included, through the fader; a toggle reads the logical state | Met by reading: `showTestSurfaces`/`hideTestSurfaces` call `MainWindow.Show`/`Hide`, `Journal.Show`/`Hide`, routed by `NS.Fade`; `openedForTest` reads `W.IsShown()`, the logical state. Not pinned by a case under live fades (W1); standalone-windows' *Testing* bullet **SHOULD**s one per routed toggle: TS-5 |
| preview-mode, *A minimized window keeps a marker* (fold's own marker from v1.134.0) | A window folding through `W.Fold` carries the fold's marker; one folding by host logic keeps its own, named in its docs | Met by the family windows and the Journal (FF-3). The detached and merged windows (host logic, standalone-windows *The minimize mark* ruling D1) keep their strip while collapsed, a marker readable without hovering; **not named in the docs**: TS-6. Claude's call D5 records why the strip, not a word, is this host's marker |
| standalone-windows, *Locking*; anti-pattern #135 | No grip shown or live on a locked window | Met (R8B-GRIP); not a test or sim state |
| preview-mode, invented-id bullet | No invented id reaches a client read | Met: the fixes add flags and numbers, no id; Bloodsail Buccaneers (87) is Forever's own |
| preview-mode, *Sample characters*, rules 1 to 6; anti-pattern #128 | Every named person from the library | Met: TS-3 adds a `stats` field to an existing `Sim.Sample` row, no person |
| preview-mode, *The in-game simulator*; Sim doc H1, H4 | Compat routing; session-only stores | Met and unchanged; TS-1 changes a test-mode read only (a session already reads the override) |
| options-ui-§15; slash-commands | One switch, the state words | Unchanged: no new state word is proposed (D2) |
| localization | New labels through the locale table, names never | No new label: "At war", "Your crit chance" and the stat lines are existing keys |
| savedvariables | Session-only stores | Met: every addition is fixture data built into `modules/Preview.lua`'s session-only `data` |
| testing-§12 | A case that can fail | Each proposed case names what turns it red (`03_FIX_LIST.md`) |
| testing-§5; documentation | The case inventory and badge; where the re-look is recorded | Phase 2b regenerates `docs/test-cases.md` and the badge; `docs/test-sim/` is already in the Documentation map |
| anti-patterns #97, #118, #126 | Markers present and docked; every start shows the panel | No new finding |
