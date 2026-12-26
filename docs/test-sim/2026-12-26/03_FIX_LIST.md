# Test and sim mode re-look, 2026-12-26: the fix list

Phase 2a. Nothing here is executed. IDs are this bundle's (`TS-1` here is not an earlier bundle's); commits that land
them would start `TS3-<n>: ` so they do not collide with the 2026-12-14 (`TS-<n>`) and 2026-12-16 (`TS2-<n>`)
subjects. Smoke rows continue the `SM-TS-` numbering at SM-TS-22, each with its Result blank. Every row applies to
**Forever**, the one client.

**Coverage now:** 19 focus rows (what changed since `2.1.0-release`): 12 drawn by test mode, 1 by the trip alone, 1 gap,
5 not applicable. The fixture, the builder and the simulator are unchanged since the 2026-12-16 re-look, and every
state it added still draws on the rewritten renderers. The one gap is the sample arrow's label under *Show waypoints
with* = Chat only, a choice #141 put on the setting the label reads.

## P1: wrong or unsafe

None.

## P2: a player-visible gap

| ID | Gap | Cells | Kind | Files | Characterization test (red without the fix) | Smoke | Effort |
|---|---|---|---|---|---|---|---|
| TS-1 | **Under *Show waypoints with* = Chat only, test mode's sample arrow is labeled with the trainer's name,** the label `sampleLabel` keeps for the arrow a real waypoint would show (`modules/WaypointArrow.lua:308-315`). Under Chat only a real Set waypoint is grayed and draws no arrow at all, so the sample tells the player an arrow will point when none will. #141 (`c1e9faa`) folded the old *Waypoint method* Chat only into `waypoints.provider`; `sampleLabel` checks the arrow toggle and `UsesTomTom()` only. Fix: when `NS.Waypoints:Provider() == "chat"`, label the sample `L["Sample: waypoints are written to chat"]` (new key, `locales/enUS.lua`, beside the two existing "Sample: ..." keys); the arrow still shows (FB-SM-05: "some arrow should show in test mode"), only its words change. Order: arrow off first (as today), then Chat only, then TomTom. | F8d | data (the label of an existing preview) | `modules/WaypointArrow.lua`, `locales/enUS.lua`, `tests/test_round7.lua` (beside the two label cases) | `-- red under: sampleLabel with no Chat only branch`. `waypoints.provider = "chat"`, test mode on: the sample shows and its label is "Sample: waypoints are written to chat"; back to `"arrow"`: the trainer's name (red today: the trainer's name under Chat only) | new **SM-TS-22**: Trainers and Waypoints, *Show waypoints with* on Chat only, `/cl test`: the sample arrow shows, labeled "Sample: waypoints are written to chat"; set it to Character Ledger's arrow: the label is the trainer's name; `/cl test` off | S |

## P3: depth

| ID | Gap | Cells | Kind | Files | Characterization test | Smoke | Effort |
|---|---|---|---|---|---|---|---|
| TS-2 | **Docs for TS-1.** `docs/module-map.md`'s `modules/WaypointArrow.lua` row (the three sample labels); the README's *Test mode, Sim mode and skins* sentence on the sample arrow only if it names the labels (today it does not, so likely untouched); `docs/testing.md`'s `test_round7` row, the regenerated `docs/test-cases.md` and the README Tests badge for the new case; `modules/WaypointArrow.lua`'s header comment. | F8d | doc | as listed | none | none | S |

## Deferred carry-overs

| ID | Gap | Why deferred | Cost if taken |
|---|---|---|---|
| TS-3 | **A session's Character Stats window draws the player's own stats,** not the sample's (2026-12-16's TS-7, 2026-12-14's TS-9). | An older feature, unchanged since 2.0.0; the owner's to choose. Its explanations are honest about it. | Route the stat readers through `NS.Compat` and give the world the fixture's `stats`. M. |
| TS-4 | Three event-driven features with no step: E4 (a weapon gap toast), E8 (a skill trained), E12 (a statistic changing). | Carried from 2026-12-09's D3, 2026-12-14's TS-10 and 2026-12-16's TS-8, with their reasons; older features. | As 2026-12-09's D3 says. M each. |

## Not proposed, with the reason

| Cells | Why |
|---|---|
| F4 (the Statistics *Loading...* row) | A queue needs an unfold of more than 250 rows; the sample's Statistics tab is a handful of rows built from the fixture, and the row lives a frame or two. A sample that large would crowd the default view for a transient; `tests/test_perf_loads.lua` "perf F2" and the SM-PL rows cover it. |
| F9 (the shared "Waypoint set: ..." line) | It answers a click on Set waypoint for a real trainer; test mode never sets a real waypoint (it would be client state). IR-CL-4 reads it in game. |

## Open decisions (recommendations)

| # | Decision | Recommendation | Why |
|---|---|---|---|
| D1 | TS-1's shape: relabel the sample, or hide it under Chat only (as TradeCraft's `W:ShowSample` does) | **Relabel; keep the arrow.** | FB-SM-05 (the owner, 2026-11-24: "some arrow should show in test mode") made the sample show whatever the arrow toggle and TomTom say, labeled when it is not the real arrow; Chat only is one more such case. |
| D2 | TS-1's wording | `Sample: waypoints are written to chat` | Mirrors the two existing labels ("Sample: Character Ledger's arrow is off", "Sample: TomTom's arrow points to real waypoints"), names what a real Set does. |
| D3 | Take TS-3/TS-4 now? | No, leave deferred. | Unchanged older features; nothing in this release touched them. |

## Trade-offs weighed

- **One data set against many states.** No state word: the label follows the setting already in view.
- **Overflow without noise.** The label is one line under the arrow, the length of the TomTom label.
- **Determinism.** A static string.
- **A scenario against a suite case.** No step: the trip sets no waypoint, and the label is a static read.
- **Per-client scenarios.** Forever only.
- **Test churn.** `tests/test_round7.lua:907` and `:921` set the arrow off or TomTom and stay green; no case pins the
  trainer-name label under Chat only.

## Side findings (reported, left alone)

- **Stale historical smoke text.** SM-DISP-64 and SM-DISP-65 (`docs/smoke-tests.md:427-435`) still quote the retired
  chat lines `Waypoint set (TomTom): ...` and `Map pin set: ...` and the retired *Waypoint method* row; IR-CL-4 and
  IR-CL-8 describe today's behavior. Signed-off history, so left as written; a sync-docs pass may annotate them.

## Upstream items

None. The provider list, its `Resolve` and the arrow's `ShowSample` behave as the library documents them; the label is
the addon's.
