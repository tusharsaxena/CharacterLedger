# Proposed changes: review 2026-11-28

**Standard resolved:** Ka0s WoW Addon Standard **v2.122.0 (2026-11-28)**, fetched over the network from `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master`. The sibling checkout `../WowAddonStandards` was not used: its HEAD `b83f039` does not equal `origin/master` `1647801`. Every change below was checked against it.

Scope and findings: `01_FINDINGS.md` (F-001 to F-009). There is no `[upstream]` finding. Vendor sync against LibKa0s v1.117.0 is clean, so **no change targets `libs/` or `tests/_kit/`**.

## HLD

### Theme A: Stand-up rebuilds every model from current state (F-001)
`NS.StandUp` is the one rebuild path behind both holds (`disabled`, `perf`). It should re-read **every** data model that listens on a tracked bus target, and re-evaluate the one conditional registration, `StatisticsData`'s `CRITERIA_UPDATE` watch. Today RepData has that treatment alone, so the asymmetry is the defect.

- **Chosen:** add `NS.CurrencyData:Request(true)` and `NS.StatisticsData:Watch()` beside the existing `NS.RepData:Request(false)`. This is the slash-commands-§7 / performance-§6 rule: "MUST restore from **current state** on resume".
- **Rejected: stop `SD:Watch` from unregistering while stood down.** `SD:Watch` would then hold the registration through the stand-down and let the Bus replay it. That keeps a registration alive on the disable edge, which slash-commands-§7 forbids: every registration must genuinely go down. It also makes the watch's correctness depend on message order inside `NS.StandDown`.
- **Rejected: a parallel "re-arm" routine in `StatisticsData`** called from the latch. That is a second stand-up path, the anti-pattern #85 family. The one `NS.StandUp` is the seam.
- **Trade-off:** `CD:Request(true)` is one debounced full read (0.2 s) on stand-up, through `SharedList`, which already refuses in combat or while the Currency tab shows. On a perf-capture resume that read lands after the measured arm, so it does not distort the capture.

### Theme B: The perf descriptor tells the truth about nesting (F-002)
Per performance-§3: **declare** the parent with `within`, **pass the observed parent at the call site** (`Perf.Note(key, ms, parentKey)`, which the vendored Perf supports, `libs/LibKa0s/Perf.lua:689`), and never fix it by deleting the claim.

- **Chosen:** declare `{ key = "statisticsRead", within = "windowRender" }`, the dominant parent. At `SD:Open`'s note, pass the bucket actually open. The record then reports *observed inside windowRender*, *inside detachedRender*, or *at top level* (Refresh, Use). The library already renders a mixed parent as "observed inside more than one parent" or "inside X and at top level" (`libs/LibKa0s/Perf.lua:282-289`).
- **Mechanism:** a file-local `renderBucket` string upvalue in `modules/Blocks.lua`, set by the three render brackets around their body (nil otherwise) and read at `SD:Open`'s `Perf.Note`. It is a plain string assignment, which allocates nothing while capture is off, so it honors the bracket idiom (performance-§2).
- **Rejected: move the Statistics read out of the render** (pre-read before the bracket opens). That changes behavior: the lazy, fold-driven read is the design (SMW-10). It would be a behavior change smuggled in as a perf fix.
- **Rejected: delete `statisticsRead`.** It is a real hot path (the 1 s `CRITERIA_UPDATE` refresh), and a bucket that disappears from the record is worse than one that is mislabeled.
- Also correct the two stale descriptor comments (`core/PerfSetup.lua:32`, `:39`).

### Theme C: Complexity back under the release gate (F-003, F-007)
The fix is a refactor in one of performance-§11's permitted shapes only, each pinned by a characterization case first. The goal is the gate, not the number.

