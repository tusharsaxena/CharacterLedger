# Test and sim mode re-look, 2026-12-31, third run: coverage and the standards check

One client column (Forever). `T` test mode draws it, `S` the fishing trip drives it, `K:<suite>` only a headless case,
`M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply. The state is the one **before** this run's fix.

| Row | Feature or state | Test mode | Sim | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| Q1 | Row tooltip switches after a stand-up | n/a | n/a | K:test_disabled | M:SM-OFF-4 | A stand-down ends both modes. The switches themselves draw in both |
| Q2 | No merge into a block fading out | T | S | K:test_round5_snap | — | The windows dock and merge in both modes. The 0.2 second fade is too short to check by hand |
| Q3 | Kagil and Zor'la | T | S | K:test_trainers | M:SM-SEED1231-6 | The popup reads the shipped list in both modes, for the player's own faction: Horde only |
| Q4 | A stat whose game function raised | n/a | n/a | K:test_debug_trace | n/a | Written, not drawn, and only when the game's function fails |
| ST | Character Stats in a session | T | **—** (the player's own) | K:test_statmeaning | M:SM-TS-15 | Carried; the owner answered `leave` for this release |

## Totals (Forever)

| | T | S alone | K only | Gap | n/a | Rows |
|---|---|---|---|---|---|---|
| Before and after | 2 | 0 | 0 | 1 (ST) | 2 | 5 |

**Event-driven features with no step:** one, as before: a specialization learned (`docs/test-sim/2026-12-14/`).

## Kept current at every release (preview-mode)

- **Coverage:** ST alone, left by the owner's answer.
- **Currency:** current at build 1.60.1.71619.
- **Fidelity:** every sample field is still read, no step sets a removed option, and the trip plays to its end headless.

## The standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode: test mode's lifetime, its switch and its marker on every display (anti-patterns #80, #97, #118) | Compliant, unchanged |
| preview-mode, the simulator: Compat routing, refusals, nothing sent or saved, a clean stop, the panel on every start (#126), three surfaces (#112) | Compliant, unchanged |
| preview-mode: sample characters, rules 1 to 6 (#128) | Compliant, unchanged |
| preview-mode: *Kept current at every release* | This bundle |
| localization, savedvariables, slash-commands, launcher-§2, options-ui-§15, events-frames-taint-§11 | Compliant, unchanged |
