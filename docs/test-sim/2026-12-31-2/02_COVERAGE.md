# Test and sim mode re-look, 2026-12-31, second run: coverage and the standards check

One client column (Forever). `T` test mode draws it, `S` the fishing trip drives it, `K:<suite>` only a headless case,
`M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply. The state is the one **before** this run's fix.

| Row | Feature or state | Test mode | Sim | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| P1 | Poisons in the Skills window | n/a | n/a | K:test_skilldata | M:SM-SEED1231-3 | The sample is a Hunter, who cannot learn it. The row is drawn as Defense's is, which test mode shows |
| P2 | Poisons and Lockpicking in the Alts tab | **—** | n/a | K:test_journal (the rule alone) | M:SM-SEED1231-3 | **TS-1**. A session shows the player's own characters there, as the sample writes none |
| P3 | Galestrider Riding | n/a | n/a | K:test_skilldata | M:SM-SEED1231-4 | An alias: it draws the Riding row, which test mode shows as not learned |
| P4 | The trainers' changes | T | S | K:test_trainers | M:SM-SEED1231-1, -2, -5 | The popup reads the shipped list in both modes |
| P5 | Statistics at a stand-down | n/a | n/a | K:test_disabled | M:SM-OFF-3 | A stand-down ends both modes |
| P6 | The debug trace | T | S | K:test_debug_trace | M:SM-DBG-1 to -6 | Written, not drawn |
| P7 | The `lists` section | n/a | n/a | K:test_diagnostics | M:SM-DBG-7 | A console report of the live models |
| ST | Character Stats in a session | T | **—** (the player's own) | K:test_statmeaning | M:SM-TS-15 | Carried; the owner answered `leave` for this release |

## Totals (Forever)

| | T | S alone | K only | Gap | n/a | Rows |
|---|---|---|---|---|---|---|
| Before | 2 | 0 | 0 | 2 | 4 | 8 |
| After this run | 3 | 0 | 0 | 1 (ST) | 4 | 8 |

**Event-driven features with no step:** one, as before: a specialization learned (`docs/test-sim/2026-12-14/`). The trip
does not train Poisons, because its character is a Hunter.

## Kept current at every release (preview-mode)

- **Coverage:** P2, closed here; ST, left by the owner's answer.
- **Currency:** current at build 1.60.1.71619 (`01_INVENTORY.md`, 1.4).
- **Fidelity:** every sample field is still read, no step sets a removed option, and the trip plays to its end headless.

## The standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode: test mode's lifetime, its switch and its marker on every display (anti-patterns #80, #97, #118) | Compliant, unchanged |
| preview-mode: no invented id reaches the client | Compliant: the new sample character names two real skill lines |
| preview-mode, the simulator: Compat routing, refusals, nothing sent or saved, a clean stop, the panel on every start (#126), three surfaces (#112) | Compliant, unchanged |
| preview-mode: sample characters, rules 1 to 6 (#128) | Compliant: the Rogue is the library's own crowd person; without the library there is no such character |
| preview-mode: *Kept current at every release* | This bundle |
| localization, savedvariables, slash-commands, launcher-§2, options-ui-§15, events-frames-taint-§11 | Compliant: the class word goes through `L`, the name does not; nothing is stored |
