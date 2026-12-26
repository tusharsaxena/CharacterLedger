# Test and sim mode re-look, 2026-12-26: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, TS-1 and TS-2; TS-3 and TS-4 stay deferred.** The owner asked for the test and sim data of
every roster addon to be regenerated before the 2026-12-26 release and said "use your best judgement for this,
dont wait for my approval". The run lead's rulings under that go-ahead are recorded in Ka0sAddonsCommonTasks
`docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`: Character Ledger takes TS-1 (relabel the arrow) and TS-2. The work
runs on `feat/2026-12-26-release`, the run's branch.

The open decisions stand as recommended: D1 relabel and keep the arrow; D2 the words "Sample: waypoints are
written to chat"; D3 leave TS-3 and TS-4 deferred.

## Claude's calls

- **Order in `sampleLabel`:** the arrow off, then Chat only, then TomTom, else the trainer's name, as the fix list
  says. The case pins all three: Chat only, the arrow choice, and the arrow off read before Chat only.
- **Chat only is read from the stored choice** (`NS.Waypoints:Provider() == "chat"`), not from the resolved
  provider: a trainer with no coordinates or a client with no pin also resolves to chat, and that is the
  trainer's own state, not the player's choice the sample stands in for.
- **Docs:** `docs/testing.md` has no per-suite row for `test_round7`, so nothing there moves. The README's
  test-mode sentence names no labels, so it is untouched. `docs/module-map.md`'s `modules/WaypointArrow.lua` row
  and the file's header comment name the labels.
- **Smoke:** one new row, SM-TS-22, Results blank. No existing row's steps change, so no sign-off is cleared.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | the `TS3-1 + TS3-2:` commit on `feat/2026-12-26-release` |
| TS-2 | done | the same commit (module-map, header comment, smoke-tests, test-cases.md and the README badge 1436 -> 1437) |
| TS-3 | deferred | carried, as 03_FIX_LIST.md records: an older feature, the owner's call (M) |
| TS-4 | deferred | carried, as 03_FIX_LIST.md records: older event-driven features with no step (M each) |

## Left for later

TS-3 and TS-4, above. The side finding (SM-DISP-64 and SM-DISP-65's retired chat lines) stays as 03_FIX_LIST.md
records it.
