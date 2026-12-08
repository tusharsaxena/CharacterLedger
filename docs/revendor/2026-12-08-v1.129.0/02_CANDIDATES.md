# Candidates: LibKa0s v1.124.1 -> v1.129.0

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits), the CHANGELOG blocks
v1.125.0 to v1.129.0 at the tag (line numbers below are `CHANGELOG.md` at v1.129.0), the API documents those blocks
link, the adoption brief's majors index (`docs/adoption-prompt.md`, *Do not hand-roll*) and the M3 hand-off
(Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/m3-handoff.md`). 01_DELTA.md 3g found no contract
blocker. Host line numbers are at this branch after the re-vendor commit `4bc2b82`.

## A. Reached the addon on the re-vendor alone (delivered, not offered)

- TooltipBlock minor 2 (`CHANGELOG.md:146`, LIB-IS-43): `LineFont` reads each font once per refill touch; this addon's
  tooltip block (`modules/Chrome.lua`, `TipBlock`) takes it with no change.
- The LKA-7 receiver rename across Core, Lifecycle, Bus, Schema, Skin, Widgets, DebugLog, Slash, Launcher, Options and
  Perf (`CHANGELOG.md:19`): colon calls land as before.
- LKA-25's secret-number readers (`CHANGELOG.md:187`) and the WidgetsHeader tint and Feed options of v1.125.0 to
  v1.128.0, which default to the old rendering.
- Kit revision 72 (`CHANGELOG.md:65`): the cheaper `M.__fire` and `Kit.flushNotes`, used by the #127 suite.

## B. Host change required (candidates)

| # | Surface | Evidence | Host files | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.TextRow(ctx, text, { gapBelow = true })` (OptionsWidgets 47, ISS-LK127) | `CHANGELOG.md:86`; `inputs/issue-LK-127.md` CharacterLedger row | `settings/Layout.lua`, `settings/Rows.lua`, `settings/BrokerPins.lua` | replaces three copied `AddSpacer(scroll, 4)` lines; 4 -> 8 px | **Mandated**: adopt |
| B2 | CL-9: drop the WidgetsHeader / OptionsSwitch minor guards (not a new surface; owner ruling after this re-vendor) | `plan-data/work/CharacterLedger.json` CL-9 | `modules/Chrome.lua`, `modules/Detached.lua`, `settings/Bars.lua`, `tests/test_hb_bands.lua` | removes guards and a hand-stubbed case | **Mandated**: adopt |
| B3 | `O.Section(..., { gapAbove = true })` | `CHANGELOG.md:86` | none listed | none | not applicable |
| B4 | `O.SkinNoticeArm` (LIB-PCS-25) | `CHANGELOG.md:107` | `core/SkinSetup.lua:180` | none: no `NOTICE_RETRY` here | not applicable |
| B5 | Slash `isPerfHeld`, `PerfHeldLine` (LIB-ABT-6) | `CHANGELOG.md:121` | `settings/Slash.lua:137` | would move refusals into the dispatcher; retires nothing | decline |
| B6 | Sim `panel.onShown` (LIB-ABT-13) | `CHANGELOG.md:127` | `modules/Simulator.lua:440` | none to retire | decline |
| B7 | Sim `panel.close = false` (LIB-RNG-3) | `CHANGELOG.md:134` | `modules/Simulator.lua:440` | none to retire; changes how the idle panel closes | decline |
| B8 | DebugLog `unchangedSuffix` (LIB-CM-17) | `CHANGELOG.md:140` | `core/DebugLogSetup.lua:89` | rewords every DebugChanged line | decline |
| B9 | `Skin.Escape` / `S.Escape` (LIB-TC-35) | `CHANGELOG.md:152` | `modules/Broker.lua:316` | replaces `B.Colored`; output bytes differ | decline |
| B10 | `Core.PixelStop`, Footer `pixelStopAt` (ISS-LK132) | `CHANGELOG.md:72` | `modules/Chrome.lua:721` | additive hardening; no Blizzard ancestor | decline |
| B11 | `place.width` (ISS-LK131) | `CHANGELOG.md:79` | none | none | not applicable |
| B12 | function `tooltip` / `desc` (ISS-LK133) | `CHANGELOG.md:94` | `settings/Bars.lua:71` | none: no live-state tooltip | decline |
| B13 | `lib.CreateMediaPicker` (LIB-LKST-17) | `CHANGELOG.md:101` | none | none | not applicable |
| B14 | IconBrowser `fileIdOnly`, `onPickerOpen` (LIB-ORB-17, LIB-QCS-15) | `CHANGELOG.md:113` | none | none | not applicable |
| B15 | Kit `M.__hooks()` / `M.__fireHooks` (LIB-DW-18) | `CHANGELOG.md:65` | `tests/test_smw_review.lua:176` | none to retire | decline |

## C. Whole-module candidates

| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (ISS-LK122) | `CHANGELOG.md:197` | decline: no export surface, none asked for |
| C2 | `LibKa0s-Recipes-1.0`, including `GatherNode` (v1.127.0) | `CHANGELOG.md:265` | decline: a different source and shape from `defaults/Gathering_Forever.lua`'s validated, ordered, localized list |

Not candidates: Verdict, Charts, Feed, Callout and ForeverDB moved but are not looked up here (01_DELTA.md 3e), and
nothing this addon consumes changed a contract.
