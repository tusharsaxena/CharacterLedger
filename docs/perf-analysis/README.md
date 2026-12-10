# Perf analysis — Ka0s Character Ledger

The standing store of **in-game** performance captures (performance-§8). Each capture is a frozen
bundle `docs/perf-analysis/<YYYYMMDD-HHMMSS>/` holding three artifacts:

- `report.md` — the report the player copied out of the client after `/cl perf finish`;
- `dump.json` — the JSON capture from the same run (`CharacterLedgerPerfDB`; schema: LibKa0s-Perf-1.0's
  capture contract, `docs/api/Perf` in the LibKa0s repo);
- `ANALYSIS.md` — the write-up.

Bundles are produced by `/dev-copilot:wow-perf-analysis` from a real client paste, never assembled
from the offline scenarios or the source, and never edited after they are written.

## Taking a capture

In game: `/cl perf` shows the steps; start, play the scenario, then `/cl perf finish` and copy the
report and the dump out of the panel.

## Capture index

| Stamp | Addon version | Label | What it measured | Bundle |
|---|---|---|---|---|
| `20261210-122441` | 0.1.0 | `2026-12-10 12:23` | First in-game capture, on **WoW Forever** (interface 16001). Solo level-48 hunter, Desolace, 35.9 s active arm, no window or detached block shown: **0.393 ms/s** of accounted addon cost, almost all `bonusRefresh` (3 calls, ~4.47 ms each, worst 4.669 ms, 82% of a 5.71 ms frame). Delta +0.57 ms/frame is ~250 times the bucket total on ~35 s arms, so **not attributable** to the addon. Six of eight buckets never fired (no UI render, no skill, rep or currency change). | [20261210-122441](20261210-122441/ANALYSIS.md) |
