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

ForeverDB's data is GPL-3.0, so this bundle keeps no raw rows: only the pin below, the per-id verdicts in `candidates.json` (`foreverdb.verdicts`) and the flags. A replay re-fetches the pinned tag, which is immutable, through dev-copilot's `scripts/foreverdb.py fetch --tag v2026.12.31.377 --date <date>`.

- Repository: https://github.com/foreverfraddons/forever-db
- Tag: `v2026.12.31.377`, commit `33ab830775e5a520fde133d48256d318fd624afb` (TOC `## Version` 2026.12.31.377; meta.build 2026-12-31, meta.hash `84e553e99bcaacdb`)
- Fetched: 2026-12-31, from github
- Helper: dev-copilot 3.2.0, scripts/foreverdb.py at 9221c9e
- Spot tolerance: 1.0 map-% (the trainer probe's)

| File | Bytes | sha256 (as fetched) | sha256 (LF) |
| --- | --- | --- | --- |
| `ForeverDB/ForeverDB.toc` | 790 | `c7fdeba5cea85ac0419ad70e526b473e2773e140951ab0db90b4174699839d6f` | `c7fdeba5cea85ac0419ad70e526b473e2773e140951ab0db90b4174699839d6f` |
| `ForeverDB/ForeverDB.lua` | 3460519 | `57618b2f7af1a6e690d81eb170c5307089cf07f25f6fb0ba469af5e7a9fccd13` | `57618b2f7af1a6e690d81eb170c5307089cf07f25f6fb0ba469af5e7a9fccd13` |
| `ForeverDB/ForeverDB_2.lua` | 3285954 | `d23e00a471487e2030f6ab4edbad67334acb35557ebe7c988e076a426fccc6d2` | `d23e00a471487e2030f6ab4edbad67334acb35557ebe7c988e076a426fccc6d2` |
| `ForeverDB/ForeverDB_3.lua` | 3212965 | `63c99077a0db45e27eea182acbc6f776bbbf01d797eeedeed939cca506591042` | `63c99077a0db45e27eea182acbc6f776bbbf01d797eeedeed939cca506591042` |
| `ForeverDB/ForeverDB_4.lua` | 3266052 | `902be98784ee5c321259b538b23b8edc3b69db8340edd682e73f285098542fad` | `902be98784ee5c321259b538b23b8edc3b69db8340edd682e73f285098542fad` |
| `ForeverDB/ForeverDB_5.lua` | 3460233 | `5e3f01c5f97a86e21c9fd972f4585976083a01f27223685ab6a4e0dcfadda7db` | `5e3f01c5f97a86e21c9fd972f4585976083a01f27223685ab6a4e0dcfadda7db` |
| `ForeverDB/ForeverDB_6.lua` | 2677754 | `109324787a5ad174c152774b7fae08ba2f3f0a859b17cce9be0b87b88a1cac3a` | `109324787a5ad174c152774b7fae08ba2f3f0a859b17cce9be0b87b88a1cac3a` |
| `ForeverDB/ForeverDB_7.lua` | 1250278 | `cddc69351ca1e7b5be37c2d752fe5968fd944bc2fcd5d938a36788ba21b91cbd` | `cddc69351ca1e7b5be37c2d752fe5968fd944bc2fcd5d938a36788ba21b91cbd` |
| `ForeverDB/ForeverDB_API.lua` | 15072 | `c9c1a7616398feba7c68fc9f12b8bd44e8aa73a9cc8b6dfa71aa98aa1baf442e` | `c9c1a7616398feba7c68fc9f12b8bd44e8aa73a9cc8b6dfa71aa98aa1baf442e` |

URLs: `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB.toc`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB_2.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB_3.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB_4.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB_5.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB_6.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB_7.lua`, `https://raw.githubusercontent.com/foreverfraddons/forever-db/33ab830775e5a520fde133d48256d318fd624afb/ForeverDB/ForeverDB_API.lua`
