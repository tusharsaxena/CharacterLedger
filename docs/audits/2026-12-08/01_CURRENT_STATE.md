# 01 — Current state: Ka0s Character Ledger

Audit run **2026-12-08**, frozen. Read-only: nothing outside this folder was written.

## How this run was set up

| Item | Value |
|---|---|
| Repository | `CharacterLedger`, branch `feat/2026-12-08-collection-sweep`, HEAD `80bf6c1` (clean tree) |
| Kind | **Addon**. `dev-copilot-profile` reported `profile=wow`, `kind=addon` (`reason=toc:## Interface`). The roster agrees: `standards/ADDONS.md:37` lists Ka0s Character Ledger in the addons table. Rule set used: every section of the standard plus the `anti-patterns` list. |
| Standard | **v2.127.0 (2026-12-07)**, read from the sibling checkout `../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. All three sibling checks passed: `git status --porcelain` printed nothing, and `rev-parse HEAD` equals `ls-remote origin refs/heads/master` (`969d90b…`). No network copy was fetched, so there was no third diff to run. |
| Playbook | `AUDIT.md` at the same commit. |
| Prior runs | `docs/audits/2026-11-10/` and `docs/audits/2026-11-28/` (v2.122.0). The ID prefix **`SM-`** is kept, and new IDs continue from SM-19. |
| Roster row | Clients **`Forever`**. Launcher menu entries: `Enabled · Locked · Test mode · Sim mode · Show window (the Professions window) · Journal`. Skin picker preview: `test`. |

## Gates measured this run (commands and output are in `03_EVIDENCE.md`)

| Check | Result |
|---|---|
| `ka0s-bounded luacheck .` | **0 warnings / 0 errors in 213 files.** The top-level `ignore` hides 137 `212/self` warnings in 32 files (SM-25). |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | **1205 passed, 0 failed, 1 skipped (1206)**, exit 0 |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 35 passed |
| Complexity suite, run verbatim with `--no-bundle` | pass. **1 warning (max CCN 16)**, 6357 functions, 44987 NLOC. The runner reports the newest bundle as 49 commits behind HEAD (SM-10). |
| `diff -r` LibKa0s v1.124.1 ship folder against `libs/LibKa0s` | empty outside `media/icons/` and `media/sounds/`. Only the `Only in <source>` lines for undeclared icons and for the `callout` voice pack (sounds `none`). |
| `diff -r` LibKa0s v1.124.1 `testkit/` against `tests/_kit` | empty. `Kit.VERSION = 68`. |
| Line endings (e) | **0** of 754 tracked files disagree with the pin |
| `.pkgmeta` checks (a)/(b)/(c) | (a) prints `NOT IGNORED — CLAUDE.md` and `NOT IGNORED — DEPENDENCIES.md` (SM-26). (b) and (c) print nothing. |
| Re-vendor store | 14 tags vendored since the 2026-11-14 horizon, and all 14 are recorded |

## Snapshot, section by section

### Layout, TOC, Bindings
- The layout is `core/ defaults/ modules/ settings/ locales/` with vendored `libs/`. The TOC is `CharacterLedger.toc`. There are 213 tracked authored `.lua` files (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`).
- TOC: `## Interface: 16001`, `## AllowLoadGameType: camelot`, `## ExcludeLoadGameType: standard` (clients-§9, toc-file-§3). `## IconTexture` points at `media/logos/characterledger.logo.128.tga`, whose TGA header reads type 2, 128×128, 32 bpp. `# X-Curse-Project-ID: not published on CurseForge yet` is the compliant unpublished comment. `## X-Standard` is present. LibKa0s loads as the one aggregate `libs\LibKa0s\LibKa0s.xml` line after Ace3. Load-bearing positions are annotated, and `test_toc_paths` is declared and green.
- `Bindings.xml` sits at the root with seven `CLICK …:LeftButton` lines, each `category="BINDING_HEADER_CHARACTERLEDGER"`. It carries no Lua, the TOC does not list it, and `.pkgmeta` does not ignore it.
- **Census:** `docs/ARCHITECTURE.md` → `### Files over the 1500-line cap` says nothing is over the cap and names five files in the 1000–1500 band. That matches the tree: 1008, 1087, 1219, 1458 and 1487 lines.

