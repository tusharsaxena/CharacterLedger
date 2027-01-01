# 02 — Deviations: Ka0s Character Ledger

Audited against Ka0s WoW Addon Standard **v2.153.1** (`2a41941`). The prefix is **`SM-`**, kept from earlier
runs. New IDs start at SM-28. Grades measure impact, not rule strength, and each entry names its MUST.

## Tally

| Basis | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline** (roots only) | 0 | 1 | 5 | 1 | **7** |
| **All entries** (roots + `derived from` dependents) | 0 | 1 | 17 | 1 | **19** |

| MUST failures | Roots | All entries |
|---|---|---|
| Count | **6**: SM-28, SM-29, SM-30, SM-31, SM-32, SM-33 | **18**: adds SM-28a and SM-30a to SM-30k |

Accepted, outside both tallies: SM-20, covered by the `events-frames-taint-§10` row of
`docs/ARCHITECTURE.md` › *Documented deviations* (decided 2026-12-08).

**Verdict: minor deviations.** Nothing raises an error, writes SavedVariables from a game event or prints while
the addon is off. One finding is visible to a player.

## Deviations

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **SM-28** | slash-commands-§7 (*What MUST stand down*: every frame the addon owns is hidden) | Medium | MUST | **New.** `NS.StandDown` takes down every surface but the LDB feed's tooltip. With the pointer resting on the tooltip, `/cl disable` or the start of a performance capture leaves it on screen. `addon:CancelAllTimers()` then cancels the 0.1 s check that would have hidden it, so it stays after the pointer leaves, until the player hovers a feed again or reloads. Reproduced headlessly in both tooltip styles and under both holds. | Hide the feed's tooltip in `NS.StandDown`, before the timers go. |
| SM-28a | slash-commands-§7 (*The conformance test*, step 5) | Low | MUST | Derived from SM-28. `showEverything` in `tests/test_disabled.lua` says it shows every surface that can be on screen, and leaves this one out, so step 5 passes. | Add the tooltip to it, in both styles. |
| **SM-29** | standalone-windows (*Fading in and out*: a toggle reads the logical state), anti-pattern #134 | Low | MUST | **New.** Five reads that ask whether a detached or merged window is open call `frame:IsShown()`, which stays true through a fade-out. Docking the Statistics block back therefore leaves `CRITERIA_UPDATE` registered after its window has gone. The speed ticker's read has the same shape. Both correct themselves at the next event or repaint, so a player sees nothing. | Read `NS.Fade.Shown(f)` at the five sites. |
| **SM-30** | toc-file-§5 (a load-bearing position carries a comment saying so) | Low | MUST | **New.** `modules\Rows.lua` reads `NS.Chrome.SIZE` at file scope from `modules\Chrome.lua`, in the same section, and both lines are marked Conventional. A move the comment calls safe breaks the load. Eleven more positions have the same defect, listed below. | Mark each line LOAD-BEARING and name what resolves. |
| **SM-31** | preview-mode (the simulator's panel is reached only through the instance and the descriptor, v2.129.0) | Low | MUST | **New (rule after the last audit).** `hookPanel` looks up the library's step panel by its global name and hooks its `OnShow` and `OnHide`. The vendored library offers `panel.onShown` for exactly this. | Use the descriptor's `panel.onShown`; delete `hookPanel`. |
| **SM-32** | performance-§13 (a view that waits shows `W.LoadingState`), anti-pattern #137 | Low | MUST | **New (rule after the last audit).** While the stepped Statistics read runs, each queued category shows a row of the addon's own reading "Loading...". It borrows the library's word but not `W.LoadingState`. The rows already read stay drawn, so nothing is empty or wrong. | Record it as a deviation, or lay the library's loading state over the block. |
| **SM-33** | documentation-§3 (`## Documentation map`: frozen stores named once) | Low | MUST | **New (store from v2.140.0).** `docs/pre-release-checklist/` exists and is tracked; the hub's list of out-of-map directories does not name it. | Add it to both lists in that paragraph. |
| **SM-19** | savedvariables (observation) | Info | — | Recurs. The rename from `SkillMasterDB` imports nothing. Every tagged release carries the new name, so only pre-release installs are affected. | None needed. |

### SM-30's dependents

Each is Low and fails the same MUST. None graduates: same grade, same cause.

| ID | TOC line | Reads at file scope | Its comment today |
|---|---|---|---|
| SM-30a | 40, `locales\enUS_Windows.lua` | `NS.L` (`locales\enUS.lua`) | Conventional |
| SM-30b | 42, `locales\enUS_StatMeaning.lua` | `NS.L` (`locales\enUS.lua`) | Conventional |
| SM-30c | 141, `modules\BlockProviders.lua` | `NS.Blocks` (`modules\Blocks.lua`) | Conventional, though it names the read |
| SM-30d | 162, `modules\RowTooltip.lua` | `NS.BarStyle` (`modules\BarStyle.lua`) | group comment says call time |
| SM-30e | 184, `modules\ProbeSections.lua` | `NS.Probe` (`modules\Probe.lua`) | Conventional, though it names the read |
| SM-30f | 216, `modules\Journal.lua` | `NS.BLOCKS`, `NS.BlockDefs` (`modules\Blocks.lua`) | names call-time reads only |
| SM-30g | 236, `modules\BrokerTooltip.lua` | `NS.Broker` (`modules\Broker.lua`) | Conventional, though it names the read |
| SM-30h | 240, `modules\BrokerPanel.lua` | `NS.Chrome` (`modules\Chrome.lua`) | names call-time reads only |
| SM-30i | 264, `settings\Rows.lua` | `NS.OptionsList` (`settings\BoxList.lua`) | names another read; BoxList's line says render time |
| SM-30j | 267, `settings\Broker.lua` | `NS.OptionsList` (`settings\BoxList.lua`) | none for it |
| SM-30k | 268, `settings\Alerts.lua` | `NS.SortedSkillKeys` (`settings\Skills.lua`) | none |

## The 2026-12-08 findings

| ID | Now |
|---|---|
| SM-04 | Closed. No in-repo `path:line` citation is left in the live docs. |
| SM-07 | Closed. `README.md` has its Screenshots section. |
| SM-10 | Closed. Max CCN is 15 with no function warned on, and the watch list carries tracked dispositions, not repeated Accepted. |
| SM-19 | Open, Info. |
| SM-20 | Accepted by register row. No re-check trigger has fired. |
| SM-21, SM-21a | Closed. `docs/forever-probes.md` exists and is mapped. |
| SM-22 | Closed. It was to be reported once, and no new spec or plan has been added. |
| SM-23 | Closed. The row was narrowed on 2026-12-08. |
| SM-24 | Closed. Both hook bodies return first while stood down, and suites pin it. |
| SM-25, SM-26 | Closed. |
| SM-27 | Closed. The standard now names Ka0s Character Ledger. |

## Checked and not filed

- **Shared subsystems.** Console, options toolkit, dispatcher, perf harness and test framework are LibKa0s
  modules here. The addon owns descriptors and stubs, which is the compliant state.
- **Icon markup.** The three `|T` sites in `modules/Broker.lua`, `modules/BrokerTooltip.lua` and
  `core/SkinSetup.lua` draw Ka0s glyphs, which skinning-§11 keeps whole. The class sheet's piece is cropped
  through the library; the class atlas is drawn whole, as it should be.
- **Figure boxes (skinning-§12).** The Journal's session card is a figure box and complies: plain `Card`, muted
  label over a `text.highlight` figure, muted last line. The ETA card is a list, so it is not one.
- **Row tooltip.** Its tones and sizes come from the library's TooltipBlock roles, and its remaining tones are
  meaning colors. It is a whole tooltip of the addon's own, not a block added to another's, so `block:Header`
  was not asked of it.
- **Paint-time `IsShown` reads.** The other reads in `modules/Detached.lua`, `modules/Groups.lua` and
  `modules/Window.lua` decide whether to paint or park a frame still on screen, where the physical state is
  the right one.
- **Tests badge.** 1445/1445 matches the generated Total; the one declared skip is counted apart.
- **Declined library features.** Issues #5, #14, #15 and #16 decline optional modules and owe no register row.
