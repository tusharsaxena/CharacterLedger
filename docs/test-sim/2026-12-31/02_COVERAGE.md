# Test and sim mode re-look, 2026-12-31: coverage and the standards check

One client column (Forever). `T` test mode draws it, `S:<step>` a step of the fishing trip drives it, `K:<suite>` only
a headless case, `M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply. The state is the one **before** this run's
fixes.

| Row | Feature or state | Test mode | Sim | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| N1 | Toast durations | n/a | S: every skill-up, Cooking's cap | K:test_settings_review | M:SET-2 | Test toasts are sticky by design |
| N2 | Toast scale | T | S | K:test_settings_review (its own toast) | M:SET-2 | TS-4 pins it on a sample toast |
| N3 | Cap alert's chat line | n/a | S: Cooking's cap | K:test_settings_review | M:SET-3 | TS-4 pins the trip's line with the row off |
| N4 | Sound channel | n/a | n/a | K:test_settings_review | M:SET-3 | Heard, not drawn |
| N5 | Journal scale, opacity, strata | T | S | K:test_settings_review | M:SET-5 | |
| N6 | Figure boxes, the ETA note | T (`sample`, and `empty` for the note) | S | K:test_skin_defaults | M:SM-FIG-1 | |
| N7 | No line under the tabs | T | S | K:test_journal | — | A look, no state of its own |
| N8 | Popup scale and height | T | S | K:test_settings_review | M:SET-6 | Measured headless in test mode at the default 600 px: with *Show all trainers* on, Leatherworking's list scrolls 242 px and Blacksmithing's 182; Skinning's with it off fits |
| N9 | Row tooltips, click hints off | T | S | K:test_settings_review | M:SET-7 | |
| N10 | Tool window scale | n/a | S (the step panel) | K:test_options, test_fade | M:SM-FADE-11 | |
| N11 | Fading out counts as hidden | T | S | K:test_fade | — | No look of its own |
| N12 | Feed tooltip on a stand-down | n/a | n/a | K:test_disabled | M:SM-OFF-2 | A stand-down ends both modes |
| N13 | Reset position | T | S | K:test_settings_review | M:SET-9 | |
| N14 | Sim mode box | n/a | S | K:test_sim_start_panel | — | |
| N15 | Settings rows | n/a | n/a | K:test_settings_review | M:SET-1, SET-4, SET-8, SET-10 to SET-12, SM-SAVE-1 | The settings panel alone |
| N16 | The arrow's Chat only label | T | n/a | K:test_round7 | M:SM-TS-22 | |
| E4 | A weapon falls behind a raised cap | T (the toast, standing still) | **—** | K:test_alerts, test_skilldata | — | The event never plays. **TS-1** |
| E8 | A skill is trained | — | **—** | — | — | The sample's Fist Weapons only ever reads "not learned". **TS-2** |
| E12 | A statistic changes | n/a | **—** | K:test_statistics | — | **TS-3** |
| ST | Character Stats in a session | T (the sample's stats) | **—** (the player's own) | K:test_statmeaning | M:SM-TS-15 | **TS-5** |

## Totals (Forever)

| | T | S alone | K only | Gap | n/a | Rows |
|---|---|---|---|---|---|---|
| Before | 9 | 4 | 0 | 4 | 3 | 20 |
| After this run | 9 | 7 | 0 | 1 (ST) | 3 | 20 |

E4 counts as a gap although test mode draws its toast, because the event itself never plays.

**Event-driven features with no step, after this run:** one, E16 (a specialization learned). It cannot play: the
sample is level 22, under every specialization's gate, and `/cl test specs` draws the gate instead
(`docs/test-sim/2026-12-14/`).

## Kept current at every release (preview-mode)

- **Coverage:** the four rows above, three closed here.
- **Currency:** current at build 1.60.1.71619 (`01_INVENTORY.md`, 1.4).
- **Fidelity:** every sample field is still read, no step sets a removed option, and the trip plays to its end headless.

## The standards check (v2.153.1)

| Rule | Status |
|---|---|
| preview-mode: test mode's lifetime, its switch and its marker on every display (anti-patterns #80, #97, #118) | Compliant, unchanged. The Journal's own opacity and scale reach the strip with its window |
| preview-mode: a display fades in and out (anti-pattern #134) | Compliant: the Journal's opacity is the fader's resting value |
| preview-mode: no invented id reaches the client | Compliant; ids read again at 71619 |
| preview-mode, the simulator: Compat routing, refusals, nothing sent or saved, a clean stop, the panel on every start (#126), three surfaces (#112) | Compliant. The panel's `onShown` is the library's own field, so the host no longer hooks its frame |
| preview-mode: sample characters, rules 1 to 6 (#128) | Compliant, unchanged |
| preview-mode: *Kept current at every release* | This bundle |
| skinning-§12, standalone-windows (no line under a tab strip) | Compliant on the sample as live |
| slash-commands, launcher-§2, options-ui-§15, events-frames-taint-§11, savedvariables | Compliant, unchanged |
