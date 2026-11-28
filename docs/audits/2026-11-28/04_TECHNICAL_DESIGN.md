# 04 — Technical design: Ka0s Character Ledger

Remediation for the 14 roots and 2 dependents in `02_DEVIATIONS.md`. Almost every change is to docs or tests. Only SM-06 (two brackets) and the optional SM-19 import touch shipped Lua. No change below alters a stored value, a slash verb's output or a frame.

## 1. Restore the vendored Forever catalog (SM-13)

- **Change.** Run `/dev-copilot:wow-revendor-standards` for `docs/forever-quirks.md`. It replaces everything between `BEGIN VENDORED` and `END VENDORED` with the catalog at the standard's current version. The catalog content is unchanged from `v2.117.0` to `v2.122.0` (0 diff lines), so the only bytes that move are the nine the rename rewrote, plus the stamp if the command restamps to v2.122.0.
- **Do not hand-revert.** A hand-revert produces a block nothing can tell from a local edit. The command is the one sanctioned writer of the markers.
- **The addon's own section** (`:195` onward) keeps the new name. It is this repo's text, and SM-13a's two link fixes in it (`:295`, `:324`) belong in the same commit.
- **Risk.** None at runtime. The block quotes historical evidence under the old name, and that is correct. The block is the collection's catalog, not this addon's prose.
- **Follow-up (optional, upstream).** A rename sweep is exactly the change that crosses vendored markers. A kit check that a vendored block matches its stamp would have caught this, and so would a note in the rename procedure. Suggest it to WowAddonStandards / LibKa0s as an open-evolutions item. It is not this repo's to build (#47).

## 2. Finish the rename (SM-13a, SM-13b)

- Point the four links at the files that exist:
  - `docs/ARCHITECTURE.md:11` and `docs/smoke-tests.md:1086` → `docs/superpowers/specs/2026-11-26-skillmaster-windows-design.md`
  - `docs/forever-quirks.md:295` → the same design spec
  - `docs/forever-quirks.md:324` → `…-skillmaster-windows-recon.md`
- The superpowers files are frozen history (documentation-§3 *shape* rule: "Files already in the store are history and are **not** renamed"), so the links move and the files stay.
- Retitle `docs/automated-tests/README.md:1` and `docs/perf-analysis/README.md:1` to *Ka0s Character Ledger*. In `docs/perf-analysis/README.md:7`, name `CharacterLedgerPerfDB`.
- Verify with the two greps in `03_EVIDENCE.md` E-SYNC. Both must print nothing.

## 3. The hub: one home for the names, and the shape (SM-14, SM-15, SM-04)

- **SM-14.** Cut `## Settings Schema` (`docs/ARCHITECTURE.md:136-300`) to a summary: one schema, one seam, where profile and global rows live, "No structural registry exists", and the link to `schema.md`. Move anything in the 165 lines that `schema.md` lacks into `schema.md` *before* the cut: the main-window resize-grip paragraph, the waypoint-arrow paragraph and the skin-companion paragraphs. Delete the stale `profile.window.point` / `modules/MainWindow.lua` paragraph outright. `docs/schema.md:250` already names the replacement, `profile.windows.<family>.point`, owned by `modules/Window.lua`. Then the comment at `modules/Window.lua:201` ("this module is its one writer (docs/ARCHITECTURE.md)") should point at `docs/schema.md`. That is a comment-only edit in a shipped file, so do it in the same commit.
- **SM-15.** Spill Module Map's prose (window chrome, title-bar marks, footers, `:73-117`) into `module-map.md`. Keep `### Per-client features` in the hub, because clients-§4 wants it there. Move `## Tooltip placement` (`:421-496`) to `settings-panel.md`, or to a Tier 3 `tooltip-placement.md` registered in the map's Addon-specific table. Move `### Trainer data provenance` beside `validate-seeds.md`, or give it its own Tier 3 row, and update the map's in-page anchor at `:555`. The target is a hub near 400 lines, every mandated section near 60.
- **SM-04.** While the paragraphs move, replace the five `path:line` cites with symbols: `NS.Detached.BandMarks` in the two register rows, and "the Background group's `omit`" in `settings-panel.md`. Date or rephrase "Thirteen messages".
- **Order.** SM-14 first (it is the MUST), then SM-15's moves, then SM-04's citation rewrite on the moved text. Re-run the map coverage check afterward. A new Tier 3 file is an orphan until it has its row.

