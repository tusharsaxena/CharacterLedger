# 05 — Execution plan: Ka0s Character Ledger, 2026-12-31, second run

Keyed to `02_DEVIATIONS.md`: 6 roots, 8 entries; 5 MUST roots, 7 MUST entries. Each step ends on the green gate,
`KA0S_KIT_CLIENT=forever lua tests/run.lua` and `ka0s-bounded luacheck .` at 0/0. A step that adds a case regenerates
`docs/test-cases.md` and the README Tests badge in the same commit.

The owner has already said yes to SM-34 and SM-35. SM-37, SM-38 and SM-39 are new questions.

## Sprint 1 — the disabled state, before the release

- [ ] **S1.1 (SM-35, SM-35a).** Add `SD:StandDown`, call it from `NS.StandDown` before the timers go, ask for a re-read on stand-up, and guard `onCriteria` by time left.
- [ ] **S1.2 (SM-37).** Add `RT.ForgetLook` and call it from `NS.StandUp`.
- [ ] **S1.3 (SM-35b, SM-37).** Extend steps 4 and 9 of `tests/test_disabled.lua`. Confirm each new case goes red without S1.1 and S1.2.
- [ ] **S1.4 (SM-37).** Add a smoke row with a blank Result: hover a row, `/cl disable`, untick *Show row tooltips*, `/cl enable`, hover again, and see no tooltip.

## Sprint 2 — small conformance fixes

- [ ] **S2.1 (SM-39).** Read `NS.Fade.Shown` in `S.Targets` and add the docking case.
- [ ] **S2.2 (SM-38).** Mark the launcher's TOC line.

## Sprint 3 — last, after the debug step and every other change

- [ ] **S3.1 (SM-34).** Measure the diagnostics report again and pin its ceiling, with the cause and the date. `lua tests/perf.lua` exits 0.
- [ ] **S3.2.** Check that the Tests badge still matches the final Total (SM-36, closed).

SM-19 has no step.
