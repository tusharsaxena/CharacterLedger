# Open issues run (2026-11-29): #17, #4, #1 — spec, plan and status ledger

**Branch:** `feat/2026-11-29-open-issues`. Push after each milestone; open a PR; merge to `master` (`--no-ff`) only on the owner's go-ahead, then delete every branch/stash/worktree this run created.
**Resume rule:** a ledger row is `done` only when its commits are on the branch and the green gate passed at them. On resume, read `git log --oneline master..` against this table and start at the first row not `done`.
**Green gate (every commit):** `KA0S_KIT_CLIENT=forever lua tests/run.lua` · `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0) · `python3 -m pytest -q -p no:cacheprovider tools/seeds`. A commit that changes the case inventory regenerates `docs/test-cases.md` (`--list`) and the README Tests badge in the same commit.

## Scope and owner decisions (2026-11-29)

| Issue | Ruling |
|---|---|
| #14, #15, #16 | Close as not planned (match #5). **Done** before this plan. |
| #12 | Out of scope; leave open. Findings posted as an issue comment. |
| #13 | Out of scope; leave open (owner captures screenshots later). |
| #17 | Rename leftover `skm*` internal fields/prefixes to `cl*`. Mechanical, no behavior change. |
| #4 item 1 | Trainer-popup rank text colored by tier **reusing `bars.tierColors`** (no new settings). |
| #4 item 2 | Book/quest sources gain **price and level/skill requirement**, derived through the **seed pipeline** (`docs/validate-seeds.md`, rulings as data, `verified` flags). Close #4 when both items land. |
| #1 | Per-surface looks. **Five surfaces:** main window, detached (merged windows follow detached), row tooltip, broker tooltip, Journal Alts mini bars. Each non-main surface gets a **"Same as main window"** switch (default on) and can override **Bar** (fill direction, texture, background, border), **Colors** (palette, mode), **Text** (row display, template/preset, anchor, font) and **Marks + Icons**. Layout: **Bars page, a tab per surface**; tab 1 = main (today's Bars page); each other tab = its switch on top, its rows below (disabled while the switch is on), and that surface's existing bar-height row moves into its tab. |

## Spec (done when)

| ID | Item | Done when |
|---|---|---|
| I17 | `skm*` rename | `git grep -nE 'skm[A-Z]\|__skm' -- core modules settings tests ':!tests/_kit'` empty; no behavior change; #17 closed by the PR |
| I4a | Rank colors | Trainer-popup rank headings/text colored per tier from `bars.tierColors` (live on a setting/skin change); falsifiable test; smoke check |
| I4b | Source price/requirement | Data carries price + requirement per book/quest source with provenance + verified flag via the seed pipeline; popup renders them; tests; seed tests green |
| I1-D | #1 design | `docs/superpowers/specs/2026-11-29-surface-looks-design.md`: schema paths (new paths only; no existing path moves unless a migration step is written), resolution order (surface override -> main), the Bars-page tab layout, per-surface consumers, test plan; standards check (options-ui, schema/savedvariables, skinning) with any deviation flagged for the owner **before** implementation |
| I1-S | #1 schema + resolver | New rows + defaults + one resolver every consumer reads through; migration if any path moves; schema tests |
| I1-U | #1 settings UI | Bars page tabs per surface, switches, disabled-while-same, bar-height rows moved into their tabs; options tests |
| I1-C | #1 consumers | Each of the five surfaces renders from the resolver; per-surface render tests (override on/off) |
| Z | Docs, smoke, review, PR | schema.md / settings-panel.md / ARCHITECTURE / smoke-tests / test-cases synced; independent review; branch pushed; PR open |

## Status ledger

| Step | Items | Status | Commit(s) |
|---|---|---|---|
| 0 | Close #14 #15 #16; #12 comment | done | (GitHub only) |
| 1 | Plan (this file) | done | 833e537 |
| 2 | I17 rename | done | e42624e |
| 3 | I4a rank colors | done | 848511b (with I4b) |
| 4 | I4b source price/requirement | done | 848511b |
| 5 | I1-D design (+ owner check if a deviation) | done | cf1df04 (upstream: WowAddonStandards#29, LibKa0s#125) |
| 6 | #1 S1 perf baseline | done | 9c01910 |
| 6b | #1 S2 defaults + migration 20 | done | be21047 |
| 6c | #1 S3 resolver NS.Look | done | 72675ab |
| 7 | #1 S4 Rows/Blocks/Tree/CurrencyData | done | be9adbc |
| 7b | #1 S5 surface consumers | done | f6c0189 |
| 7c | #1 S6 LDB close seam | done | 2e38edd |
| 8 | #1 S7a Main window tab | done | 5042cc6 |
| 8b | #1 S7b four surface tabs | done | 89d2739, 6bcaaca, c43e5e2 |
| 8c | #1 S7c Copy settings from | done | bf513a6 |
| 8d | #1 S8 smoke + docs | done | 13b41b0 + follow-up |
| 9 | Z docs, smoke, review, push, PR | done | review fixes + PR opened |
| 10 | Merge on go-ahead + cleanup | done | PR #19 merged; smoke SM-LOOK-1..14, SM-TPROBE-15/16 PASS (owner, 2026-11-30) |

Milestone pushes: after steps 4, 8, 9.
