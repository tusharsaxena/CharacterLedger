# 05 — Execution plan: Ka0s Character Ledger, 2026-12-31

Keyed to `02_DEVIATIONS.md`: 10 roots, 24 entries; 9 MUST roots, 23 MUST entries. Each step ends on the green gate,
`KA0S_KIT_CLIENT=forever lua tests/run.lua` and `ka0s-bounded luacheck .` at 0/0. A step that adds a case regenerates
`docs/test-cases.md` and the README Tests badge in the same commit.

The owner has already said yes to SM-28 to SM-33. SM-34, SM-35 and SM-36 are new questions.

## Sprint 1 — the disabled state, before the release

- [ ] **S1.1 (SM-28, SM-28a).** Hide the feed's tooltip in `NS.StandDown`; add it to `showEverything` in both styles and under the `perf` hold.
- [ ] **S1.2 (SM-28).** Add a smoke row with a blank Result: rest the pointer on a feed's tooltip, type `/cl disable`, and see it close.
- [ ] **S1.3 (SM-35, SM-35a).** Add `SD:StandDown`, call it from `NS.StandDown` before the timers go, ask for a re-read on stand-up, and guard `onCriteria` by time left.
- [ ] **S1.4 (SM-35b).** Extend steps 4 and 9 of `tests/test_disabled.lua`. Confirm each goes red without S1.3.

## Sprint 2 — small conformance fixes

- [ ] **S2.1 (SM-29).** Read `NS.Fade.Shown` at the five sites and add the docking case.
- [ ] **S2.2 (SM-31).** Move to `panel.onShown` and delete `hookPanel`.
- [ ] **S2.3 (SM-32).** Add the `performance-§13` row to *Documented deviations*.

## Sprint 3 — comments and docs

- [ ] **S3.1 (SM-30, SM-30a to SM-30k).** Annotate the twelve TOC lines.
- [ ] **S3.2 (SM-33).** Name `docs/pre-release-checklist/` in the hub.

## Sprint 4 — last, after every other change

- [ ] **S4.1 (SM-34).** Measure the diagnostics report again and pin its ceiling, with the cause and the date. `lua tests/perf.lua` exits 0.
- [ ] **S4.2 (SM-36).** Set the Tests badge from the final Total.

SM-19 has no step.
