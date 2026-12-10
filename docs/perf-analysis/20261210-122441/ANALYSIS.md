# Analysis — 20261210-122441

- **Addon:** CharacterLedger 0.1.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `CharacterLedger`, the repository this bundle sits in; dump
  `version` = `0.1.0`, matching `CharacterLedger.toc:7` (`## Version: 0.1.0`); dump `schema` = 2,
  matching the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the
  TOC's `## Interface: 16001` (`CharacterLedger.toc:1`). Both arms have frames (6277 and 6269), so the
  delta was computed rather than zeroed. Every rounded figure in [`report.md`](report.md) reconciles
  with the four-decimal figure in [`dump.json`](dump.json): 35.8530 s → 35.9s, 175.0760 → 175.1 fps,
  5.7118 → 5.71 ms/frame; 32.2590 s → 32.3s, 194.3334 → 194.3 fps, 5.1458 → 5.15 ms/frame; delta
  0.5660 → +0.57; `statScan` 0.6906 → 0.69 ms, 0.6906 / 35.8530 = 0.0193 → 0.019 ms/s, 0.3909 → 0.391;
  `bonusRefresh` 13.4028 → 13.40 ms, 13.4028 / 35.8530 = 0.3738 → 0.374 ms/s, 4.6687 → 4.669. The
  dump line in the paste and `dump.json` are byte-identical (`cmp`). Nothing failed. The lead session
  ran these checks first, and they were run again here.
- **Captured:** 2026-12-10 12:24 local (the record's `timestamp` 1796885681, which is when the run
  finished), label `2026-12-10 12:23`
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter (spec recorded as `Hunter`) ·
  Desolace (no subzone) · solo
- **Delta:** +0.57 ms/frame — **not attributable to the addon** (barely over the 0.5 line, on arms
  about half the length the floor was calibrated on, and about 250 times what the buckets account for;
  see The arms)
- **Previous capture:** none — this is the first

## Headline

The first in-game capture of CharacterLedger, on WoW Forever, version 0.1.0. The addon's bracketed
code cost **0.393 ms per second of combat** (14.0934 ms of Lua over a 35.853 s arm,
[`dump.json`](dump.json)), 0.0022 ms of a 5.71 ms frame on average. Almost all of it is
**`bonusRefresh`: three calls at about 4.47 ms each, the worst 4.669 ms**, which is 82% of one average
frame spent in a single call. That is a hitch-sized spike rather than a sustained cost, and it is the
one thing here worth acting on. The run exercised only the background data path: no window or detached
block was shown, so six of the eight declared buckets never fired. The +0.57 ms/frame delta is not the
addon.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 35.8530 | 6277 | 175.0760 | 5.7118 |
| suspended (addon inert) | 32.2590 | 6269 | 194.3334 | 5.1458 |
| **delta** (active − suspended) | +3.594 | +8 | −19.2574 | **+0.5660** |

The delta sits just above the ~0.5 ms/frame line at which `performance-§8` says a delta starts to
carry information, so it is nominally not "unresolved". It is **not attributable** to the addon, for
two reasons:

1. **The buckets account for almost none of it.** The addon's bracketed Lua cost 0.0022 ms/frame in
   arm A (14.0934 ms over 6277 frames). The delta is about 250 times that. The two buckets that fired
   are the addon's only measured work in the arm. The capture does not show that the other
   0.56 ms/frame is the addon's code.
2. **The arms are short, so the floor is wider than its nominal value.** The ±0.3 ms/frame run-to-run
   spread the standard quotes was calibrated on 60–80 s arms. These are 35.9 s and 32.3 s, about half
   that, so the spread here is wider by an amount no capture has measured. On arms this short, a delta
   0.07 ms/frame over the 0.5 line is within normal instrument drift. (On Forever these arm lengths are
   what the owner can get, so this is the standing condition for this client, not a protocol miss.)

