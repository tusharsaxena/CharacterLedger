# 05 — Execution plan: Ka0s Character Ledger

The hand-off to the remediation engagement. Steps are ordered. Each one names its deviation ID and
ends on the green gate:

- `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`
- `ka0s-bounded luacheck .` at 0/0
- `python3 -m pytest -q -p no:cacheprovider tools/seeds`

Counts quoted here match `02_DEVIATIONS.md`: 12 roots, 13 entries; 6 MUST roots, 7 MUST entries.

## Sprint 1 — the live MUSTs (code)

- [ ] **S1.1 (SM-24).** Add `if NS.IsStoodDown() then return end` as the first line of the `OnHide` hook bodies in `modules/RepData.lua` (`retryOnPanelHide`) and `modules/CurrencyData.lua` (`retryOnPanelHide`).
- [ ] **S1.2 (SM-24).** Add a `tests/test_disabled.lua` case that fires both hooks while disabled and asserts zero armed timers, zero SavedVariables writes and zero prints. Carry a `-- red under:` comment. Confirm it fails with S1.1 reverted.
- [ ] **S1.3 (SM-20).** Ask the owner to choose Route A (conform) or Route B (ratify), per `04_TECHNICAL_DESIGN.md`.
- [ ] **S1.4 (SM-20, either route).** Remove the plain fallback's `ToggleCharacter` show: `OPEN.skills` and `OPEN.paperdoll` in `modules/Interact.lua` print one line instead.
- [ ] **S1.5 (SM-20, Route A).**
  - Read the Camelot character panel's tab buttons in `wow-ui-source@forever`.
  - Extend `SO.CharMacro` with a secure route to the Skills tab, or drop the switch.
  - Remove `ToggleCharacter` from `I.ShowSkillsTab`.
  - Remove `SetRightPaneCollapsed` and the `EventRegistry` trigger from `Compat.RefreshSkillsTab`.
  - Remove the `SkillFrame_*` rungs from `Compat.SelectSkillLine`.
  - Add the static no-handler-call case to `tests/test_interact.lua`.
- [ ] **S1.5′ (SM-20, Route B).** File the `events-frames-taint-§10` row in `docs/ARCHITECTURE.md` → `## Documented deviations`, citing the `wow-ui-source@e52e9b1` lines from `03_EVIDENCE.md` E-20 and a re-check trigger.
- [ ] **S1.6 (SM-20).** Add a smoke case (taint log on a Skills-target mark click) to `docs/smoke-tests.md`. Update Taint Notes and `known-limitations.md`. The owner runs the smoke.

## Sprint 2 — config (v2.127.0 intake)

- [ ] **S2.1 (SM-26).** Add `CLAUDE.md` and `DEPENDENCIES.md` to `.pkgmeta`'s `ignore:` list. Re-run the playbook's packaging (a)/(b)/(c) block: it must print nothing.
- [ ] **S2.2 (SM-25).** Delete `.luacheckrc:7`. Add per-file `212/self` stanzas, or rename unused receivers, until `ka0s-bounded luacheck .` is 0/0 with no top-level `ignore`. Expect 137 warnings in 32 files to resolve.

## Sprint 3 — docs

- [ ] **S3.1 (SM-21).** Write `docs/forever-probes.md`, one entry per open probe, with `Result:` lines left blank for the owner. Point the own section of `docs/forever-quirks.md` at it (outside the vendored markers).
- [ ] **S3.2 (SM-21a).** Add the `forever-probes.md` row to `### Conditional` in `docs/ARCHITECTURE.md`.
- [ ] **S3.3 (SM-23).** Narrow the `localization-§4` register row to the headers and the spell-name fallback, with the build 70862 evidence and a new trigger. Update `docs/known-limitations.md:53-55`.
- [ ] **S3.4 (SM-04).** `DEPENDENCIES.md:32`: cite the shebang line by name, not `:1`.
- [ ] **S3.5.** Run `/dev-copilot:sync-docs` over the changes from Sprints 1–3.

## Sprint 4 — release readiness (before `bump-version`)

- [ ] **S4.1 (SM-10).** Split the CCN-16 body at `tests/test_surface_options.lua:356` into named file-level helpers. Re-run the complexity suite verbatim: the result must be 0 warnings.
- [ ] **S4.2 (SM-07).** Add `## Screenshots` with captioned images and the `media/screenshots` ignore line (issue #13).
- [ ] **S4.3 (SM-10).** Cut a full automated-test bundle on a clean tree. Fill the `Disposition` cells for the two new band files.

## Not scheduled

- **SM-19:** optional. The owner decides whether to import `SkillMasterDB` or accept the reset.
- **SM-22:** no action. The next spec and plan pair by `<topic>`.
- **SM-27:** upstream, for the next WowAddonStandards harvest.
- **Adoption declines:** collated in `01_CURRENT_STATE.md` for the owner's review. They are optional surfaces, so no issue is filed and no register row is owed.
