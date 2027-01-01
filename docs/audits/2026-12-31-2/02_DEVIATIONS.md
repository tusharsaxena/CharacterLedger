# 02 — Deviations: Ka0s Character Ledger, 2026-12-31, second run

Audited against Ka0s WoW Addon Standard **v2.153.1**. The prefix is **`SM-`**, kept from earlier runs. New IDs
start at SM-37. Grades measure impact, not rule strength, and each entry names its MUST.

## Tally

| Basis | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline** (roots only) | 0 | 2 | 3 | 1 | **6** |
| **All entries** (roots + `derived from` dependents) | 0 | 2 | 5 | 1 | **8** |

| MUST failures | Roots | All entries |
|---|---|---|
| Count | **5**: SM-34, SM-35, SM-37, SM-38, SM-39 | **7**: adds SM-35a and SM-35b |

Accepted, outside both tallies: SM-20, covered by the `events-frames-taint-§10` row of `docs/ARCHITECTURE.md` ›
*Documented deviations* (decided 2026-12-08), and SM-32, by its `performance-§13` row (decided 2026-12-31).

**Verdict: minor deviations.** Nothing raises an error, writes SavedVariables from a game event or prints while the
addon is off. Two findings can reach a player, and both need the addon to be stood down first.

## New in this run

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **SM-37** | slash-commands-§7 (*Standing up rebuilds … as it is now*), options-ui-§29 (*Every route refreshes the cache*), anti-pattern #143's rule | Medium | MUST | **New code, 2026-12-31 (`ea9d59e`).** *Show row tooltips* and *Show click hints* are read once and kept until a layout message arrives. That message is neither sent nor heard while the addon is stood down. So a player who hovers a row, disables the addon, unticks *Show row tooltips* and enables it again still gets the tooltips. The panel shows the box unticked. The next write to any layout setting, or a `/reload`, cures it. Reproduced under both holds. | Drop the kept value in `NS.StandUp`. |
| **SM-38** | toc-file-§5 | Low | MUST | **Missed by earlier runs.** `core\LauncherSetup.lua` reads `NS.Constants` at file scope from an earlier line of `# Core`, and its TOC line says Conventional. The file's own header says LOAD-BEARING. | Mark the line LOAD-BEARING and name `NS.Constants` and its file. |
| **SM-39** | standalone-windows (*Fading in and out*), anti-pattern #134 | Low | MUST | **Missed by SM-29's list.** `S.Targets`, which lists the windows a dragged window can merge into, asks a detached window's own `IsShown()`. That stays true through the fade-out, so for up to the fade's 0.2 seconds a block that was just docked still counts as a target. The merged windows beside it read the logical state. Reproduced with a stand-in for the window's rectangle. | Read `NS.Fade.Shown(f)`. |

## Open from the first run of the day, measured again

The owner said yes to both on 2026-12-31. The `fixes` step has not run yet.

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **SM-35** | slash-commands-§7 (*Every timer … is canceled*; *Standing up rebuilds … as it is now*) | Medium | MUST | A pinned statistic freezes for the rest of the session when the addon stands down within a second of a counter moving and the Statistics window was not opened this session. The timer is canceled, its handle stays set, and later `CRITERIA_UPDATE`s are dropped. Reproduced again under both holds. | A stand-down of the module's own, and a re-read on stand-up. |
| SM-35a | slash-commands-§7 (*Every timer, ticker and `OnUpdate` is canceled*) | Low | MUST | Derived from SM-35. The stepped Statistics read leaves one timer armed on the stood-down addon; it wakes in the next frame, reads nothing and stops. | Cancel the stepper in the same stand-down. |
| SM-35b | slash-commands-§7 (*The conformance test*, steps 4 and 9) | Low | MUST | Derived from SM-35. Step 4 arms one dummy timer and step 9 compares registrations and a scale, so neither sees the gaps above, nor SM-37. | Queue a stepped read, a pending re-read and a kept tooltip switch in those steps. |
| **SM-34** | performance-§13 (ceilings judged strictly), anti-pattern #137 | Low | MUST | `tests/perf.lua` exits 1: the diagnostics report allocates 186797 bytes against a ceiling of 186600. It was 187028 on v1.151.0; v1.152.0 has one module fewer. It takes about 5 ms against a 16 ms budget. **It keeps the release battery's perf suite red (releasing-§2.B4).** | Pin the ceiling again from the figure measured last, after the debug step. |
| **SM-19** | savedvariables (observation) | Info | — | The rename from `SkillMasterDB` imports nothing. Every tagged release carries the new name. | None needed. |

## Closed since the first run

| ID | Closed by | How it was checked |
|---|---|---|
| SM-28, SM-28a | `NS.StandDown` hides the feed's tooltip; step 5 shows it in both styles and under both holds | With the line removed in a scratch clone, the three step-5 cases go red |
| SM-29 | The five sites read `NS.Fade.Shown` | Read, and two cases in `tests/test_statistics.lua` |
| SM-30, SM-30a to SM-30k | The twelve TOC lines are marked | A fresh scan finds none of the twelve |
| SM-31 | `panel.onShown` | `grep -rn SimPanel core modules settings` finds nothing |
| SM-32 | Recorded as the owner ruled | The row is in the register |
| SM-33 | The hub names `docs/pre-release-checklist/` twice | Read |
| SM-36 | The badge and the Total both read 1483 | Read. It will drift again if a later fix adds a case without the badge |

## Checked and not filed

- **Shared subsystems.** The console, options toolkit, dispatcher, perf harness and test framework are LibKa0s
  modules here. The addon owns descriptors and stubs, which is the compliant state.
- **The other new settings while the addon is off.** The Journal's look, the toast settings and the trainer popup's
  read their values when they are used, so a write made while the addon is off is there when it comes back.
- **The other `IsShown()` reads.** They ask whether a frame is still being drawn, to repaint or park its rows, which is
  the physical state on purpose. SM-39 is the one that asks whether a window is open.
- **The seven *Hide ...* labels over 40 characters.** The settings bundle ruled that they are never drawn as a label.
- **The save box.** It is for the addon's own windows only, by the owner's ruling of 2026-12-31. None is on a settings page.
- **Declined library features.** Issues #5, #14, #15 and #16 decline optional modules and owe no register row.