The arms differ by 3.594 s (B 10.0% shorter) but have nearly the same frame count (6277 against 6269),
so arm B ran at a higher frame rate. Suspend also stops the unbracketed work that follows each
bracket (the `BONUSES_UPDATED` and `STATS_UPDATED` consumers, see below). With no window shown those
consumers do little, and nothing in this record measures them.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
35.8530 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column** (in this
run no nested bucket fired, see below).

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `windowRender` | — | — | — | — | none declared — a root (`core/PerfSetup.lua:32`); **absent: never fired** |
| `detachedRender` | — | — | — | — | none declared — a root (`core/PerfSetup.lua:33`); **absent: never fired** |
| `skillScan` | — | — | — | — | none declared — a root (`core/PerfSetup.lua:35`); **absent: never fired** |
| `statScan` | 2 | 0.6906 | 0.0193 | 0.3909 | none declared — a root (`core/PerfSetup.lua:36`); no `observedWithin` in the record: ran at top level |
| `bonusRefresh` | 3 | 13.4028 | 0.3738 | 4.6687 | none declared — a root (`core/PerfSetup.lua:37`); no `observedWithin` in the record: ran at top level |
| `statisticsRead` | — | — | — | — | declares `within: windowRender` (`core/PerfSetup.lua:42`); **absent: never fired**, so the declaration is neither confirmed nor contradicted |
| `repRead` | — | — | — | — | none declared — a root (`core/PerfSetup.lua:43`); **absent: never fired** |
| `currencyRead` | — | — | — | — | none declared — a root (`core/PerfSetup.lua:44`); **absent: never fired** |

**Total accounted cost: 0.393 ms per second of combat.** That is 14.0934 ms of Lua across the two
roots that fired (`statScan` + `bonusRefresh`) over 35.8530 s, or 0.0022 ms per frame against a
5.7118 ms frame, 0.04% of arm A's frame time. Both buckets are roots and neither carries an
`observedWithin` or `observedMixed` field, so adding them does not double count. `docs/performance.md`
notes that `statScan` can run inside `windowRender` on a cold start, with no declaration saying so. No
window rendered in this arm, so that undeclared overlap cannot have occurred here.

The ratios that survive a change of combat duration:

- **`bonusRefresh`: 4.4676 ms per call** (13.4028 / 3), worst 4.6687 ms. The other two average
  4.3670 ms, so the three calls are alike; there is no single outlier. 0.084 calls per second of
  combat.
- **`statScan`: 0.3453 ms per call** (0.6906 / 2), worst 0.3909 ms. 0.056 calls per second.
- **Worst single call anywhere: 4.6687 ms** (`bonusRefresh`), 81.7% of one 5.7118 ms frame. At this
  frame rate one such call roughly doubles the frame it lands in.

### Why `bonusRefresh` costs what it costs

`B.Refresh` (`modules/Bonuses.lua:320-333`) is the debounced reaction to the player's
`UNIT_INVENTORY_CHANGED` and `UNIT_AURA` (`modules/Bonuses.lua:358-361`, `:372-373`; debounce
`B.DEBOUNCE` 0.2 s, `:21`, `:343-349`). Inside its bracket it calls `B.Invalidate` (`:220-224`), then
`B.HasLiveTemp()` (`:240-246`) to decide whether to run the temp-bonus ticker. `HasLiveTemp` walks
`candidates()` (`:207-217`). The cache was just dropped, so this **rebuilds it inside the bracket**. On
an items invalidation, `collectItems` (`:192-197`) reads the tooltip of all 19 equipped slots through
`C_TooltipInfo.GetInventoryItem` (`B.ItemLines`, `:84-88`; `core/Compat.lua:304-308`) and matches
every line against the patterns (`parseSlot`, `:155-170`). The `line` pattern is `"%+(%d+) (.+)"`
(`:29`). It matches any "+N <stat>" line, so ordinary stat lines become candidates too, and
`HasLiveTemp` filters by skill name only afterwards.

The lead ran diagnostics after the run, with debug logging turned on only then, so they describe the
state just after the run, not during it. They report `bonus cache sources=42 items=42 buffs=0`: 42
parsed candidates, all from items. A buffs-only refresh keeps the item list cached
(`B.Invalidate("buffs")`, `:220-224`), and with no buffs it would cost little. A per-call cost of
~4.5 ms is consistent with the 19-tooltip item path being re-read on each call. The record does not
say which event drove each refresh, so that is an inference from the cost, not a measurement.

The work runs whether or not anything displays it. The bracket closes before `BONUSES_UPDATED` is sent
(`:331-332`), and the consumers are not bracketed: `modules/Blocks.lua:941-945` (the window and the
detached blocks, both of which return early when hidden: `modules/Window.lua:730-733`,
`modules/Detached.lua:597-605`) and the LDB feed refresh (`modules/Broker.lua:352-361`, registered at
`:430`). In this run no window was shown, so the 19-tooltip read fed nothing on screen.

### Why `statScan` costs what it costs

`S:Scan` (`modules/StatData.lua:283-290`) reads every stat definition and assembles the model. It is
reached through the 0.2 s throttled `flush` (`:323-326`, `:330-333`) from the unit stat events listed
at `:309-318`. Two scans in 35.9 s of combat means the throttle merged whatever stat events arrived
into two passes. 0.35 ms per full stat read is unremarkable.

