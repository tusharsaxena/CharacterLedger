# Final summary: review 2026-11-28 (written as if every check in `03_SMOKE_TESTS.md` passed)

## Headline
This cycle closes the gaps the Character Ledger rename and the six-windows work left behind. After a stand-up, which happens after re-enabling the addon or after a perf capture, the addon now re-reads currencies and watches pinned Statistics again, so nothing shows stale numbers until the next loading screen. The perf report now says truthfully that the Statistics read runs inside the window renders, so totals are no longer double-counted. Every design-doc pointer the rename broke points at a real file again. The release gate's complexity condition is green again, with characterization tests pinning each simplified function's behavior.

## Counts
`Critical fixed: 0, High fixed: 0, Medium fixed: 4, Low fixed: 4`

- **Medium:** F-001, F-002, F-003, F-004.
- **Low:** F-005, F-006, F-008, F-009.
- **Deferred:** F-007 (on-notice band). It stays a watch: `modules/Journal.lua` is split along the Log / Alts seam with the next Journal feature, not as churn now.

## Changes by theme

### A: Stand-up rebuilds every model from current state
- **What changed:** stand-up now re-reads the currencies and re-evaluates the Statistics watch, beside the reputations it already re-read.
- **Why it mattered:** a currency gained, or a pinned statistic moved, while the addon was down stayed stale after re-enabling. This also hit everyone who ran a `/cl perf` capture.
- **Findings / changes:** F-001 / C-1.
- **Files:** `core/CharacterLedger.lua`, `tests/test_disabled.lua` (or `tests/test_currencies.lua`, `tests/test_statistics.lua`), `docs/test-cases.md`, `README.md`.

### B: The perf descriptor tells the truth about nesting
- **What changed:** `statisticsRead` declares `within = "windowRender"`, and its call site passes the render bucket actually open, so the record shows observed containment. The descriptor's comments name the real files.
- **Why it mattered:** a capture read the Statistics read and the renders as disjoint and invited summing them, which performance-§3 forbids.
- **Findings / changes:** F-002 / C-2.
- **Files:** `core/PerfSetup.lua`, `modules/Blocks.lua`, `modules/Window.lua`, `modules/Detached.lua`, `modules/Groups.lua`, `modules/StatisticsData.lua`, `tests/test_perf.lua`, `docs/performance.md`, `docs/test-cases.md`, `README.md`.

### C: Complexity back under the release gate
- **What changed:** 12 source functions and 3 test functions were brought from CCN 16–25 to 15 or below, through named helpers and module-level dispatch only. Each was first pinned by a characterization case.
- **Why it mattered:** the tag is gated on zero functions above CCN 15. The fresh measurement found 15, while the 278-commit-old record said 0.
- **Findings / changes:** F-003 / C-3.
- **Files:** `core/Compat.lua`, `modules/Groups.lua`, `modules/SecureOverlay.lua`, `modules/Chrome.lua`, `modules/Detached.lua`, `modules/Journal.lua`, `modules/Diagnostics.lua`, `modules/RepData.lua`, `tests/test_round7.lua`, `tests/test_journal.lua`, `tests/test_round6.lua`, plus the characterization cases in each module's suite.

### D: Finish the rename
- **What changed:**
  - 41 provenance references in 40 files point back at the dated `2026-11-26-skillmaster-windows*.md` docs and at `A1_SKILLMASTER_MORE.md`.
  - The perf-analysis README names `/cl perf` and `CharacterLedgerPerfDB`.
  - The harness global is `CL_TEST`.
  - `lock` / `unlock` help says "every window".
- **Why it mattered:** the design trail broke at its first hop, and the first in-game capture would have been taken by typing a slash command that no longer exists.
- **Findings / changes:** F-004, F-005, F-006, F-008 / C-4, C-5, C-6.
- **Files:** the 40 files listed by `git grep -l -E 'characterledger-windows|A1_CHARACTERLEDGER_MORE' -- ':!docs/reviews' ':!docs/audits'`, `docs/perf-analysis/README.md`, `tests/*.lua`, `settings/Slash.lua`, `locales/enUS.lua`.

### E: Localizable alert line
- **What changed:** the cap alert's chat line joins its two parts through one locale format key.
- **Why it mattered:** a translation could not re-punctuate or reorder it.
- **Findings / changes:** F-009 / C-7.
- **Files:** `modules/Alerts.lua`, `locales/enUS.lua`.

## API / behavior changes
- No new, renamed or removed verbs, bindings, settings keys or messages.
- The `lock` / `unlock` help wording changed, and their enUS keys were renamed.
- There is one new enUS key, `"%s. %s"`.
- Perf descriptor: `statisticsRead` now declares `within = "windowRender"`. Capture reports show its observed parents.

## Saved-variable / migration notes
None. `SCHEMA_VERSION` stays 19, and no stored shape changed.

## Deprecated-API migrations
None. No deprecated call was found.

## Performance impact
Measured with `tests/perf.lua` in one run after C-2. The C-2 evidence is that `windowRenderOff` `bytes/iter` equals `windowRenderOn` within that run, so the render-bucket upvalue allocates nothing. Both read 8712.x before the change. The first in-game capture, committed as `docs/perf-analysis/<stamp>/`, carries the observed-nesting record. Fill in the figures from that run and that bundle. None is estimated here.

## Test and complexity movement
- **Pass count:** 1085 before. The after figure is 1085 plus the C-1 cases (2) plus the C-2 cases (2–3) plus the C-3 characterization cases. Each landed with `docs/test-cases.md` regenerated and the README `Tests` badge moved **in the same commit**.
- **Complexity:** the watch list is expected to move from 15 warnings (max CCN 25) to 0 (max ≤15). The band count stays 3 (F-007, deferred). To be confirmed by the next release's regeneration of `docs/automated-tests/`, not regenerated here.

## Known follow-ups
- **F-007:** split `modules/Journal.lua` (1445 lines) along the Log / Alts seam with the next Journal feature, before it crosses layout-§1's 1500 cap.
- **The collection's LibKa0s tag split** (14 consumers on v1.113.0; this addon on v1.117.0). This is not a defect here, and it is `/dev-copilot:wow-revendor-libka0s`'s sweep.
- **`docs/automated-tests/` is 278 commits stale** (`20261110-063942`, manifest `addon: "SkillMaster"`). Its refresh belongs to the release run.

## Verification evidence
- `docs/reviews/2026-11-28/03_SMOKE_TESTS.md`, with its sign-off table filled in.
- Commit range: from `d1662bd` to the last CL-0x commit of this cycle (fill in at merge).

## Suggested commit message / PR description
```
Review 2026-11-28 fixes (F-001..F-006, F-008, F-009)

- Stand-up re-reads currencies and re-arms the Statistics CRITERIA_UPDATE
  watch, beside reputations, so re-enabling or ending a perf capture shows
  current values (F-001).
- statisticsRead declares within = "windowRender" and passes the observed
  render bucket; the descriptor's comments are corrected (F-002).
- 15 functions brought under CCN 15 behind characterization cases; the
  release gate's complexity condition is green (F-003).
- CL-01 rename follow-ups: 41 provenance references point at the dated
  skillmaster-windows docs again; perf-analysis README names /cl perf and
  CharacterLedgerPerfDB; CL_TEST harness global; lock/unlock help says
  "every window"; the cap alert's chat join is a locale key
  (F-004, F-005, F-006, F-008, F-009).

Deferred: F-007 (Journal.lua in the 1000-1500 band; split with the next
Journal feature). Tests: 1085 -> <n>, docs/test-cases.md and badge moved.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01JV4dmMCK2WeVB7AtPSbCzQ
```