### Libraries
- **Provenance:** root `CLAUDE.md:43` reads `Bundles [LibKa0s](…) v1.124.1 (MIT).` and is followed directly by the `LibKa0s icons:` line (27 names) and `LibKa0s sounds: none.` `README.md` carries no provenance line and no library inventory.
- **Icon subset:** `libs/LibKa0s/media/icons/` holds exactly the 27 declared `.tga` files, plus `CREDITS.txt`, `LICENSE-open-iconic.txt` and `phosphor/LICENSE-phosphor.txt`. The sounds folder is empty, as `none` requires.
- **Shared subsystems are consumed, not hand-rolled.** There is one setup file per major, each with a `LibStub(…, true)` lookup and a degradation stub: `core/{Media,Env,Core,Skin,Bus,Pool,Widgets,Lifecycle,Perf,DebugLog,Launcher,Sim,UnitEvents}Setup.lua`, `settings/{Schema,Slash,OptionsSetup}.lua`. `tests/test_surface_parity.lua` holds each stub to its live major with `Kit.assertSurfaceParity`, and it is green. The Perf stub (`core/PerfSetup.lua:11-19`) answers every member the load list reaches: `on`, `Note`, `OnCommand`.

### Architecture, bus, events
- NS is promoted to the AceAddon (`core/CharacterLedger.lua:8`). The bus has 13 messages declared once in `core/Bus.lua` (PascalCase tails), with no call-site literals.
- Events go through `NS.SafeRegisterEvent`. The player's `UNIT_*` events sit on the one unit-filter frame `NS.UnitEvents` (events-frames-taint-§1 carve-out).
- **Hooks (events-frames-taint-§9).** Every `HookScript` targets an addon-owned frame, `GameTooltip`, or a panel frame behind a `type(f.HookScript)` guard. This run pinned the two Blizzard panel frames that the 2026-11-28 run left unverified: `ReputationFrame` (`wow-ui-source@e52e9b1:Interface/AddOns/Blizzard_UIPanels_Game/Camelot/ReputationFrame.xml:197`) and `TokenFrame` (`…/Blizzard_TokenUI/Camelot/Blizzard_TokenUI.xml:160`), on Gethe/wow-ui-source branch `forever`.
- **Calls into Blizzard handlers (events-frames-taint-§10):** see SM-20.
- **Chat sent as the player (events-frames-taint-§11):** there is no `SendChatMessage` call. The only `macrotext` is `/click CharacterMicroButton` (`modules/SecureOverlay.lua:138`), which clicks a button and sends no chat, so §11 does not apply.

### The disabled state (slash-commands-§7)
- There is one latch, `LibKa0s-Lifecycle-1.0`, with two holds (`core/LifecycleSetup.lua`). The perf harness shares it (`core/PerfSetup.lua`, `lifecycle = NS.Lifecycle`).
- `NS.StandDown` (`core/CharacterLedger.lua:92-112`) hides every surface and calls `UnregisterAllEvents`, `NS.UnitEvents.StandDown`, `CancelAllTimers` and `NS.BusStandDown`. AceDB's profile callbacks are the sanctioned survivors (`core/CharacterLedger.lua:165-176`). There is no `C_Timer.After` anywhere in the load list.
- **The survivors that are not compliant:** two un-undoable `HookScript` bodies on Blizzard panels do not gate on the latch (SM-24).
- `tests/test_disabled.lua` covers all ten steps. Steps 3, 6 and 10 carry `-- red under:` comments. Step 6 asserts that each fire reached a handler (`:147-148`). Step 8 now presses all seven bindings (`:229-241`, `:282-303`), so SM-02 is closed.

