# 02 — Deviations: Ka0s Character Ledger, 2026-12-31

Audited against Ka0s WoW Addon Standard **v2.153.1**. The prefix is **`SM-`**, kept from earlier runs. New IDs
start at SM-34. Grades measure impact, not rule strength, and each entry names its MUST.

## Tally

| Basis | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline** (roots only) | 0 | 2 | 7 | 1 | **10** |
| **All entries** (roots + `derived from` dependents) | 0 | 2 | 21 | 1 | **24** |

| MUST failures | Roots | All entries |
|---|---|---|
| Count | **9**: SM-28 to SM-36 | **23**: adds SM-28a, SM-30a to SM-30k, SM-35a and SM-35b |

Accepted, outside both tallies: SM-20, covered by the `events-frames-taint-§10` row of `docs/ARCHITECTURE.md` ›
*Documented deviations* (decided 2026-12-08).

**Verdict: minor deviations.** Nothing raises an error, writes SavedVariables from a game event or prints while the
addon is off. Two findings can reach a player, both in the disabled state.

## New in this run

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **SM-35** | slash-commands-§7 (*Every timer … is canceled*; *Standing up rebuilds … as it is now*) | Medium | MUST | **New to the audits; the code dates from 2026-11-26.** A pinned statistic freezes for the rest of the session. `NS.StandDown` cancels the Statistics module's 1 second re-read timer but leaves its handle set, and the module then drops every later `CRITERIA_UPDATE` because it believes a re-read is waiting. It takes three things: a statistic is pinned, the Statistics window was not opened this session, and the addon is disabled or a performance capture starts within a second of a counter moving. Opening the window afterwards does not cure it; `/reload` does. Reproduced under both holds. | Give the module its own stand-down, which drops the timer, the handle and the watch, and re-read on stand-up. |
| SM-35a | slash-commands-§7 (*Every timer, ticker and `OnUpdate` is canceled*) | Low | MUST | Derived from SM-35. The stepped Statistics read runs on the library's timer, which `addon:CancelAllTimers()` cannot reach, and nothing calls `stepper:Cancel()` at the stand-down as the library asks. One timer is still armed on the disabled addon; it wakes in the next frame, reads nothing and stops. | Cancel the stepper in the same stand-down. |
| SM-35b | slash-commands-§7 (*The conformance test*, steps 4 and 9) | Low | MUST | Derived from SM-35. Step 4 arms one dummy timer of the addon's own and step 9 compares registrations and a scale, so neither sees the two gaps above. | Queue a stepped read and a pending re-read in those steps. |
| **SM-34** | performance-§13 (frame budgets, ceilings judged strictly), anti-pattern #137 | Low | MUST | **New since the last audit.** `tests/perf.lua` exits 1: the diagnostics report allocates 187028 bytes against a ceiling of 186600. The LibKa0s v1.151.0 re-vendor caused it: the report lists the library modules running, and two new ones add a line. It takes about 3 ms against a 16 ms budget, so a player sees nothing. **It does keep the release battery's perf suite red (releasing-§2.B4).** | Pin the ceiling again from the measured figure, with the cause and the date in the comment. |
| **SM-36** | documentation-§1 item 2 (*Keep-in-sync rule*) | Low | MUST | **New since the last audit.** The README's Tests badge reads 1445/1445 and the generated Total is 1446. The re-vendor commit added a case and regenerated the inventory without the badge. | Set the badge from `docs/test-cases.md` in whichever change last moves the count. |

## Open from 2026-12-30, measured again

