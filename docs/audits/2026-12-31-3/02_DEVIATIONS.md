# 02 — Deviations: Ka0s Character Ledger, 2026-12-31, third run

Audited against Ka0s WoW Addon Standard **v2.154.0**. The prefix is **`SM-`**, kept from earlier runs. No new ID was
needed; the next free one is SM-40. Grades measure impact, not rule strength, and each entry names its MUST.

## Tally

| Basis | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline** (roots only) | 0 | 1 | 3 | 1 | **5** |
| **All entries** (roots + `derived from` dependents) | 0 | 1 | 3 | 1 | **5** |

There are no dependents in this run. **MUST failures: 4** on either basis (SM-34, SM-37, SM-38, SM-39).

Accepted, outside the tally: SM-20, covered by the `events-frames-taint-§10` row of `docs/ARCHITECTURE.md` ›
*Documented deviations* (decided 2026-12-08), and SM-32, by its `performance-§13` row (decided 2026-12-31).

**Verdict: minor deviations.** Nothing raises an error, writes SavedVariables from a game event or prints while the
addon is off. One finding can reach a player, and it needs the addon to be stood down first.

## Open

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **SM-37** | slash-commands-§7 (*Standing up rebuilds … as it is now*), options-ui-§29 (*Every route refreshes the cache*), anti-pattern #143's rule | Medium | MUST | *Show row tooltips* and *Show click hints* are read once and kept until a layout message arrives. That message is neither sent nor heard while the addon is stood down. So a player who hovers a row, disables the addon, unticks *Show row tooltips* and enables it again still gets the tooltips, with the box unticked. The next write to any layout setting, or a `/reload`, cures it. Reproduced again under both holds. **Asked, not answered yet.** | Drop the kept record in `NS.StandUp`. |
| **SM-34** | performance-§13 (ceilings judged strictly), anti-pattern #137 | Low | MUST | `tests/perf.lua` exits 1: the diagnostics report allocates 186797 bytes against a ceiling of 186600, in 3 ms. **It keeps the release battery's perf suite red (releasing-§2.B4).** The owner said yes on 2026-12-31; the `fixes` step has not reached it. | Pin the ceiling again from the figure measured last, after the debug step. |
| **SM-38** | toc-file-§5 | Low | MUST | `core\LauncherSetup.lua` reads `NS.Constants` at file scope from an earlier line of `# Core`, and its TOC line says Conventional. **Asked, not answered yet.** | Mark the line LOAD-BEARING and name `NS.Constants` and its file. |
| **SM-39** | standalone-windows (*Fading in and out*), anti-pattern #134 | Low | MUST | `S.Targets`, which lists the windows a dragged window can merge into, asks a detached window's own `IsShown()`. That stays true through the fade-out, so for up to the fade's 0.2 seconds a block that was just docked still counts as a target. Reproduced again with the fade live. **Asked, not answered yet.** | Read `NS.Fade.Shown(f)`. |
| **SM-19** | savedvariables (observation) | Info | — | The rename from `SkillMasterDB` imports nothing. Every tagged release carries the new name. | None needed. |

## Closed since the last run

| ID | Closed by | How it was checked |
|---|---|---|
| SM-35 | `e3718d6`: `SD:StandDown`, a re-read on the stand-up, and a handle judged by its time left | With either call removed in a scratch clone, the new cases go red |
| SM-35a | The same: the stepped read is canceled | The new step 4 case goes red without it |
| SM-35b | Steps 4 and 9 cover both, under both holds | The two mutations above. The kept tooltip switch, the third thing it named, is SM-37's own test |
| SM-36 | The badge and the Total both read 1486 | Read. It will drift again if a later fix adds a case without the badge. Its answer is still marked open for the `fixes` step |

## Checked and not filed

- **Shared subsystems.** The console, options toolkit, dispatcher, perf harness and test framework are LibKa0s
  modules here. The addon owns descriptors and stubs, which is the compliant state.
- **The other settings while the addon is off.** Every reaction a write runs was read. The waypoint arrow's, the
  Journal's and the toasts' only reconfigure or hide; the window, block, bar and feed ones are redone by the stand-up.
  `modules/RowTooltip.lua`'s record is the only kept copy of a setting that nothing refreshes. Turning the arrow's
  switch off and on while the addon is off showed no arrow.
- **Save boxes (v2.154.0).** The addon builds no text box of its own. The one text row kind is on settings pages and is
  AceGUI's `EditBox`, as options-ui-§36 wants.
- **A window that fades while the addon goes off.** The rule names an enable or disable as a hide that fades.
- **The other `IsShown()` reads.** They ask whether a frame is still being drawn, to repaint or park its rows, which is
  the physical state on purpose.
- **A line count.** `docs/ARCHITECTURE.md` gives `modules/Blocks.lua` 1021 lines and it has 1013 since `58b5081`. The
  chain's docs step runs later and counts again.
- **Declined library features.** Issues #5, #14, #15 and #16 decline optional modules and owe no register row.