- **Defaulting-dense functions** (`Compat.TradeSkillLink`, `SO.MouseFoci`, `C.TooltipFontSize`, `C.SetIcon`, `Diagnostics groups`, `RepData lines`): extract **named file-local helpers** for the guard and the fallback (shape 2). One example is `local function spellBookApi()`, which returns `SB` only when all four members are functions.
- **`M.Merge` / `M.Normalize`** (`modules/Groups.lua`): split on their natural seams. These are `resolveTarget`, `insertColumns(side, …)` and `normalizeGroup(g, seen, valid)`, each a named helper. There is no dispatch table inside the function.
- **`postClick`** (`modules/SecureOverlay.lua`): a module-level `POST = { char = …, spell = … }` dispatch (shape 1), built once at file scope.
- **`D.Refresh`, `bindCell`, `G.Render`**: extract the per-id show/hide decision and the per-column cell binder as named helpers.
- **The three test functions** (`tests/test_round7.lua:576`, `tests/test_journal.lua:108`, `tests/test_round6.lua:250`): extract assertion helpers. Never weaken an assertion.
- **Rejected:** a commit-time complexity gate (performance-§10: the report never gates commits), any `-- lizard: ignore`-style suppression, and helpers named `part2` / `rest` (anti-pattern #52).
- **F-007:** no split now. `Journal.lua` (1445) gets a recorded watch. When the next Journal feature lands, split `modules/JournalAlts.lua` out along the Log / Alts tab seam, as `JournalFilters.lua` already was. Note this in the release's regeneration.

### Theme D: Finish the rename (F-004, F-005, F-006, F-008)
- **F-004:** point the 41 references back at the files that exist (`2026-11-26-skillmaster-windows*.md`, `A1_SKILLMASTER_MORE.md`). **Rejected: renaming the spec and plan files instead.** The CL-01 commit message rules "Dated bundles keep the old name". Ka0sAddonsCommonTasks' `A1_SKILLMASTER_MORE.md` is another repo's file. A rename would also break every external link to those dated docs.
- **F-005:** `docs/perf-analysis/README.md` is the store's standing README, not a frozen bundle, so it is editable (performance-§8 freezes the dated bundles only). Change it to `/cl perf` and `CharacterLedgerPerfDB`.
- **F-006:** `_G.SKM_TEST` becomes `_G.CL_TEST`. This is mechanical, across `tests/run.lua` and 88 suites. It is optional and the lowest priority, since it touches 89 files for a name.
- **F-008:** reword the two help strings in `settings/Slash.lua` and their `locales/enUS.lua` keys. The locale suite's dead-key and routed-literal checks hold the pair together.

### Theme E: Localizable alert line (F-009)
Route the join through one locale key, `L["%s. %s"]`, so a translator can reorder it. `test_locale`'s "every routed literal has an enUS entry" check then covers it.

## Upstream change-set
None. No finding sits under `libs/` or `tests/_kit/`, and vendor sync with LibKa0s v1.117.0 is clean.

## LLD

### C-1: `NS.StandUp` re-reads currencies and re-evaluates the Statistics watch (F-001)
- **File:** `core/CharacterLedger.lua`, `NS.StandUp` (`:115-127`).
- **Before (`:123`):**
  ```lua
  if NS.RepData then NS.RepData:Request(false) end   -- SMW-08: by id, or the first full read
  ```
- **After:**
  ```lua
  if NS.RepData then NS.RepData:Request(false) end   -- SMW-08: by id, or the first full read
  -- SMW-09: an amount moved while down was never heard (its events were down); read every currency again.
  if NS.CurrencyData then NS.CurrencyData:Request(true) end
  -- SMW-10: a window hidden by the stand-down unregistered CRITERIA_UPDATE (the latch read down), and the Bus
  -- replays only what is still recorded: ask again who shows the Statistics, or holds a pin, now.
  if NS.StatisticsData then NS.StatisticsData:Watch() end
  ```
- **Tests to add** (`tests/test_disabled.lua`, or `tests/test_currencies.lua` and `tests/test_statistics.lua`):
  1. "stand-up re-reads the currencies": bring up, build the model, disable, change a mocked currency quantity, enable, flush timers, and assert the model's quantity is the new one. `-- red under: drop the CurrencyData:Request line from NS.StandUp.`
  2. "stand-up re-arms CRITERIA_UPDATE for a pinned statistic": pin a statistic, show the Statistics window, disable, enable, and assert a `CRITERIA_UPDATE` registration on `SD.watch` is in the mock's registration set by name. `-- red under: drop the StatisticsData:Watch line.`
- **Count movement:** +2 cases, so 1085 becomes **1087**. `docs/test-cases.md` (regenerated by `lua tests/run.lua --list`) and the README `Tests` badge move **in the same commit**.
- **Risk:** low. Both calls are idempotent and refuse while still down (both read `NS.IsStoodDown()`). `CD:Request(true)` is debounced.

### C-2: Declare and observe `statisticsRead`'s nesting (F-002)
- **Files:** `core/PerfSetup.lua` (descriptor and comments), `modules/Blocks.lua` (the render-bucket upvalue and its accessor), `modules/Window.lua:741/765`, `modules/Detached.lua:503/527`, `modules/Groups.lua:807/841` (set and clear it), `modules/StatisticsData.lua:307` (pass it).
- **Sketch:**
  ```lua
  -- core/PerfSetup.lua
  { key = "windowRender" },   -- modules/Window.lua W.Render, one pass over a family window's body
  ...
  { key = "statisticsRead", within = "windowRender" }, -- SD:Use / :Open / :Refresh; Open runs inside a
                                                       -- render (window, detached, merged), the others at top level
  -- (replace ":39"'s "no bucket runs inside another" with the true sentence)

  -- modules/Blocks.lua (file scope)
  local renderBucket          -- the render bucket open now ("windowRender" | "detachedRender"), else nil
  function B.SetRenderBucket(key) renderBucket = key end
  function B.RenderBucket() return renderBucket end

  -- modules/Window.lua W.Render
  local t0 = Perf.on and debugprofilestop()
  if t0 then NS.Blocks.SetRenderBucket("windowRender") end
  ...
  if t0 then NS.Blocks.SetRenderBucket(nil) Perf.Note("windowRender", debugprofilestop() - t0) end

  -- modules/StatisticsData.lua SD:Open
  if t0 then Perf.Note("statisticsRead", debugprofilestop() - t0, NS.Blocks.RenderBucket() or false) end
  ```
- **Check before landing:** confirm the vendored Perf minor 16's third-argument contract. The value for "observed at top level" is `false` vs `nil`, per `libs/LibKa0s/Perf.lua:273-289` and `docs/api/Perf` in LibKa0s. Pass exactly what it documents.
- **Every exit clears the bucket.** `W.Render` has one return before the bracket (`if not frame then return end`) and none after it opens, so this holds. Re-check each of the three render bodies when editing, because an early return left in place would leave a stale parent behind (performance-§3: "closed on every exit").
- **Tests:** extend `tests/test_perf.lua`. With capture on, render a window holding a Statistics block and assert the recorded `statisticsRead` carries observed parent `windowRender`. Do the same for a detached block and `detachedRender`, and assert `SD:Refresh` from a timer records top level. Each case gets a `-- red under:` line naming the dropped parent argument. Count +2 or +3; badge and inventory move in the same commit.
- **Perf evidence:** re-run `tests/perf.lua`. `windowRenderOff` must not move in `bytes/iter` beyond run noise, compared within one run against `windowRenderOn`. Today they are 8712.4 and 8712.7.

### C-3: Characterize, then simplify, the 15 warned functions (F-003)
- **Per function:** first commit a characterization case that pins its current outputs over the inputs its branches separate, or cite the existing case. Then refactor in one of performance-§11's shapes (Theme C). Re-run the sighted complexity suite in scratch to confirm it is under 15.
- **Order:** the source functions first, highest CCN first (`Compat.TradeSkillLink` 25, `M.Merge` 21, `SO.MouseFoci` 21, …). Tests last.
- **Risk:** medium. `postClick` and `SO.MouseFoci` sit on the secure overlay. Its behavior is covered by the overlay suites (`tests/test_round8.lua` and others), and `03_SMOKE_TESTS.md` carries an in-client crafting-click check.
- **Expected movement:** CCN warnings 15 → 0 and max CCN 25 → ≤15. This is to be **confirmed by the next release's regeneration** of `docs/automated-tests/` (`/dev-copilot:bump-version`), not regenerated here.

### C-4: Point the provenance references at real files (F-004)
- **Edit:** in the 40 files that `git grep -l -E 'characterledger-windows|A1_CHARACTERLEDGER_MORE' -- ':!docs/reviews' ':!docs/audits'` lists:
  - `2026-11-26-characterledger-windows-design.md` becomes `2026-11-26-skillmaster-windows-design.md`
  - `2026-11-26-characterledger-windows-recon.md` becomes `2026-11-26-skillmaster-windows-recon.md`
  - `2026-11-26-characterledger-windows.md` becomes `2026-11-26-skillmaster-windows.md`
  - `A1_CHARACTERLEDGER_MORE.md` becomes `A1_SKILLMASTER_MORE.md`
- **Do not touch** `docs/reviews/`, `docs/audits/`, `docs/revendor/` or `docs/automated-tests/`. They are frozen dated records.
- **Verification:** after the edit, the same `git grep` prints nothing, and the missing-path census in `01` (F-004) re-run prints none of these four names.
- **Risk:** none at runtime. These are comments and docs only, and luacheck and the suite are unaffected.

### C-5: Rename leftovers (F-005, F-006)
- **`docs/perf-analysis/README.md`:** in `:1`, `:6`, `:7` and `:16`, Skill Master becomes Character Ledger, `/sm` becomes `/cl`, and `SkillMasterPerfDB` becomes `CharacterLedgerPerfDB`.
- **`SKM_TEST` → `CL_TEST`** across `tests/` (optional; mechanical `sed` over the 89 files). There is no count movement.

### C-6: Help text for `lock` / `unlock` (F-008)
- **`settings/Slash.lua:51-52`:** `L["Lock the window in place"]` becomes `L["Lock every window in place"]`, and `L["Unlock the window so it can be dragged"]` becomes `L["Unlock every window so it can be dragged"]`. Rename the keys in `locales/enUS.lua`. The locale stubs carry no translation of them yet. Check this with `grep` before editing.
- **Check:** any test that asserts the help line text (`tests/test_slash.lua`) moves in the same commit.

### C-7: Routed alert line (F-009)
- **`modules/Alerts.lua:171`:** `NS.Print(("%s. %s"):format(p.title, p.detail))` becomes `NS.Print(L["%s. %s"]:format(p.title, p.detail))`, with `L["%s. %s"] = true` (or the file's string form) in `locales/enUS.lua`.

## Standards conformance (per change)

| Change | Conforms | Rule that shaped it |
|---|---|---|
| C-1 | yes | slash-commands-§7, *the disabled state is total* (registration really goes down; stand-up rebuilds); performance-§6 (restore from current state; one latch, no second stand-up path) |
| C-2 | yes | performance-§3 (declare `within`, pass the observed parent, never delete the claim); performance-§2 (nothing allocated in a bracket while capture is off) |
| C-3 | yes | performance-§11 (permitted refactor shapes, characterization first); performance-§10 (no commit gate); anti-pattern #52 |
| C-4 | yes | the CL-01 owner ruling "Dated bundles keep the old name" (commit `1fe01ec`); no frozen bundle edited |
| C-5 | yes | performance-§8 freezes the dated `docs/perf-analysis/<stamp>/` bundles, not the store's README |
| C-6, C-7 | yes | localization (every user-facing string through `NS.L`, format strings over fragments) |

No change introduces a new deviation, and none needs a row in `docs/ARCHITECTURE.md` › *Documented deviations*.