The owner said yes to the first six on 2026-12-31. The `fixes` step has not run yet.

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **SM-28** | slash-commands-§7 (every frame the addon owns is hidden) | Medium | MUST | With the pointer on an LDB feed's tooltip, disabling the addon or starting a capture leaves the tooltip on screen, and cancels the timer that would have hidden it. Reproduced again in both styles and under both holds. | Hide it in `NS.StandDown`, before the timers go. |
| SM-28a | slash-commands-§7 (*The conformance test*, step 5) | Low | MUST | Derived from SM-28. `showEverything` in `tests/test_disabled.lua` leaves this surface out. | Add it, in both styles. |
| **SM-29** | standalone-windows (*Fading in and out*), anti-pattern #134 | Low | MUST | Five checks for an open window read `frame:IsShown()`, which stays true through a fade-out. Docking the Statistics block leaves `CRITERIA_UPDATE` registered until the next such event. Reproduced again. | Read `NS.Fade.Shown(f)`. |
| **SM-30** | toc-file-§5 | Low | MUST | `modules\Rows.lua` reads `NS.Chrome.SIZE` at file scope from an earlier line of the same section, and both lines are marked Conventional. Eleven more positions have the same defect. A second scan, written for this run, finds the same twelve. | Mark each line LOAD-BEARING and name what resolves. |
| **SM-31** | preview-mode (the simulator's panel, v2.129.0) | Low | MUST | `hookPanel` finds the library's step panel by its global name and hooks it. | Use the descriptor's `panel.onShown`. |
| **SM-32** | performance-§13 (`W.LoadingState`), anti-pattern #137 | Low | MUST | Each queued Statistics category shows the addon's own "Loading..." row. | Record it, as the owner ruled. |
| **SM-33** | documentation-§3 (`## Documentation map`) | Low | MUST | `docs/pre-release-checklist/` is tracked (12 files) and the hub does not name it. | Add it to both lists. |
| **SM-19** | savedvariables (observation) | Info | — | The rename from `SkillMasterDB` imports nothing. Every tagged release carries the new name. | None needed. |

### SM-30's dependents

Each is Low, fails the same MUST and is `derived from SM-30`.

| ID | TOC line | Reads at file scope |
|---|---|---|
| SM-30a | 40, `locales\enUS_Windows.lua` | `NS.L` (`locales\enUS.lua`) |
| SM-30b | 42, `locales\enUS_StatMeaning.lua` | `NS.L` (`locales\enUS.lua`) |
| SM-30c | 141, `modules\BlockProviders.lua` | `NS.Blocks` (`modules\Blocks.lua`) |
| SM-30d | 162, `modules\RowTooltip.lua` | `NS.BarStyle` (`modules\BarStyle.lua`) |
| SM-30e | 184, `modules\ProbeSections.lua` | `NS.Probe` (`modules\Probe.lua`) |
| SM-30f | 216, `modules\Journal.lua` | `NS.BLOCKS` and `NS.BlockDefs` (`modules\Blocks.lua`), `NS.Chrome` (`modules\Chrome.lua`), `NS.JournalFilters` (`modules\JournalFilters.lua`) |
| SM-30g | 236, `modules\BrokerTooltip.lua` | `NS.Broker` (`modules\Broker.lua`) |
| SM-30h | 240, `modules\BrokerPanel.lua` | `NS.Chrome` (`modules\Chrome.lua`) |
| SM-30i | 264, `settings\Rows.lua` | `NS.OptionsList` (`settings\BoxList.lua`) |
| SM-30j | 267, `settings\Broker.lua` | `NS.OptionsList` (`settings\BoxList.lua`) |
| SM-30k | 268, `settings\Alerts.lua` | `NS.SortedSkillKeys` (`settings\Skills.lua`) |

## Checked and not filed

- **Shared subsystems.** The console, options toolkit, dispatcher, perf harness and test framework are LibKa0s
  modules here. The addon owns descriptors and stubs, which is the compliant state.
- **A feed's tooltip while the addon is off.** A player can still hover a feed; it says the addon is off, and a 0.1 s
  check runs until the pointer leaves. The feeds are broker displays and the hover is the player's own act, so this
  is not filed. SM-28 is about a tooltip that was already up.
- **The other timer guards.** Skills, Stats, Reputations, Currencies, Alts, Bonuses, the secure overlay and
  the settings redraws each clear their handle on stand-up or ask whether it still has time left. Only Statistics
  does neither.
- **Declined library features.** Issues #5, #14, #15 and #16 decline optional modules and owe no register row.
