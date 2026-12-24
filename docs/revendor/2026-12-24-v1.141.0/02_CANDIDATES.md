# Candidates: LibKa0s v1.140.1 -> v1.141.0

Sources: `CHANGELOG.md` v1.141.0 block; `docs/api/ForeverDB/version-11.4.3.1-docs.md` (header, `What changed at this
version`), diffed against `version-10.4.3-docs.md`. No other major moved a minor.

- **Class A (delivered):** nothing reaches this addon. The changed files are Forever-only and `LibKa0s forever: no.`
  prunes them.
- **Class B:** none.
- **Class C:** `LibKa0s-ForeverDB-1.0` minor 11 (`IsToy`; `WorldToMap` and `Spots` peeled into `ForeverDBSpots.lua`).
  **Settled, not offered:** this addon removed its ForeverDB read on purpose (`core/Database.lua:157`, "Master no
  longer reads ForeverDB (Item Search and TradeCraft do)") and `tests/test_no_foreverdb.lua` gates that it stays out.
  The new release does not touch that premise: `IsToy` is a toy lookup, and this addon tracks skills, not toys.
