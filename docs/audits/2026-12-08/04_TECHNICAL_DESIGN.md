# 04 — Technical design: Ka0s Character Ledger

The remediation design for `02_DEVIATIONS.md`, keyed by ID. Nothing here is executed by the audit.

## SM-24 — gate the two panel hooks on the latch (Medium, code)

**Files:** `modules/RepData.lua` (`retryOnPanelHide`), `modules/CurrencyData.lua` (`retryOnPanelHide`), `tests/test_disabled.lua`.

- **Shape.** Make the first statement of each hook body `if NS.IsStoodDown() then return end`, the same test `RD.OnEvent` / `CD.OnEvent` already make. Nothing else changes. `NS.StandUp` already re-requests both models (`core/CharacterLedger.lua:123-125`), so a read skipped while down is applied at stand-up.
- **Test.** In step 6, or a step 6b, with each model forced incomplete and the hook installed (stub `ReputationFrame` / `TokenFrame` as hookable mock frames whose `OnHide` the test can fire):
  1. Disable.
  2. Fire both `OnHide` scripts.
  3. Assert `#M.__timers() == 0`, zero SavedVariables writes and zero prints.

  Carry `-- red under: drop the IsStoodDown guard from RepData's OnHide hook`.
- **Risk:** none. A stood-down addon already skips the event-driven re-reads.

## SM-20 — stop driving `CharacterFrame`'s handlers from insecure code (Medium, code plus owner decision)

**Files:** `modules/Interact.lua` (`ShowSkillsTab`, `OpenSkills`, `OPEN.skills`, `OPEN.paperdoll`), `core/Compat.lua` (`SelectSkillLine`, `RefreshSkillsTab`), `modules/SecureOverlay.lua` (`SO.CharMacro`, `charPreClick` and `charPostClick`), and the docs (`ARCHITECTURE.md` Taint Notes, `known-limitations.md`, `smoke-tests.md`).

There are two routes. The owner picks one.

- **Route A (conform).** The secure macro does the whole open:
  1. `SO.CharMacro` returns `"/click CharacterMicroButton"` and, for the Skills target, a second `/click` on the Camelot character panel's Skills mode tab, *if* that tab is a clickable named button in Forever's source. Read it in `wow-ui-source@forever:Interface/AddOns/Blizzard_UIPanels_Game/Camelot/CharacterFrame.xml` before writing anything: the hub says the mode tabs are mouse-up frames, which a `/click` may not reach.
  2. If no secure route reaches the tab, the Skills target opens the panel on its own default tab and the player clicks *Skills*. This is §10's "the player's own click on Blizzard's control is the untainted route".
  3. Remove `ToggleCharacter` from `ShowSkillsTab`, and remove `SetRightPaneCollapsed` and the `EventRegistry:TriggerEvent` from `RefreshSkillsTab`.
  4. The line selection (`SetSelectedSkill`) is a C API, not a Lua handler, so it may stay in `PreClick`. Drop the `SkillFrame_SetSelection` / `SkillFrame_UpdateSkills` rungs, which are Lua and write the frame.
  5. On the plain fallback (no micro button), `OPEN.skills` / `OPEN.paperdoll` print one line ("Open the character panel with C, then …") instead of calling `ToggleCharacter`. Showing the panel from the addon is the measured taint error.
- **Route B (ratify).** Keep the behavior and add a `## Documented deviations` row naming `events-frames-taint-§10`. The row records:
  - the three writers, each cited by `wow-ui-source@e52e9b1` path and line;
  - why no secure route reaches the Skills tab;
  - the plain fallback's measured error;
  - a re-check trigger: "Camelot exposes a secure route to the Skills tab, or a tainted-switch error is seen in game".

  The fallback's `ToggleCharacter` show should still be removed under Route B, because its error is measured.
- **Test.** `tests/test_interact.lua` gains a static case: no `ToggleCharacter`, `SetRightPaneCollapsed` or `EventRegistry:TriggerEvent` call in `modules/` or `core/`, or only on the register row's named lines under Route B. Carry `-- red under: put ToggleCharacter back into I.ShowSkillsTab`.
- **Smoke.** A new `docs/smoke-tests.md` case: click a Skills-target row's mark on Forever, read `/console taintLog 1` for "CharacterLedger", and record the build.
- **Risk.** Route A changes what one click does (the player may land on the paper doll and click *Skills*). It is a player-visible change and needs an owner call.

