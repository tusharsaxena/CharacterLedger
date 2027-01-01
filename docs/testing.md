# Testing — Ka0s Character Ledger

## The headless suite

```sh
KA0S_KIT_CLIENT=forever lua tests/run.lua              # serial
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto  # the same suites in parallel shards (below)
KA0S_KIT_CLIENT=forever lua tests/run.lua --list       # the case inventory, written to docs/test-cases.md
```

**Forever profile only** (clients-§6, clients-§9): this is a `Forever` addon, so every run, the
commit gate included, sets `KA0S_KIT_CLIENT=forever`, as the standard writes the commands. The
suite is also pinned: `tests/client_pin.lua` wraps the kit Loader's `MockClient.apply` so every mock
set defaults to the Forever profile, and `tests/run.lua`, `tests/perf.lua` and
`tests/degraded_env.lua` call it right after loading the kit. A bare `lua tests/run.lua` or
`tests/_kit/run-automated-tests.sh` therefore runs as Forever too, and `KA0S_KIT_CLIENT=retail`
raises: a Retail run tests a client the addon does not ship on. The kit is not edited.

The harness is the vendored LibKa0s testkit in `tests/_kit/`, kit revision 84 (`Kit.VERSION`, vendored
with LibKa0s v1.152.0; never edited: a kit problem is fixed upstream and re-vendored). `tests/run.lua` loads `libs/LibKa0s/LibKa0s.xml`'s files and the TOC's
files into one mocked environment, runs `OnInitialize`, and declares every suite: the addon's own
under `tests/` and the kit's (`test_eol`, `test_prose`, `test_layout_cap`, `test_diagnostics_contract`,
`test_lizard_sighted`, `test_skin_values`, `test_skin_switch`, `test_client_globals`, and since kit
revision 68 `test_toc_paths`: every `core/`, `modules/` or `settings/` path a TOC comment names exists;
since kit revision 78 `test_foreverdb_loads`: no addon file loads ForeverDB itself) by
directory. As measured on 2026-12-31 the suite runs 1521 passed, 0 failed, 1 skipped (1522 in all), 1521 being the
[test-cases.md](test-cases.md) Total.
`tests/wow_mock.lua` is a thin extender over the kit's base mock; its `time` never goes back, so a machine clock
set back in the middle of a run cannot make a new log row older than its session (`test_sim` pins it). Three suites are named by the
rules that mandate them: `test_surface_parity` (testing-§8, every degradation stub against a real
library-absent load from `tests/degraded_env.lua`), `test_vendor_sync` (testing-§11, delegating to the
kit) and `test_disabled` (slash-commands-§7's ten steps). `test_m5_leftovers` holds the M5 closing
cases, among them the display-glyph guard (`Kit.assertDisplayGlyphs` over `modules/`, `settings/`,
`locales/`, `core/` and `defaults/`: no string literal carries a character a shipped skin face cannot
draw) and the profile pin's own cases.

`test_testsim` pins the 2026-12-09 test and sim mode re-look (`docs/test-sim/2026-12-09/`), one case or more
per fix by its ID: Reset all settings ending test mode, the pinned step panel, the strips on the detached,
merged, Journal and tooltip surfaces and on the sample arrow, the toasts' TEST and SIM tags, the sample's Forever ids, the states it
was missing, `/cl test empty` and the trip's new steps. Its `testsim 12-14` cases pin the 2026-12-14 re-look
(`docs/test-sim/2026-12-14/`) for the 2026-12-13 batch: a session drawing no live specialization, the sample
Paladin's specializations and the Warrior's weapon skills in the Journal's Alts cells, and `/cl test specs`.
Its `testsim 12-16` cases pin the 2026-12-16 re-look before the release (`docs/test-sim/2026-12-16/`): the
reputation and currency tooltips' session line on the sample's log (TS-1), the weapon table's "Your crit chance" on
the sample's own crit and a session still drawing "Crit chance lost" (TS-2), the Warrior alt's stat cells and their
explanation at level 41 (TS-3), and Bloodsail Buccaneers at war in test mode and a session (TS-4).
Its `testsim 12-31` cases pin the 2026-12-31 re-look (`docs/test-sim/2026-12-31/`): the trip's level-up with its
two weapon gap toasts and no trace of its level after the stop (TS-1), the weapon skill it trains (TS-2), the
statistic it counts where the Statistics window shows it (TS-3), and the toast rows of Settings > Alerts reaching
sample and simulated toasts (TS-4). Its `testsim 12-31b` case pins that day's second run
(`docs/test-sim/2026-12-31-2/`): the sample Rogue's Lockpicking and Poisons in the Alts tab (TS-1).
`test_statmeaning`'s TS-5 case pins a stat row's live explanation in a session, its secret case runs on the kit's
secret simulator (TS-7), and `test_minimize`'s TS-6 cases pin the fold's markers in a session and on every band (since FF-3 the
family windows' and the Journal's word is the library fold's own marker, read through `Fold():Marker()` and
`MarkerShown()`; its FF-3 case pins a mode changed while folded).
`test_fade` (FF-2) pins the fade on each routed family: the Window tab's rows and defaults (Tool window scale among them, resizing the open debug console, LibKa0s#167, its tooltip naming the windows this addon opens, LibKa0s#179), the owner's
config, and each family window, the Journal, the trainer popup, a detached window and a merged window fading in
to its resting alpha, out on hide, logically hidden during the fade-out and reversed by a second show. The kit
runs fades instantly (revision 76, `LIBKA0S_FADE_MODE`); these cases switch to `W.FadeMode("live")`, step with
`W.FadeStep` and restore with `W.FadeMode(nil)`. Its `fade 12-16` case (TS-5 of `docs/test-sim/2026-12-16/`) toggles
test mode under live fades: the main window and the Journal fade in and out, and a second `/cl test` inside the
fade-out reverses both.
`test_statmeaning`'s CL-TIP cases pin the row tooltip's option A layout (the owner's Bows, Ranged Crit and Agility
tooltips line by line, the bar-scale wording per reference kind, a crit chance never under 0%, the click hints and
an alt's stat), and `test_tooltip_fonts` its 310 px least width. Their R8-CL2 cases (owner feedback round 8) pin the roles each
line kind draws in (tokens and size steps), option B's weapon table (the owner's Daggers at level 15, column by
column), a skill's one-line notes and hints, the tree rows' click hints, and the hairline rules, bands and hung
table column on a dressed GameTooltip. Its R8B-CL1 cases (round 8b, the owner's Axes tooltip) sweep every window's
row tooltip, an alt cell's and an unlearned skill's after a weapon tooltip: no line handed over with an empty left
text (the client draws it at no height), the bar up and sized, nothing of the weapon tooltip left over (nor under the
LDB tooltip's Classic style), and the table's same-level column measured clear of the boss column. Its R9-CL2 cases
(round 9) pin the gap around a summary line: the weapon table's cap sentence and Defense's crit-immune defense each
between two spacers, drawn `RT.SPACER_H` high with no rule and put back to auto height for the next owner. Its
R9-CL1 cases pin the round-9 colors ([tooltip-colors.md](tooltip-colors.md)): every heat band at its edges, the
owner's Daggers table label by label and column by column, Defense's rows in the target tint, a stat's rows in the
`you` tint with their chances on the heat scale, each tone's CL token at the owner's color (High Contrast's sub tints
undimmed), and the hung same-level column drawn in its own tone.

`test_flow_report` loads the addon a second time, on mocks of its own whose `geterrorhandler` records,
and opens every tab of every settings page: from LibKa0s v1.130.0 (OptionsFlow minor 4) the flow reports a
row with no `subgroup` that follows a subsection (options-ui-§7), and the kit's mocks define no handler
to hear it. The second load is dropped when the case ends, so the leak gate never counts it.

Shared fixtures beside the suites (not suites themselves): `tests/fixture_windows.lua` (the three skill and stat
windows seen as one, for the cases written before the split), `tests/fixture_ldb_tip.lua` (`T.dressLdbTip()`: the
feed's own Classic tooltip dressed with lines, below), `tests/fixture_icon_widget.lua` and
`tests/fixture_statistics.lua` (SMW-10: the Statistics tab in Forever's shapes with counted calls, a small tree and a
1000-row one, read by `tests/test_statistics.lua` and the `statisticsFullRead` / `statisticsRefresh` scenarios of
`tests/perf.lua`). `tests/perf_budgets.lua` is `tests/perf.lua`'s frame-budget half (performance-§13; its ceilings and
what it measures are in [performance.md](performance.md), *Frame budgets*); it ends by calling
`tests/perf_budgets_scale.lua`, the checks at scale (the Statistics window and the LDB panel at about 1000 rows,
the six-window `LAYOUT_CHANGED` fan-out, test mode's start, the Journal Log at keep = 2000), with its own ceilings.
`tests/test_perf_loads.lua` holds the behavior cases of the perf/loads fixes F1-F9 (PL-R-CharacterLedger), one or
two each, on the same invented fixtures.

`test_debug_trace` pins what `/cl debug on` writes for the addon's flows (DC-1 to DC-21 of
`docs/debug-coverage/2026-12-31/`): which lines come, which stay silent when nothing changed, that a hidden value
is never printed, and that no line's text is built while logging is off. One more case pins DC-1 of that day's second
run (`docs/debug-coverage/2026-12-31-2/`): a stat whose game function raises is named with its error, once.

Several kit suites read `git ls-files`, so a new file must be staged before it is checked.

## Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`) fans the suites out to N child runs, each with `--shard I/N`. Every
shard loads every suite file, so what a suite sets up at load time is there, but runs only its own contiguous slice of
the `suites` list in `tests/run.lua`. `auto` picks N from the machine (capped by its memory), so the slice boundaries
move from one machine and one load to the next, and **every suite stands on its own**: it never leans on state an
earlier suite left behind, and never leaves state that trips a later one. The kit's only hook is `afterSuite`; there is
no before-suite hook, so a suite sets up what it needs in its own cases.

What that means here, each found as a shard-only failure on 2026-12-17:

- The boot runs `OnInitialize` and never `addon:OnEnable`, which registers the launcher object. A case that reads
  it stands the addon up first: `if not NS.Launcher:IsRegistered() then NS.addon:OnEnable() end`.
- The mock has no skill list, no stats and no `GetUnitSpeed`, so the windows draw no block and no header. A case that
  reads a header lays a fixture under `NS.Blocks.source` (`withHeaders` in `test_round8` and `test_sr1`); the sim's
  mount case installs `GetUnitSpeed` for its run. `test_probe` puts back every global its cases install, and
  `test_helpers` its zone, rather than leave a later suite their fake skill list, speed or Feralas.
- The harness's tooltip frame has no lines, so the feed's Classic tooltip lays no chevron, hit or bar on it. A case
  that reads them calls `T.dressLdbTip()` (`tests/fixture_ldb_tip.lua`), as `test_broker` dresses its own.
- A settings page's first show draws it twice (its `OnShow`, then the refresh), and the harness's `ReleaseChildren`
  never marks the first draw's widgets released; `test_template_rows` draws the Broker page once before it counts.

To check one suite alone, run it as its own shard: `KA0S_KIT_CLIENT=forever lua tests/run.lua --shard I/N`, where N is
the number of entries in `suites` in `tests/run.lua` and I the suite's place in it. The gate's `--jobs auto` run is
what catches a new order dependency; a green one proves nothing on its own, since the boundaries move, so after a
fix sweep every I and a few job counts.

## Lint

```sh
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # 0 warnings / 0 errors
```

`tests/` is linted; only `libs/`, `tests/_kit/` and the frozen stores are excluded (`.luacheckrc`). There is no
top-level `ignore` (lint): a receiver a calling convention forces (an Ace callback, a singleton module's colon API, a
fake widget method in a suite) is ignored per file by `212/self` alone, the `FORCED_SELF` list at the end of
`.luacheckrc`, and `tests/test_lintconfig.lua` fails if a top-level or wider ignore comes back.

## The green commit gate

The headless suite serial and at `--jobs auto` and the lint above, plus the seed tool's offline tests (below), green,
before every commit (testing-§4). Nothing else gates a commit.

```sh
KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua --jobs auto
```

```sh
python3 -m pytest -q -p no:cacheprovider tools/seeds   # or: python3 -m unittest discover -s tools/seeds
```

| Suite | What it is | Checkpoint |
|---|---|---|
| lint | `luacheck .` | gates every commit and the tag |
| tests | the headless suite, Forever profile | gates every commit and the tag |
| seeds | `tools/seeds/test_seeds.py` (offline, no network) | gates every commit |
| perf | the offline scenarios (`tests/perf.lua`) | recorded at release; gates the tag only through the release battery |
| complexity | `lizard` over the kit's sighted shadow | recorded at release; the tag needs zero functions above CCN 15 |

The gate as one command: `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded
tests/_kit/run-automated-tests.sh --no-bundle` (all four suites, nothing written; lizard reports no
function above CCN 15). The full four-suite record is `tests/_kit/run-automated-tests.sh --release X.Y.Z` at release
([automated-tests/README.md](automated-tests/README.md)).

## Also

- [test-cases.md](test-cases.md) — the generated inventory, the authoritative pass count behind the
  README's tests badge. Regenerate it, and the badge, whenever the suite changes.
- [smoke-tests.md](smoke-tests.md) — the in-game checks, run by the owner on WoW Forever.
- The trainer probe (GitHub issue #3), `lua tools/trainer_probe.lua <QuestieDB> [--cmangos <dump>]
  [--pfquest <units.lua>] [--methodgg <names.tsv>] [--date] [--run] [--write-provenance]`, checks the
  trainer records offline and writes `docs/trainer-probe/<run>/` and the generated
  `defaults/TrainerProvenance_Forever.lua`. Its checks are in the suite (`tests/test_trainer_probe.lua`);
  a run needs the sources' checkouts outside the repo (their pins: `NS.DataMeta.Trainers_Forever`).
  Re-run it, with `--write-provenance`, after any trainer edit: the suite fails a confirmed record
  whose values changed since.
- [validate-seeds.md](validate-seeds.md) — the seed validation against WoW Forever's DB2, with
  ForeverDB as the second evidence source for the trainers and gathering nodes. Its tool's own tests,
  `python3 -m pytest -q -p no:cacheprovider tools/seeds`, run offline and are part of the green
  commit gate above (since 2026-11-25, LibKa0s#102).
