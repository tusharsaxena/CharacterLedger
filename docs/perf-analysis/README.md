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

No capture has been taken yet.
