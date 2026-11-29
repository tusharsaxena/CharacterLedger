# Audit + review remediation (2026-11-28) — spec, plan and status ledger

**Branch:** `chore/2026-11-28-audit-review` (push after each milestone; merge to `master` only on the owner's go-ahead, then delete every branch/stash/worktree this run created).
**Inputs:** `docs/audits/2026-11-28/` (SM-xx, standard v2.122.0) and `docs/reviews/2026-11-28/` (F-xxx / C-x).
**Resume rule:** the ledger below is the checkpoint. A row is `done` only when its commit exists on the branch and the green gate passed at that commit. On resume, `git log --oneline master..` and this table say where to pick up; start at the first row not `done`.

**Green gate (every commit):** `KA0S_KIT_CLIENT=forever lua tests/run.lua` · `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0) · `python3 -m pytest -q -p no:cacheprovider tools/seeds`. A commit that adds or removes test cases regenerates `docs/test-cases.md` (`--list`) and the README Tests badge in the same commit.

## Owner decisions (2026-11-28)

| # | Question | Ruling |
|---|---|---|
| D1 | Re-vendor LibKa0s if behind | Yes: v1.117.0 -> v1.120.0 via `/dev-copilot:wow-revendor-libka0s`; declined candidates filed as issues |
| D2 | Fix vs. deviation | Fix by default; any proposed deviation batched into one question after the spec |
| D3 | Upstream issues | File directly (state:untriaged + severity) and list them in the final report |
| D4 | Hand-off | Push branch + open PR; merge `--no-ff` after go-ahead |
| D5 | SM-11 version mismatch | README Version History row 1.0.0 -> **0.1.0** (TOC stays 0.1.0, no bump) |
| D6 | SM-07 screenshots | Defer: file a CharacterLedger issue for the owner to capture them |

## Decisions taken by the run (recorded for review)

- **F-004 / SM-13a:** point the broken references back at the files that exist (`…-skillmaster-windows-*.md`, `A1_SKILLMASTER_MORE.md`); do not rename dated docs (CL-01 ruled "dated bundles keep the old name").
- **SM-08:** v1 plan filenames stay as history.
- **SM-19:** no import of `SkillMasterDB` — the owner already waived migration in CL-01.
- **F-006:** do the `SKM_TEST` -> `CL_TEST` rename (finishes the rename; mechanical).
- **F-007:** no split now; record the `Journal.lua` watch (split `JournalAlts.lua` along the tab seam when the next Journal feature lands).
- **F-003 / SM-10:** refactor all 15 functions to CCN <= 15 in performance-§11 shapes, each behind a characterization case green before the refactor. No suppressions.
- In-client checks the reviews call "checkpoints" do not block the run; they are added to `docs/smoke-tests.md` as pending owner checks.

## Spec (what "done" means per item)

| ID | Source | Item | Done when |
|---|---|---|---|
| V1 | D1 | Re-vendor LibKa0s v1.120.0 | `libs/LibKa0s` + `tests/_kit` = tag; CLAUDE.md provenance + icons line rolled; `docs/revendor/2026-11-28-v1.120.0/` bundle; accepted candidates landed, declined filed |
| V2 | SM-13 | Re-vendor standards references | `/dev-copilot:wow-revendor-standards`: forever-quirks vendored block byte-equal to upstream; X-Standard / badge / CLAUDE.md at current standard |
| R1 | F-004, SM-13a | Broken provenance references | `git grep -nE 'characterledger-windows\|A1_CHARACTERLEDGER_MORE' -- ':!docs/reviews' ':!docs/audits'` empty |
| R2 | F-005, SM-13b | Leftover Skill Master names in standing READMEs | `docs/automated-tests/README.md`, `docs/perf-analysis/README.md` say Character Ledger, `/cl`, `CharacterLedgerPerfDB` |
| R3 | F-006 | `SKM_TEST` -> `CL_TEST` | `git grep SKM_TEST` empty outside frozen bundles |
| R4 | F-008, F-009 | Help text / localized alert template | lock/unlock help says all windows; `"%s. %s"` routed through `L[...]`; locale suite green |
| R5 | SM-11 (D5) | README version row | Version History row reads 0.1.0 |
| H1 | SM-16 | Register table renders | no blank line inside `## Documented deviations` |
| H2 | SM-17 | Register hygiene | `options-ui-§16` row retired + comment re-cited to skinning-§9; LibKa0s HeaderButtons issue filed and cited; Rule cells in `filename-§N` form |
| H3 | SM-14 | Hub Settings Schema | spilled to `docs/schema.md`; `profile.window.point` gone; `Window.lua` comment re-pointed |
| H4 | SM-15 | Hub size | Module Map prose -> `module-map.md`; Tooltip placement / Trainer provenance moved to Tier 3 doc(s); hub ~400 lines |
| H5 | SM-04 | Rotted path:line citations | replaced with symbols; "Thirteen messages" dated/rephrased |
| C1 | F-001 | StandUp re-reads currencies + re-arms Statistics watch | two new falsifiable cases green; `-- red under:` shown |
| C2 | SM-02 | Disabled test presses every binding | step 8 covers all 7 bindings, falsifiable |
| P1 | F-002 | `statisticsRead` nesting declared and observed | `within = "windowRender"`, observed parent passed at the note; test pins parents; descriptor comments fixed |
| P2 | SM-06 | Rep/currency reads perf-bracketed | `repRead` / `currencyRead` buckets, Shape A brackets, pinned in `tests/test_perf.lua` |
| X1 | F-003, SM-10 | Complexity under the gate | complexity suite: 0 warnings, 0 blind/crashed |
| X2 | SM-10 | Fresh automated-tests record | new `docs/automated-tests/<stamp>/` bundle + RESULTS.md row + ANALYSIS.md |
| S1 | all | Smoke checks | new pending owner checks in `docs/smoke-tests.md` for C1, P1, X1 (overlay, combat, merges) |
| U1 | SM-18 | Upstream: ADDONS.md row still Skill Master | issue on WowAddonStandards |
| U2 | audit U4 | Upstream: vendored-block integrity check | issue on dev-copilot (revendor-standards / kit stamp-vs-content diff) |
| U3 | SM-17b | Upstream: HeaderButtons host extras / badge state | issue on LibKa0s |
| U4 | D6 | Screenshots | issue on CharacterLedger |
| Z1 | — | Doc sync + PR | `/dev-copilot:sync-docs`-level consistency; branch pushed; PR open |

## Execution order and status ledger

| Step | Items | Status | Commit(s) |
|---|---|---|---|
| 0 | Audit + review bundles | done | e214fdd |
| 1 | Spec/plan (this file) | done | 42310f8 |
| 2 | U1–U4 upstream/owner issues | done | WowAddonStandards#22, dev-copilot#2, LibKa0s#114, CharacterLedger#13 |
| 3 | V1 LibKa0s re-vendor | done | 6bdd800, 53c7006, 081a1ca (declines #14 #15 #16) |
| 4 | V2 standards re-vendor | done | 201f507 |
| 5 | R1–R5 rename completion + text | done | de2f795, 611d317, e169baf; follow-up 55146ab, #17 |
| 6 | H1–H5 hub + register | done | 9ef9af0 |
| 7 | C1, C2 correctness + disabled test | done | 57aab93, 2bd8657, 981fe9e |
| 8 | P1, P2 perf truth | done | 7b47aa8, ef39ccc, 93ee3be |
| 9 | X1 complexity refactors | done | AR-09 commits 01d83cc..(T4.1-T4.8); complexity 0 warnings |
| 10 | S1 smoke checks, X2 automated-tests bundle | done | SM-AR-1..10; docs/automated-tests/20261129-030054/ |
| 11 | Z1 doc sync, push, PR | done | e835420, c4c7e1c..45af62c (critic gaps), lock-tip follow-up; PR opened |
| 12 | Merge on go-ahead + cleanup | done | 01469fb (PR #18); branch deleted local + origin; smoke SM-AR-1..10 PASS (owner, 2026-11-29) |

Milestone pushes: after steps 4, 6, 8, 10, 11.
