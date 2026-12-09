# Settings rework 2026-12-09: execution plan (Phase 2b)

Phase 2b of `/dev-copilot:wow-settings-rework`, run on `feat/2026-12-09-addon-polish` (the collection
run's branch, so no `feat/<date>-settings-rework` branch is made). `01_INVENTORY.md`, `02_PROPOSAL.md`
and `APPROVAL.md` are frozen from approval on; only the ledger below moves.

## The approved layout

`02_PROPOSAL.md` section 2, as amended by `APPROVAL.md`:

- **Pages:** 11 sub-pages become 9. Skills and Tooltips retire; every other page keeps its key and title.
- **Layout:** All windows (Spacing and clicks, then Block order), Professions, Skills, Character Stats,
  Currencies, Reputations, Statistics (each Window, then one subsection per block under its short name, or
  *Block* on a tree family's tab), Detached windows. Professions ends with Gathering hints; Skills' Window
  ends with Show unlearned skills.
- **Bars:** the five tabs stay. Main window tooltip > Size gains Bar width (px) and Font size. LDB tooltip >
  Size gains them too, all four shown in Classic only, plus one note under Size shown in the Main window
  style (amendment 1).
- **Broker > Tooltip:** Style and size first (Tooltip style, Apply skin to the tooltip, Width (px), Height
  (px)), then the section switches, the three tree feeds merged into one subsection.
- **Alerts > Alerts:** Rank and currency caps, Weapon skills, Skill ups, Sound.
- **Trainers and Waypoints:** Trainer popup (Show all trainers `solo`, first); Map pin and chat; Arrow
  (renamed from Waypoint arrow), Arrow text, Arrow position.

## The owner's answers

Q1 a, Q2 a, Q3 a; Q4 answered by amendments 2, 3 and 6 (`APPROVAL.md`, decision approve-amended, the run
lead on the owner's behalf).

## Claude's calls

- The style rows on Broker > Tooltip keep `NS.ApplyLook` and `NS.ClosesLdb`, stamped before the Broker
  page's feed refresh (`NS.Live(rows, refresh)` stamps only a row with no `onChange`).
- The LDB Size note is declared first in its subsection, so under Main window the heading is drawn over the
  note alone (a hidden row draws no heading; the note keeps it).
- SF-8's per-tab labels: *Thresholds in the window* (Main window), *Thresholds in the detached windows*,
  *Thresholds in the LDB tooltip*.
- *Block spacing (px)* says it reaches the LDB tooltip's Main window style (D-8).
- The Layout Defaults tooltip lists, in strip order, the block spacing and clicks, the block order, every
  window, every block, the gathering hints, Show unlearned skills and the detached windows.
- The Detached windows rows that named the old Blocks tab now say "its window's tab of this page".
- New locale keys sit in one block, before the file's closing loop; the retired keys (*Blocks*,
  *Tooltips*, the two retired pages' Defaults strings) are removed, *Waypoint arrow* becomes *Arrow*.
- The SF-1 register row names its re-check trigger as about 5,000 lines of options code or a measured
  cost; the options code is about 2,900 lines today.
- A new suite, `tests/test_settings_rework.lua`, pins each changed page's strip and subsections.

## Side findings left alone

- **SF-2** (Pins to `ReorderList`): held. `ReorderList` takes one `boundary` (two groups); Pins needs one
  per feed (six). Recorded as a library gap for P4; the GitHub issue is for the run lead to file (this
  phase makes no GitHub writes). No hand-rolled boundary.
- **SF-4** ('&' in block short names): out of 2b, a GitHub issue to file (`state:triaged`). The Layout
  subsections use the same short names meanwhile.
- **SF-5, SF-7:** resolved by Q2 and Q3.

## Ledger

| Step | What | Status | Commit |
|---|---|---|---|
| 1 | Plan: this file | done | 4c44243 |
| 2 | Rows: Layout, Bars, Broker, Alerts, Trainers; Skills and Tooltips pages retired, `settings/Tooltips.lua` out of the TOC | done | 4c44243 |
| 3 | Hooks: Block order from a host tab to `afterSubgroup["Block order"]` | done | 4c44243 |
| 4 | Duplicates: the Tooltips page's LDB rows folded into Broker > Tooltip | done | 4c44243 |
| 5 | Words: locale keys, location strings, dependent tails, Defaults tooltips, SF-3, SF-6, SF-8, the retired-name sweep | done | 4c44243 |
| 6 | Tests: the layout cases updated, `tests/test_settings_rework.lua`, `docs/test-cases.md` and the badge | done | 4c44243 |
| 7 | Docs: settings-panel, module-map, common-tasks, schema, known-limitations, ARCHITECTURE (SF-1 row), smoke rows | done | 4c44243 |
| 8 | Gate: luacheck 0/0, the Forever suite green, the seed tests, the line cap | done | 4c44243 |
| 9 | SF-2: held on the library gap (ReorderList takes one boundary); unblocked by GAPS G-40 (addon-side, no library change): one flat ReorderList per feed, `NS.Pins.Move(fid, from, to)` on the drop, the chevrons gone | done | 47e8c4d |
| 10 | Sweep: the last retired-name hit (a `modules/BrokerTooltip.lua` comment naming the Skills page) | done | 2308d5c |
| 11 | SF-2 and SF-4 GitHub issues: recorded as run side-findings rows (no GitHub writes this run); the SF-1 and SF-2 gaps already recorded for P4 | done | none (outside this repo) |
| 12 | G-01 (standard v2.129.0, options-ui-§4 now a MAY on measured load cost, no deviation row): the SF-1 row deleted from `docs/ARCHITECTURE.md` → `## Documented deviations` | done | f662f19 |
| 13 | G-30 (options-ui-§22, a selector on another page or tab): the Size note already complied; the Classic direction gained a note in Bars > LDB tooltip > Content naming the hidden rows and Broker > Tooltip > Style and size | done | 9353140 |
| 14 | G-37 (Options minor 41 `O.RefuseInCombat`): Bars' Copy settings and General's Reset all settings confirmations refuse in combat through the library (the LibKa0s v1.130.0 re-vendor) | done | 76a9544 |
| 15 | G-23: `docs/settings-rework/` named in the Documentation map's frozen stores (the LibKa0s v1.130.0 re-vendor) | done | 7268179 |
| 16 | The standards reference re-vendored at v2.129.0 (`/dev-copilot:wow-revendor-standards`): the Forever catalog block restamped, the sweeps clean | done | 211b778 |
