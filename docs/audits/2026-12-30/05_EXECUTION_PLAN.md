# 05 — Execution plan: Ka0s Character Ledger

Keyed to `02_DEVIATIONS.md`: 7 roots, 19 entries; 6 MUST roots, 18 MUST entries. Each step ends on the green
gate, `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` and `ka0s-bounded luacheck .` at 0/0. A step that
adds a case regenerates `docs/test-cases.md` and the README Tests badge.

## Sprint 1 — before the release

- [ ] **S1.1 (SM-28).** Hide the feed's tooltip in `NS.StandDown`, before the timers are canceled, guarding the shared `GameTooltip`.
- [ ] **S1.2 (SM-28a).** Add the tooltip to `showEverything` in both styles and a `perf`-hold case. Confirm both go red without S1.1.
- [ ] **S1.3 (SM-28).** Add a smoke row with a blank Result: rest the pointer on a feed's tooltip, type `/cl disable`, and see it close.

## Sprint 2 — small conformance fixes

- [ ] **S2.1 (SM-29).** Read `NS.Fade.Shown` at the five sites and add the docking case.
- [ ] **S2.2 (SM-31).** Move to `panel.onShown` and delete `hookPanel`.
- [ ] **S2.3 (SM-32).** Apply the owner's route, A or B.

## Sprint 3 — comments and docs

- [ ] **S3.1 (SM-30, SM-30a to SM-30k).** Annotate the twelve TOC lines.
- [ ] **S3.2 (SM-33).** Name `docs/pre-release-checklist/` in the hub.

SM-19 has no step.
