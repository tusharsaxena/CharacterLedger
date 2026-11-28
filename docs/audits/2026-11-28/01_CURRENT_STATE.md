# 01 — Current state: Ka0s Character Ledger

Second standards audit of this repo. The first, `docs/audits/2026-11-10/`, ran when the addon was
named Ka0s Skill Master and assigned the prefix **`SM-`**. The addon was renamed to Ka0s Character
Ledger on 2026-11-28 (commit `1fe01ec`, CL-01, issue #8). **The prefix stays `SM-`**, because
`AUDIT.md` makes deviation IDs stable across runs ("a deviation that persists keeps its ID") and
several findings here carry over from the first run. Commit subjects now use `CL-` for work items.
That is a separate namespace and it does not collide with this one.

## Run metadata

| Item | Value |
|---|---|
| Repo | `CharacterLedger`, branch `chore/2026-11-28-audit-review`, HEAD `d1662bd`, clean tree (`git status --porcelain` empty at the start of the run) |
| Run date | 2026-11-28 |
| Kind | **Addon.** `dev-copilot-profile` printed `profile=wow`, `kind=addon` (reason `toc:## Interface`). The table agrees: there is a root `CharacterLedger.toc` and an addon-table row in `ADDONS.md` (see *Roster* below). The whole addon rule set and the whole `AUDIT.md` playbook apply. |
| Standard | **v2.122.0 (2026-11-28)**, the header of `standards/STANDARDS.md` |
| Standard source | **Network fetch** from `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master`: `AUDIT.md`, `standards/STANDARDS.md`, the 32 section files its Sections list links, and `standards/ADDONS.md`. The sibling `../WowAddonStandards` was **not** used. It is clean, but its HEAD `b83f039` is not `origin/master` (`1647801`, "v2.122.0, seed bundles frozen"), so it fails the sibling-currency check. The sibling was used only to read the frozen `v2.117.0` tag of `forever-quirks.md` for the vendored-block comparison (SM-13). |
| Playbook | `AUDIT.md` (1807 lines), read in full |
| Concurrent work | A `dev-copilot:review` pass was writing `docs/reviews/2026-11-28/` in the same tree during this run. This audit did not read or touch that folder. |

## Roster (clients)

`ADDONS.md:37` (fetched) is the row for this repo:
`| Ka0s Skill Master | ../../SkillMaster/ | https://github.com/tusharsaxena/SkillMaster | Forever | Enabled · Locked · Test mode · Sim mode · Show window (the skills window) · Journal | test | next to Test mode |`.
The Clients value **`Forever`** is still correct. The name, the path and the URL predate the rename,
and the launcher parenthesis disagrees with the code (SM-18, an upstream fix).

## Snapshot, section by section

### Layout (layout)
- The modular tree is `core/`, `defaults/`, `locales/`, `modules/`, `settings/`, `media/logos/`, `tests/` and `libs/`, plus `tools/` (the seed validator and the trainer probe) and a root `Bindings.xml`.
- Authored-Lua census (the `layout-§1` denominator `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`): **208 files, 51,685 lines** (the last audit had 120). Nothing is over 1500. Three files sit in the 1000–1500 on-notice band: `tests/test_round6.lua` 1471, `modules/Journal.lua` 1445 and `modules/Window.lua` 1004. The hub's `### Files over the 1500-line cap` reads "Nothing is over the cap today." (`docs/ARCHITECTURE.md:578-580`). The kit gate is wired by path (`tests/run.lua:317`).
- Generators sit under `tools/`: `tools/seeds/seeds.py` writes `defaults/TrainerEvidence_Forever.lua`, and `tools/trainer_probe.lua` is offline. Both are `.pkgmeta`-ignored (`tools`), and neither is in the TOC.
- `media/` holds only `logos/`. `characterledger.logo.128.tga` reads TGA type 2, 128x128, 32 bpp (header bytes).

### TOC (toc-file, clients)
- `CharacterLedger.toc:1-3`: `## Interface: 16001`, `## AllowLoadGameType: camelot`, `## ExcludeLoadGameType: standard`. This is the exact Forever block of clients-§9 and toc-file-§3.
- The title is `Ka0s Character Ledger`. `## IconTexture` names `media\logos\characterledger.logo.128.tga` (`:8`). `X-Curse-Project-ID` is absent, and a not-published comment sits in its place (`:15`). That is compliant.
- LibKa0s is listed once, as `libs\LibKa0s\LibKa0s.xml` (`:30`). Load-bearing lines are annotated, and the `# Core` group opens with "Conventional unless marked LOAD-BEARING". That closes SM-09.

### Clients (clients-§9, §10, §11)
- Roster `Forever`, and the TOC matches. The client-read grep over `core modules settings defaults locales` has one hit, `modules/Probe.lua:187` `GetBuildInfo()`, which reports the build and decides nothing.
- The `ForeverDB` read grep is empty. `defaults/TrainerEvidence_Forever.lua:8` states "Our own record ids only: no ForeverDB row (GPL-3.0) is copied."
- The seed bundles are `docs/seed-research/2026-11-{15,25,27}-forever/`. Their `raw/` folders hold wago DB2 CSVs, not ForeverDB files. This meets the clients-§10 SHOULD.
- The suite is pinned to Forever (`tests/client_pin.lua`). The smoke file carries SM-LOAD-2, the not-listed-on-Retail check (`docs/smoke-tests.md:30`).

### Libraries (library-stack)
- `CLAUDE.md:42`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.117.0 (MIT).`. Line `:43` declares 27 icons, and `:44` reads `LibKa0s sounds: none.`
- `diff -r` against `v1.117.0`, archived from `../LibKa0s`, is empty outside `media/icons/` and `media/sounds/` for the ship folder, and fully empty for `testkit/` against `tests/_kit/`. Under `media/icons/` the folder holds exactly the 27 declared icons plus the two set licenses. Under `media/sounds/` the only line is `Only in <tag>/media/sounds: callout`, which matches `none`.
- The kit is revision 65 (`tests/_kit/framework.lua:20`).
- The README carries neither the provenance line nor a library inventory. Its badge is the bare `![Standard](…)` (`README.md:5`).

### Patterns: namespace, AceAddon, bus, schema (architecture)
- Bus: thirteen messages declared once through `Bus.Catalog` (`core/Bus.lua`). Every tail is PascalCase, and no literal appears at a call site.
- Schema: one seam, `NS.SetByPath = S.Set` (`settings/Schema.lua:212`). **SM-01 is closed.** Block dock and collapse writes now arrive through the seam. `B.StoreDocked` / `B.StoreCollapsed` are the rows' own `set` (`modules/Blocks.lua:163-189`), and the row menu's hide writes `NS.SetByPath` (`modules/Interact.lua:199-203`, `modules/Blocks.lua:406-410`).
- Named non-setting state is named in `docs/schema.md:248-262`, with every writer. The hub's own copy of that list is stale and disagrees with `schema.md` (SM-14).

### SavedVariables (savedvariables)
- The SavedVariables are `CharacterLedgerDB` and `CharacterLedgerPerfDB` (TOC `:9`). They were renamed from `SkillMasterDB` by CL-01, with no import from the old name (SM-19, Info, unpublished).
- The runner is `NS.RunMigrations` (`core/Database.lua`). Steps run past `17 → 18` (`docs/schema.md:285`).

### Settings panel (options-ui, skinning)
- The `LibKa0s-Options-1.0` descriptor passes `addonName = addonName` (`settings/OptionsSetup.lua:150`). Master controls are composed by `H.MasterControls` (`settings/General.lua:43`). The Keybindings tab is last and gets `NS.BINDINGS` (`:152`).
- Skins are adopted: `core/SkinSetup.lua` carries the picker `preview` spec (`:153`). There are no `EllesmereUIDB`, `stockDefault` or `LSM30_` hits.
- `Kit.skinSwitch.surfaces` (`tests/run.lua:94-`) declares 12 surfaces. The Bars page's preview, which SM-03 named, was removed in owner round 4 (`settings/Bars.lua:3`), and the two broker-tooltip styles and the row tooltip's bar are now declared. **SM-03 is closed.**

### Slash (slash-commands)
- `/cl` and `/characterledger` (`settings/Slash.lua:157-158`) run on one LibKa0s-Slash dispatcher over 29 `COMMANDS` rows.
- The disabled surface is pinned by `tests/test_disabled.lua` steps 1–10. The only gap is step 8's binding coverage (SM-02).

### Disabled state (slash-commands-§7)
- There is one latch with two holds (`core/LifecycleSetup.lua:59-66`). Perf hands that same latch to `LibKa0s-Perf-1.0` (`core/PerfSetup.lua:41`).
- `NS.StandDown` (`core/CharacterLedger.lua:92-112`) runs `addon:UnregisterAllEvents()`, `NS.UnitEvents.StandDown()`, `addon:CancelAllTimers()` and `NS.BusStandDown()`.
- Registration census over the TOC load list (104 authored `.lua`): every registration is on the addon object, on the one unit-event frame, or on a tracked bus target (`NS.NewBusTarget`). Step 3 of the suite asserts the set empty after the disable, and it is green.

### Launcher (launcher)
- There is one LibKa0s-Launcher object (`core/LauncherSetup.lua:45-81`). Its label is `NS.Constants.BRAND` ("Ka0s Character Ledger", `core/Constants.lua:8`). The descriptor passes `isLocked`, `isTestMode`, `isSimMode` and `isWindowShown`, plus one `extraEntries` row (Journal).
- The six `NewDataObject` objects in `modules/Broker.lua:673` are the display feeds, not launchers.

### Debug (debug-logging)
- There is one `diagnostics` `COMMANDS` row (`settings/Slash.lua:74`). The DebugLog stub answers the `diagnostics` word (`core/DebugLogSetup.lua:74`). No `diag` / `dump` / `dx` alias exists.

### Tests and lint (testing, lint)
- `luacheck .`, bounded: **0 warnings / 0 errors in 208 files**. `exclude_files` narrows to `libs/`, the frozen doc stores, `_dev/` and `tests/_kit/` (`.luacheckrc:6`). `files["tests/"]` carries the harness globals (`:84`).
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`, bounded: **1085 passed, 0 failed, 1 skipped, 1086 total**. The skip is the kit's declared diagnostics opt-out case. The README badge reads 1085/1085, and the inventory total `docs/test-cases.md:1486` reads 1085.
- The seed tool's tests: `python3 -m pytest -q -p no:cacheprovider tools/seeds` gives **26 passed**.

### Performance (performance)
- Six declared buckets (`core/PerfSetup.lua:31-38`): `windowRender`, `detachedRender`, `skillScan`, `statScan`, `bonusRefresh` and `statisticsRead`. The reputation and currency reads are unbracketed (SM-06, narrowed).

### Complexity (automated-tests)
- The sighted run (`run-automated-tests.sh --suite complexity --no-bundle`) reads **15 warnings, 40,902 NLOC / 5,777 functions, max CCN 25, 3 band files, blindFiles 0, crashedFiles 0**. The runner says the newest bundle, `20261110-063942`, measured `21b1936`, **278 commits behind HEAD**. `RESULTS.md`'s watch list still shows that run: max CCN 15, 0 warned (SM-10).

### Packaging (packaging)
- `.pkgmeta` has `package-as: CharacterLedger` and no `externals:`. Checks (a), (b) and (c) print only `UNACCOUNTED — .git`, which the playbook exempts.

### `.gitattributes` (line-endings)
- The pin is `* text=auto eol=crlf` (`:26`), with `*.sh text eol=lf` (`:36`), `*.py text eol=lf` (`:37`) and 20 `binary` lines. The body is byte-identical to the canonical 84-line client-bound file, with no tail.
- The working-tree straggler count is **0**. The gate is wired (`tests/run.lua:315`, `test_eol`).

### Root docs (documentation-§1/§2/§7)
- `README.md` has no logo image, no numbered list, no font text and no library inventory. It carries `## Reporting a bug` between Troubleshooting and Issues (`:73`). `/cl skin` is named in Usage, and `## Credits` names Open Iconic and Phosphor. There is still no `## Screenshots` section (SM-07).
- `CLAUDE.md` is the stub plus `## Standards compliance (read first)`, the provenance line and the icons and sounds lines.

### `docs/` (documentation-§3)
- Tier 1 is complete. On Tier 2: `slash-dispatch.md` (29 commands), `forever-quirks.md` (Clients Forever), `compat-layer.md` (40 shims by the §3 grep), `message-bus.md` (13 messages), `profiles.md`, `debug.md`, `known-limitations.md` (172 lines) and `perf-analysis/README.md` are present. `midnight-quirks.md` and `taint.md` are rightly *Not applicable*: Clients is Forever, and Taint Notes runs 52 lines.
- The `## Documentation map` has four tables. All 21 live `.md` files are registered exactly once and no row dangles. The frozen stores are named once in prose, including the repo's own `docs/trainer-probe/` and the v2.122.0 `docs/seed-research/`.
- **The hub has grown from 281 to 580 lines** since the last audit (SM-15). Settings Schema runs 165 lines and Module Map 94, and a non-mandated `## Tooltip placement` section runs 76 lines with `### Trainer data provenance` nested under it.
- **The vendored Forever catalog was edited inside its markers** by the rename (SM-13).
- **`## Documented deviations` has 11 rows, but blank lines split the table** (SM-16).

### Register and issue store (audit-review-history)
- **Register:** 11 rows. Each trigger was evaluated (`03_EVIDENCE.md` E-REG), and none of them has fired. Three hygiene defects are filed (SM-17): one row whose rule changed in v2.116.0, one row citing an issue that was never filed, and two Rule cells not in `filename-§N` form.
- **Issues** (`gh issue list --state all --limit 200 --json …`): 12 issues. #5 is `state:will-not-do` (adopt LibKa0s-Callout). It owes no register row, because library-stack-§7 says Callout "is adopted on each addon's own schedule, and this standard requires it of none". Three label strays are not deviations: #9 is closed but carries `state:triaged`, and #1 and #4 have no `state:` or `severity:` label. There is no `docs/pending/` and no `[status]` title prefix.
- **Re-vendor bundles:** 11 tags vendored since the store's horizon (2026-11-14), and 11 recorded. None is unrecorded.

## Status of the 2026-11-10 findings

| ID | Then | Now |
|---|---|---|
| SM-01 (+01a, 01b) | Low, MUST | **Closed.** The writers now go through the seam. |
| SM-02 | Low, MUST | **Open, narrowed** to step 8's five family-window bindings |
| SM-03 | Low, MUST | **Closed.** The missing surfaces are declared or removed. |
| SM-04 | Low, SHOULD | **Open, changed.** Five present-tense `path:line` citations, all five rotted |
| SM-05 | Low, MUST | **Closed.** `PLAYER_EQUIPMENT_CHANGED` is in Event Subscriptions. |
| SM-06 | Low, SHOULD | **Open, narrowed** to the reputation and currency reads |
| SM-07 | Low, SHOULD | **Open**, unchanged |
| SM-08 | Low, SHOULD | **Open**, unchanged (owner's option) |
| SM-09 | Low, SHOULD | **Closed.** A group-level "Conventional unless marked" note was added. |
| SM-10 | Info | **Open, regraded Low.** The record is 278 commits stale, and the sighted run now finds 15 warnings. |
| SM-11 | Info | **Open**, unchanged |
| SM-12 | Info | **Closed.** The probe reads `NS.PerfEncodeJSON` through `core/PerfSetup.lua` (`modules/Probe.lua:228`). |