### What the run did not exercise

Six of the eight declared buckets are absent, and each absence says something about the run:

- **`windowRender` and `detachedRender` never fired.** The post-run diagnostics report the window not
  shown and all 11 blocks docked (none detached), so no render pass ran. This capture does not
  measure the addon's UI cost on Forever.
- **`statisticsRead` never fired.** It is reached from a render (none ran), from the LDB tooltip (which
  the absence suggests was not opened in arm A) or from the Statistics re-read timer. Its declared
  `within: windowRender` stays an unverified claim.
- **`skillScan` never fired.** None of `SKILL_LINES_CHANGED`, `CHAT_MSG_SKILL` or `PLAYER_LEVEL_UP`
  (`modules/SkillData.lua:21`) led to a scan in arm A: no skill-up and no level-up landed during the
  arm.
- **`repRead` never fired.** No `UPDATE_FACTION` reached it during the arm (`modules/RepData.lua:39`).
- **`currencyRead` never fired.** No `CURRENCY_DISPLAY_UPDATE` reached it during the arm
  (`modules/CurrencyData.lua:38-39`).

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **Arm length.** A ran 35.853 s, B ran 32.259 s, 10.0% shorter. Both are about half the 60–80 s the
  resolution floor assumes, which on Forever is the best available.
- **The pulls.** Nothing ties the two arms to the same mob. A 17 s gap separates them (`Experiment A
  ENDED` 12:23:48, `Experiment B RECORDING` 12:24:05), with the suspend at 12:24:00.
- **No `/reload` and no zone change.** One `run started` banner (12:23:05) and no world transition in
  the log. The `where:` line is taken once, at the start, so arm B's zone is inferred from the absence
  of a transition.
- **Solo, open world, both arms.** Desolace is a quiet zone, which is what `performance-§7` asks for.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` comes before arm B armed, and `addon
  RESUMED — events and frames restored` after it, as `performance-§6` requires. The brackets record
  only inside an experiment window (`libs/LibKa0s/PerfSampler.lua:228`, `:238`), and arm B ran
  suspended, so the bucket figures are arm A's. The record itself carries one aggregate `buckets`
  object, so that split comes from the library's design; the record does not show it.
- **Debug logging was off during the run.** Every run line is `[Perf]`. Debug was turned on at
  12:24:42, after the report, for the diagnostics the lead quoted in its notes.

## What moved

First capture — nothing to diff against; every figure above is a baseline reading for 0.1.0 on WoW
Forever.

## Actions

1. **Take `bonusRefresh`'s item re-read off the hot path, or bound it.** Each call cost about 4.5 ms
   and the worst 4.669 ms, 82% of a 5.71 ms frame, in combat, with no window open to show the result.
   Options to weigh in `modules/Bonuses.lua`. First, make `B.Refresh` (`:320-333`) only invalidate,
   and let the first consumer that needs a breakdown rebuild `candidates()`. `HasLiveTemp`
   (`:240-246`) could answer from the main-hand enchant expiry and the buff list alone, since only
   those carry `temp` candidates (item lines are always `perm`, `:167`). Second, drop non-skill lines
   at parse time (`parseSlot`, `:155-170`), so the 42-candidate list shrinks to the lines that name a
   skill. Confirm which event invalidated the items in combat before choosing. **New here.**
2. **Retake with the window shown and at least one detached block** so that `windowRender`,
   `detachedRender` and (by unfolding a Statistics category) `statisticsRead` fire. That also settles
   whether `statisticsRead` is observed inside `windowRender`, as `core/PerfSetup.lua:42` declares.
   This capture measured only the background data path. **New here.**
3. **Consider bracketing the unbracketed consumers of `BONUSES_UPDATED` and `STATS_UPDATED`.** The
   LDB feed refresh (`modules/Broker.lua:352-361`) runs after every refresh and scan and is in no
   bucket, so if a broker display is up, its cost is invisible to every capture. This is an
   instrumentation gap, not a known cost. **New here.**
4. **`docs/performance.md:70` still says no capture has been taken.** That line is now false. It is
   outside this bundle's write scope, so it is left for the next docs pass. **New here.**

**Baseline for Forever 0.1.0 (background data path only, no UI shown):** 0.393 ms/s accounted cost;
`bonusRefresh` 4.4676 ms per call, worst 4.6687 ms; `statScan` 0.3453 ms per call, worst 0.3909 ms.