## SM-21, SM-21a — the Forever probe sheet (Low, doc)

**Files:** new `docs/forever-probes.md`, plus `docs/forever-quirks.md` (own section only, **never** inside the markers) and `docs/ARCHITECTURE.md` (map).

- **Shape.** Write one entry per open probe, taken from the *assumed* rows of the own section's API table (`docs/forever-quirks.md:371-409`) and from the open questions in its prose: `GetSkillLineInfo` shape items already measured are excluded, and the stat readers, `OpenTradeSkill`, `SetSelectedSkill`, icon paths and TomTom are included. Each entry carries:
  - **Probe:** `/cl probe` (or the steps);
  - **Read:** the JSON key;
  - **Default until answered:** the code's present behavior;
  - **Result:** blank. Only the owner fills it, with date and build.

  The own section keeps its measured findings and replaces the inline open list with one sentence and a link to the sheet. Add `| forever-probes.md | Present | Clients includes Forever and N probes are unanswered (as measured on <date>) |` to `### Conditional`.
- **Constraint:** an agent never fills a `Result:` line.

## SM-23 — narrow the localization-§4 register row (Low, doc)

**Files:** `docs/ARCHITECTURE.md:298`, `docs/known-limitations.md:53-55`.

- Narrow "What differs" to the two remaining name matches: the three excluded Skills-tab headers, and the crafting spell's name when `NS.Compat.SpellName` answers nothing.
- Rewrite "Why" to cite the measurement (build 70862, `skillID` present).
- Change the trigger to "the locale files gain the header strings, or the client hands a header ID".
- Leave the positional-list fallback in the code, which the feature detection still guards. It is simply no longer a deviation on the shipped client.

## SM-25 — remove lint's top-level `ignore` (Low, config)

**File:** `.luacheckrc`.

- Delete line 7.
- For each of the 14 shipped files and 18 test files lint then names, choose per file. Either add `files["<path>"] = { ignore = { "212/self" } }` where a calling convention forces the receiver (AceAddon method handlers, `lib:New` callbacks, test helpers passed as methods), or rename the receiver `_` where it is truly unused.
- Re-run `ka0s-bounded luacheck .` to 0/0.
- One sweep. No behavior changes.

## SM-26 — packaging (Low, config)

**File:** `.pkgmeta`. Add, under `ignore:`:

```yaml
  - CLAUDE.md        # dev-only: the agent brief (packaging, v2.127.0)
  - DEPENDENCIES.md  # dev-only: the toolchain contract (packaging, v2.127.0)
```

## SM-10 — refresh the record before the release (Low, process)

- Split the CCN-16 anonymous body at `tests/test_surface_options.lua:356` into a named helper per surface check, for example `mirrorRowsFor(s)` and `assertMirrorPrefix(s, rows)`, defined at file level. This follows performance-§11: name what it does, and build no table inside the loop.
- Run the full runner (`bash tests/_kit/run-automated-tests.sh`) to cut a bundle.
- Fill the `Disposition` cells for `tests/test_surface_looks.lua` and `tests/test_surface_options.lua`. `docs/module-map.md`'s file-size watch already plans their splits; cite it.

## SM-04, SM-07, SM-22, SM-19, SM-27

- **SM-04:** in `DEPENDENCIES.md:32`, replace `` `tools/seeds/seeds.py:1` is `#!/usr/bin/env python3` `` with "its shebang line is `#!/usr/bin/env python3`".
- **SM-07:** add screenshots before the first publish, and the `media/screenshots` ignore line with them (issue #13).
- **SM-22:** nothing to change now. The next design spec and plan share one `<topic>`.
- **SM-19:** optional migration. In `OnInitialize`, before `NS:InitDB()`, copy `_G.SkillMasterDB` into an empty `CharacterLedgerDB` once, then nil the old global. Or accept the reset (the addon is unpublished).
- **SM-27:** upstream. Note for the next WowAddonStandards harvest; this repo has nothing to change.

## Ordering constraints

- Land SM-24 before any other code change: it is the smallest change and closes a live MUST.
- SM-20 needs the owner's Route A/B decision first. Route A touches `SecureOverlay` and `Interact`, which the overlays' smoke cases cover. Run `docs/smoke-tests.md`'s overlay section after.
- SM-25 touches every file lint names. Land it alone, so its diff is reviewable.
- SM-10's bundle comes **last**, after every other change, so it measures the remediated tree.