### Settings, slash, launcher
- One schema drives the panel and the CLI: `settings/Schema.lua`, on LibKa0s-Schema-1.0, with the single seam `NS.SetByPath`. `NS.COMMANDS` holds 29 rows (`settings/Slash.lua:31-79`). `probe` is a top-level verb that reports through `D:Report` (`modules/Probe.lua:234`) and stores nothing, so it is compliant with v2.127.0's probe clause. `enable` and `disable` write `enabled` through the seam.
- Master controls are composed by `H.MasterControls` (`settings/General.lua:43`), with the Sim mode pair.
- **Launcher:** one object through LibKa0s-Launcher-1.0 (`core/LauncherSetup.lua:45-80`). The label is the brand, the toggles run the verbs' handlers, and the one `extraEntries` row is the Journal. All of this matches the roster column.
- The skin picker's preview mode is `test`, which matches the roster.

### Debug, performance, tests
- The DebugLog descriptor and its stub, including `Report`, `RunDiagnostics` and the four gates (`core/DebugLogSetup.lua`). `diagnostics` exists in both forms.
- Perf declares 8 buckets (`core/PerfSetup.lua:30-44`). `repRead` and `currencyRead` are now bracketed (`modules/RepData.lua:187-193`, `modules/CurrencyData.lua:177-183`), so SM-06 is closed.
- The suite runs pinned to Forever (`tests/client_pin.lua`). The kit gates declared are `test_eol`, `test_prose`, `test_layout_cap`, `test_lizard_sighted`, `test_skin_values`, `test_skin_switch`, `test_client_globals` and `test_toc_paths` (`tests/run.lua:391-399`).

### Packaging, line endings, lint
- `.gitattributes` is the client-bound canonical body, byte-identical to it over all 84 lines (`* text=auto eol=crlf`, both carve-outs, 20 `binary` lines). Its pin is `* text=auto eol=crlf`.
- `.pkgmeta`: no `externals:`. The ignore list lacks `CLAUDE.md` and `DEPENDENCIES.md` (SM-26).
- `.luacheckrc` excludes only vendored and frozen trees (`tests/_kit/`, not `tests/`). It also carries a top-level `ignore` (SM-25).