## 4. The register (SM-16, SM-17)

- **SM-16.** Delete the blank lines at `docs/ARCHITECTURE.md:565` and `:575`. Check the rendered table on GitHub: it should show eleven rows under one header.
- **SM-17 (a).** Retire the `options-ui-§16` row. Retiring a row whose cited rule changed is a doc change, not a re-decision (audit-review-history). Update the comment at `defaults/Profile.lua:171-174` so it cites the skinning-§9 owner override (round 2, FB-19) rather than "a documented deviation from options-ui-§16 (docs/ARCHITECTURE.md)". The value does not change. The hub paragraph that calls this "the owner's FB-19 override in Documented deviations" becomes "the owner's FB-19 override (skinning-§9)".
- **SM-17 (b).** File the LibKa0s issue the row promises: `W.HeaderButtons` adopting host-built extras, or carrying a badge state. Replace "Not yet filed …" with its number.
- **SM-17 (c).** Rewrite the Rule cells: `skinning-§1` for the `S.Tooltip` row (the facade adoption rule, or `skinning-§9` if the owner reads it as a surface-coverage question), and `library-stack-§7` for `Core.ClassColor`. Keep the parenthetical topic in *What differs*.

## 5. Tests (SM-02)

- In both step-8 loops (`tests/test_disabled.lua:264`, `:277`), extend the button list with every `NS.MainWindow.__familyButtons` value in `NS.FAMILY_ORDER` order, so seven presses are asserted while disabled and seven under the `perf` hold alone. For each family button, the assertions are: no family window shown, `Windows.AnyShown()` false, one line, and that line the disabled line (or, under the `perf` hold, the capture line).
- **Falsification.** Add `-- red under: a family binding whose handler skips the stand-down check (Windows.Toggle called without NS.Lifecycle:IsDown())`. Confirm it by temporarily removing the check in a scratch copy. Never commit the mutation.
- Regenerate `docs/test-cases.md` and the README badge through the kit's inventory writer. The case count does not change (the assertions join existing cases), but the inventory text may.

## 6. Perf coverage (SM-06)

- Declare `{ key = "repRead" }` and `{ key = "currencyRead" }` after `statisticsRead` in `core/PerfSetup.lua:31-38`. Bracket the body of `readNow` in `modules/RepData.lua:209` and `modules/CurrencyData.lua:197` with Shape A, closing before `SendMessage` as the existing brackets do (`core/PerfSetup.lua:39`'s rule). Correct the `windowRender` comment to `modules/Window.lua`. Pin both new buckets as reached in `tests/test_perf.lua`.
- **Risk.** A bracket that wraps a `SendMessage` nests buckets. The comment at `:39` forbids that, and the existing test shape catches it.

## 7. Release record (SM-10)

- Before `bump-version` to 1.0.0, run the full `tests/_kit/run-automated-tests.sh --release 1.0.0` and write `ANALYSIS.md`, including `## Preview and simulation data`.
- Each of the 12 shipped functions above CCN 15 needs a refactor or a dispositioned watch-list row. `Compat.TradeSkillLink` (25) and `SO.MouseFoci` (21) are guarding and defaulting, and a disposition with that reason is legitimate. `M.Merge` (21) and `M.Normalize` (18) in `modules/Groups.lua` are real control flow and are refactor candidates. Any refactor follows performance-§11: no anonymous helper dump, no per-call tables, and a characterization test first.
- The three band files (`tests/test_round6.lua`, `modules/Journal.lua`, `modules/Window.lua`) each get a disposition.

## 8. Upstream and optional (SM-18, SM-19, SM-07, SM-08, SM-11)

- **SM-18** is a WowAddonStandards `ADDONS.md` edit: the name, `../../CharacterLedger/`, the URL, and "(the Professions window)". File it upstream. Nothing changes here.
- **SM-19.** If the owner wants the old settings back, add a one-time import in `OnInitialize` ahead of `NS:RunMigrations()`: copy `_G.SkillMasterDB` into an empty `CharacterLedgerDB`, then nil the old global. The TOC would need `SkillMasterDB` in `## SavedVariables` for the client to load it. Otherwise accept the reset; the addon is unpublished.
- **SM-07** before first publish. **SM-08** is the owner's option. **SM-11** resolves at the bump.
