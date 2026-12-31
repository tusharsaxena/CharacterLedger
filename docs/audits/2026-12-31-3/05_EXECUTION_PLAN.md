# 05 — Execution plan: Ka0s Character Ledger, 2026-12-31, third run

Keyed to `02_DEVIATIONS.md`: 5 roots, no dependents; 4 MUST failures. Each step ends on the green gate,
`KA0S_KIT_CLIENT=forever lua tests/run.lua` and `ka0s-bounded luacheck .` at 0/0. A step that adds a case regenerates
`docs/test-cases.md` and the README Tests badge in the same commit.

The owner has already said yes to SM-34. SM-37, SM-38 and SM-39 wait for an answer.

## Sprint 1 — the disabled state, before the release

- [ ] **S1.1 (SM-37, MUST, Medium).** Add `RT.ForgetLook` and call it from `NS.StandUp`.
- [ ] **S1.2 (SM-37).** Add the step 9 case to `tests/test_disabled.lua` and confirm it goes red without S1.1.
- [ ] **S1.3 (SM-37).** Add a smoke row with a blank Result: hover a row, `/cl disable`, untick *Show row tooltips*, `/cl enable`, hover again, and see no tooltip.

## Sprint 2 — small conformance fixes

- [ ] **S2.1 (SM-39, MUST, Low).** Read `NS.Fade.Shown` in `S.Targets` and add the docking case.
- [ ] **S2.2 (SM-38, MUST, Low).** Mark the launcher's TOC line.

## Sprint 3 — last, after the debug step and every other change

- [ ] **S3.1 (SM-34, MUST, Low).** Measure the diagnostics report again and pin its ceiling, with the cause and the date. `lua tests/perf.lua` exits 0.
- [ ] **S3.2.** Check that the Tests badge still matches the final Total (SM-36, closed), and mark its answer applied.

SM-19 has no step.