### Root docs and `docs/`
- `README.md`: bare `![Standard](…)` badge, no logo, no numbered list, no library inventory and no font credit. It names `/cl skin`. `## Reporting a bug` sits between Troubleshooting and Issues. Credits name Open Iconic and Phosphor. There is no `## Screenshots` (SM-07, issue #13). The TOC and README versions agree at 0.1.0, so SM-11 is closed.
- `docs/ARCHITECTURE.md` is 313 lines (580 at the last run) and has all ten mandated sections. No mandated section is past about 60 lines (Taint Notes 52, Module Map 55, Event Subscriptions 47). The map has four tables and registers all 24 live docs once. Its two N/A rows (`midnight-quirks.md`, `taint.md`) are not dangling.
- **Tier 1:** all six present. **Tier 2:** `slash-dispatch`, `forever-quirks`, `debug`, `profiles`, `perf-analysis/README`, `compat-layer` (40 shims, re-counted with documentation-§3's grep), `message-bus` (13) and `known-limitations` are present. `midnight-quirks` is correctly *Not applicable* (Clients `Forever`). `taint` is correctly *Not applicable* (52 lines). **`forever-probes.md` is owed and absent** (SM-21).
- `docs/forever-quirks.md` holds the vendored block stamped `v2.127.0`. With CR stripped it is byte-identical to `standards/standards/forever-quirks.md` at the audited commit, so SM-13 is closed.
- **Retired names:** no `midnight-quirks.md`, `complexity.md`, `perf-runs/`, `file-index.md`, `conventions.md` or `docs/pending/`.

### Register and issue store
- **The register** (`docs/ARCHITECTURE.md:294-306`) has 9 rows. The table is contiguous (SM-16 closed), every Rule cell is `filename-§N` or a bare unnumbered filename (SM-17 closed), and the stale `options-ui-§16` and `standalone-windows (Title-bar controls)` rows are gone. Re-check triggers are evaluated in `03_EVIDENCE.md` E-REG. One has fired (SM-23).
- **Issues** (`gh issue list --state all`): 20 issues. There is no `[status]` title prefix. Four are closed `state:will-not-do` (#5, #14, #15, #16), and all four are optional-adoption declines that need no register row (below). Label strays, which are not deviations: #9 and #17 are closed while carrying `state:triaged`, and #1 and #4 are closed with no `state:` label.

## Adoption declines, collated

This list gathers every LibKa0s adoption the addon has declined, in one place for the owner's later
review. No issue is filed for any of them. They are all **optional**: the standard requires none of
these surfaces of this addon. A decline is therefore not a deviation, and none of them owes a
`## Documented deviations` row.

| Surface (LibKa0s) | Where it is recorded | Decision and premise | Re-open when |
|---|---|---|---|
| `LibKa0s-Callout-1.0` (center-screen call-out) | issue #5, `state:will-not-do` | declined; Callout is required of no addon | the addon gains a center-screen notice |
| `dash` icon (Media minor 14, v1.120.0) for the Journal's unknown-stat cells | issue #14; `docs/revendor/2026-11-28-v1.120.0/` | never: a text em dash already takes the cell's font and disabled color | a Journal column becomes an icon column |
| `Sim:Cover` (Sim minor 6, v1.120.0) | issue #15; same bundle | never on the present premise: every simulated read already goes through `NS.Compat` | the addon adopts Verdict, or a major hands it a read table |
| `LibKa0s-Verdict-1.0` (v1.120.0) | issue #16; same bundle | never (structural): the addon judges no item | the scope grows to judging items |
| tooltip-placeor, snapnearest (v1.124.0) | `docs/revendor/2026-12-01-v1.124.0/05_SUMMARY.md` | dropped by discovery as no win, not formally declined | a later re-vendor re-rates them |

The v1.124.1 re-vendor declined nothing (`docs/revendor/2026-12-02-v1.124.1/05_SUMMARY.md`: "Nothing adopted, nothing declined, no issue filed").

The four owed-at-adoption surfaces are all adopted, so none is listed as owed. LibKa0s#79: `D:Report`, at `modules/Probe.lua:234`. LibKa0s#86: `HeaderButtons`, at `modules/Chrome.lua:641` (`NS.Widgets.HeaderButtons(frame, full)`) and `modules/Detached.lua:192`. LibKa0s#87: `Sim.Sample`, at `modules/Preview.lua:35` and per `docs/ARCHITECTURE.md:31`. LibKa0s#92: `LibKa0s-Tooltip-1.0`, read at call time by `NS.Chrome`'s placers, `modules/Chrome.lua:271-282`.

## Status of the 2026-11-28 findings

| ID | Status today |
|---|---|
| SM-02 | **Closed.** Step 8 presses all seven bindings. |
| SM-04 | Recurs, narrowed to 1 citation (`DEPENDENCIES.md:32`). |
| SM-06 | **Closed.** `repRead` and `currencyRead` are declared and bracketed. |
| SM-07 | Recurs (issue #13 open). |
| SM-08 | **Closed as history.** v2.127.0 reports a mismatched pair once, and this pair was reported on 2026-11-10 and 2026-11-28 (documentation-§3). New pairs are SM-22. |
| SM-10 | Recurs, changed (see SM-10). |
| SM-11 | **Closed.** TOC and README are both 0.1.0. |
| SM-13, 13a, 13b | **Closed.** The block is byte-identical, the links resolve, and the titles are renamed. |
| SM-14, SM-15, SM-16, SM-17 | **Closed.** The hub is trimmed to 313 lines, names live in `schema.md` alone, the register table is contiguous, and the rows and cells are fixed. |
| SM-18 | **Closed upstream.** `ADDONS.md:37` names Ka0s Character Ledger and "(the Professions window)". |
| SM-19 | Recurs, Info. |
