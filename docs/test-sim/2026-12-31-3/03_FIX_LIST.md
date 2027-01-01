# Test and sim mode re-look, 2026-12-31, third run: the fix list

IDs are this bundle's. Its commit starts `TS6-<n>`. Forever, the one client.

## P1: wrong or unsafe

None.

## P2: a player-visible gap

None new.

## P3: depth

| ID | Gap | Kind | Files | Test (red without the fix) | Smoke |
|---|---|---|---|---|---|
| TS-1 | **The trip's cases read the machine's real clock,** which can step back during a run. A log row stamped then falls outside the session, and the case fails now and then with nothing wrong in the addon. | suite | `tests/wow_mock.lua`, `tests/test_sim.lua` | `sim: the machine's clock stepping back mid-trip loses no row of the session's log` | none: nothing in the game changed |

## Left for later, with the reason

| ID | Gap | Why it is left |
|---|---|---|
| TS-2 | **P2. A session's Character Stats window draws the player's own stats,** open since `docs/test-sim/2026-12-14/`. Its question keeps that id, `SIM:2026-12-14:TS-9`. | The owner answered `leave` for this release. Nothing about it has changed: `docs/test-sim/2026-12-31/03_FIX_LIST.md`, TS-5, still says what it would take. It is not asked again. |

## Trade-offs

- **One clock for every suite, not one case's own.** The mock's `time()` never goes back, so the other suites that read
  the session's log are covered too. A case that needs a set time still swaps `M.time`, as before.

## Side findings

- The kit's shared mock hands out `os.time` as it is (`tests/_kit/mock_base.lua:322`), so another addon's suite that
  compares two stamps can fail the same way on this machine. No addon code is at fault.

## Upstream items

None filed. The side finding would be a small change to the LibKa0s test kit.
