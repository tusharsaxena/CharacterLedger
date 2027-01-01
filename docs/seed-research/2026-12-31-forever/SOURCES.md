# Sources: Character Ledger seed validation, 2026-12-31 (forever)

Written by `tools/seeds/seeds.py derive`. Do not edit by hand.

- Product: wago.tools `wowf` (WoW Forever)
- Build: `1.60.1.71619` (created unknown, per https://wago.tools/api/builds)
- Run date: 2026-12-31 (passed as `--date`; the tool reads no clock)
- User-Agent: `CharacterLedger-seed-check`

| Table | URL | Bytes (csv) | Why |
| --- | --- | --- | --- |
| UiMap | `https://wago.tools/db2/UiMap/csv?build=1.60.1.71619` | 3097 | Name_lang, Type, ParentUiMapID: the trainer mapIDs and fishing uiMapIDs (C_Map ids) |
| UiMapAssignment | `https://wago.tools/db2/UiMapAssignment/csv?build=1.60.1.71619` | 6778 | UiMapID -> AreaID and MapID: the zone area a place must sit under, and its Map |
| Map | `https://wago.tools/db2/Map/csv?build=1.60.1.71619` | 12633 | ID, MapName_lang: the instance (continent) each UiMap sits on |
| AreaTable | `https://wago.tools/db2/AreaTable/csv?build=1.60.1.71619` | 154278 | AreaName_lang, ParentAreaID: the subzones and places under a zone |
| WMOAreaTable | `https://wago.tools/db2/WMOAreaTable/csv?build=1.60.1.71619` | 2340576 | AreaName_lang, AreaTableID: the city districts, which are WMO areas |
| SkillLine | `https://wago.tools/db2/SkillLine/csv?build=1.60.1.71619` | 14266 | DisplayName_lang, CategoryID, ParentSkillLineID: the catalog's skill-line ids |
| SpellName | `https://wago.tools/db2/SpellName/csv?build=1.60.1.71619` | 868743 | Name_lang: the catalog's open and icon spell ids |
| Creature | `https://wago.tools/db2/Creature/csv?build=1.60.1.71619` | 12037 | Name_lang: the trainers' names, reported only (the client table holds no trainers) |
| ItemSparse | `https://wago.tools/db2/ItemSparse/csv?build=1.60.1.71619` | 5388724 | Display_lang, BuyPrice, RequiredLevel, RequiredSkill, RequiredSkillRank: the learn books' price and requirement (GitHub issue #4) |

Each table is frozen as `raw/<Table>.csv.gz`; `seeds.py derive --replay` re-derives from them with no network and no cache.

## ForeverDB (second evidence source, clients-§10)

ForeverDB's data is GPL-3.0, so this bundle keeps no raw rows: only the pin below, the per-id verdicts in `candidates.json` (`foreverdb.verdicts`) and the flags. A replay re-fetches the pinned tag, which is immutable, through dev-copilot's `scripts/foreverdb.py fetch --tag v2026.12.31.374 --date <date>`.

- Repository: https://github.com/foreverfraddons/forever-db
- Tag: `v2026.12.31.374`, commit `07f45e85cb67c359ed5701ed93ae4e23e2bae4fa` (TOC `## Version` 2026.12.31.374; meta.build 2026-12-31, meta.hash `938dd42a3453c3b6`)
- Fetched: 2026-12-31, from github
- Helper: dev-copilot 3.1.1, scripts/foreverdb.py at ec54447
- Spot tolerance: 1.0 map-% (the trainer probe's)

| File | Bytes | sha256 (as fetched) | sha256 (LF) |
| --- | --- | --- | --- |
| `ForeverDB/ForeverDB.toc` | 790 | `9d70619047e918518d21a8a7dea75967f370a4e4cc1c880cdecb929c34c851d2` | `9d70619047e918518d21a8a7dea75967f370a4e4cc1c880cdecb929c34c851d2` |
| `ForeverDB/ForeverDB.lua` | 3460170 | `8f81ba8db8dde94db59cc587d33a78a125f9284b64fbb2dee6f12e4d8e9c2fa8` | `8f81ba8db8dde94db59cc587d33a78a125f9284b64fbb2dee6f12e4d8e9c2fa8` |
| `ForeverDB/ForeverDB_2.lua` | 3284463 | `66765c72ab1fcf1f1dc43171f5ed3fcd49e318c4b857e9c3831aad023b212ace` | `66765c72ab1fcf1f1dc43171f5ed3fcd49e318c4b857e9c3831aad023b212ace` |
| `ForeverDB/ForeverDB_3.lua` | 3209500 | `857065b53937df7058d2df5ebe99ffd6ef8f22074586823980e93f8e92040001` | `857065b53937df7058d2df5ebe99ffd6ef8f22074586823980e93f8e92040001` |
| `ForeverDB/ForeverDB_4.lua` | 3265094 | `cfa1d5315a72be16affe931fcff1d46598d35c06168a716e7a95117c137f36e6` | `cfa1d5315a72be16affe931fcff1d46598d35c06168a716e7a95117c137f36e6` |
| `ForeverDB/ForeverDB_5.lua` | 3450993 | `1cd3439d6342c09d1936378b2992cffa5262f0eeb8f93ccb965f7400dbaa8907` | `1cd3439d6342c09d1936378b2992cffa5262f0eeb8f93ccb965f7400dbaa8907` |
| `ForeverDB/ForeverDB_6.lua` | 2639617 | `1bdf5525d671a3ab546705664210192bf7ab8fe71a00982394e7f82bb87371f5` | `1bdf5525d671a3ab546705664210192bf7ab8fe71a00982394e7f82bb87371f5` |
| `ForeverDB/ForeverDB_7.lua` | 1190870 | `c4a114c40497a02a83f36b6930613c37005bf6c2b6ed0443cf28dbcb9ff98346` | `c4a114c40497a02a83f36b6930613c37005bf6c2b6ed0443cf28dbcb9ff98346` |
| `ForeverDB/ForeverDB_API.lua` | 15072 | `c9c1a7616398feba7c68fc9f12b8bd44e8aa73a9cc8b6dfa71aa98aa1baf442e` | `c9c1a7616398feba7c68fc9f12b8bd44e8aa73a9cc8b6dfa71aa98aa1baf442e` |

URLs: `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB.toc`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB_2.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB_3.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB_4.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB_5.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB_6.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB_7.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/07f45e85cb67c359ed5701ed93ae4e23e2bae4fa/ForeverDB/ForeverDB_API.lua`
