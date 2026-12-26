# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261226-112106`](20261226-112106/) | `c63b7cf` | clean | 2.1.0 → 2.2.0 | 0/0 | 239 | 1437/1/1438 | pass (budgets 62/62) | 53405 | 7555 | 6.7 | 2.5 | 15 | 0 | **green** |
| [`20261217-223251`](20261217-223251/) | `5e8785a` | clean | 2.0.0 → 2.1.0 | 0/0 | 232 | 1395/1/1396 | pass | 51586 | 7294 | 6.6 | 2.5 | 15 | 0 | **green** |
| [`20261210-233702`](20261210-233702/) | `1accde8` | clean | 0.1.0 → 2.0.0 | 0/0 | 219 | 1275/1/1276 | pass | 47000 | 6649 | 6.6 | 2.5 | 14 | 0 | **green** |
| [`20261210-030804`](20261210-030804/) | `098ce4a` | **dirty** | 0.1.0 | 0/0 | 219 | 1270/1/1271 | pass | 46793 | 6615 | 6.6 | 2.5 | 14 | 0 | **green** |
| [`20261210-030252`](20261210-030252/) | `098ce4a` | clean | 0.1.0 | 0/0 | 219 | 0/0/0 | pass | 46793 | 6615 | 6.6 | 2.5 | 14 | 0 | **red** |
| [`20261209-201439`](20261209-201439/) | `916ea99` | clean | 0.1.0 | 0/0 | 218 | 1258/1/1259 | pass | 46275 | 6522 | 6.6 | 2.5 | 15 | 0 | **green** |
| [`20261129-030054`](20261129-030054/) | `195598b` | clean | 0.1.0 | 0/0 | 208 | 1105/1/1106 | pass | 41850 | 5955 | 6.5 | 2.5 | 15 | 0 | **green** |
| [`20261110-063942`](20261110-063942/) | `21b1936` | clean | 0.1.0 | 0/0 | 122 | 397/1/398 | pass | 14708 | 2141 | 5.8 | 2.4 | 15 | 0 | **green** |
| [`20261110-025504`](20261110-025504/) | `9a66b14` | clean | 0.1.0 → 0.1.0 | 0/0 | 43 | 119/1/120 | pass | 2363 | 449 | 4.0 | 1.9 | 10 | 0 | **green** |

## Test suite

**1438 cases** — 1437 passed, 0 failed, 1 skipped. The generated inventory
[`20261226-112106/test-cases.md`](20261226-112106/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1396 → 1438** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 239 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**17 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-112106/perf.json`](20261226-112106/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `windowRenderOff` | 1000 | 0.14722 | 18.0 | 8456.4 |
| `windowRenderOn` | 1000 | 0.12829 | 20.0 | 8456.4 |
| `settingsRead` | 10000 | 0.00051 | 0.0 | 0.0 |
| `bonusRefresh` | 1000 | 0.06558 | 7.0 | 17072.6 |
| `statScan` | 1000 | 0.01545 | 3.0 | 744.0 |
| `skillScan` | 1000 | 0.33206 | 33.0 | 30851.8 |
| `detachedRender` | 1000 | 0.05980 | 6.0 | 3376.2 |
| `repRead` | 1000 | 0.41981 | 12.0 | 25044.7 |
| `repRefresh` | 1000 | 0.40640 | 10.0 | 23848.9 |
| `currencyRead` | 1000 | 0.46492 | 12.0 | 24906.1 |
| `currencyRefresh` | 1000 | 0.39163 | 10.0 | 23784.9 |
| `statisticsFullRead` | 50 | 5.60404 | 2094.0 | 1036208.2 |
| `statisticsRefresh` | 50 | 3.90616 | 1049.0 | 869839.4 |
| `validateSchema` | 200 | 0.84087 | 0.0 | 110740.0 |
| `barsPageRender` | 50 | 2.52628 | 16.0 | 1490455.2 |
| `barsMainPaired` | 50 | 3.20138 | 16.0 | 1474747.3 |
| `barsDetachedTabRender` | 50 | 3.27854 | 14.0 | 1542289.5 |

**Frame budgets: 62 of 62 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `open_professions` | open | ok | `ms=5.985/100 bytes=1053131/1053300 api=613/623 rows=5/5 frames=50/51 widgets=0/0` |
| `open_skills` | open | ok | `ms=6.495/100 bytes=1875345/1884800 api=1325/1349 rows=15/15 frames=90/91 widgets=0/0` |
| `open_stats` | open | ok | `ms=16.150/100 bytes=3351129/3378500 api=2526/2574 rows=29/29 frames=158/161 widgets=0/0` |
| `open_currencies` | open | ok | `ms=4.289/100 bytes=1027762/1028000 api=540/548 rows=5/5 frames=54/55 widgets=0/0` |
| `open_reputations` | open | ok | `ms=8.524/100 bytes=1669499/1672700 api=1006/1024 rows=11/11 frames=90/91 widgets=0/0` |
| `open_statistics` | open | ok | `ms=3.203/100 bytes=866794/867000 api=429/435 rows=4/4 frames=48/48 widgets=0/0` |
| `repaint_professions` | repaint | ok | `ms=1.695/32 bytes=117407/117600 api=292/298 rows=0/5 frames=0/0 widgets=0/0` |
| `repaint_skills` | repaint | ok | `ms=5.624/32 bytes=266294/274200 api=709/724 rows=0/15 frames=0/0 widgets=0/0` |
| `repaint_stats` | repaint | ok | `ms=7.049/32 bytes=499983/515400 api=1464/1494 rows=0/29 frames=0/0 widgets=0/0` |
| `repaint_currencies` | repaint | ok | `ms=1.405/32 bytes=83622/86000 api=208/213 rows=0/5 frames=0/0 widgets=0/0` |
| `repaint_reputations` | repaint | ok | `ms=4.583/32 bytes=172949/178300 api=454/464 rows=0/11 frames=0/0 widgets=0/0` |
| `repaint_statistics` | repaint | ok | `ms=2.224/32 bytes=59102/60800 api=130/133 rows=0/4 frames=0/0 widgets=0/0` |
| `valuesRepaint` | repaint | ok | `ms=8.644/32 bytes=331914/338600 api=1117/1140 rows=0/0 frames=0/0 widgets=0/0` |
| `reopen_stats` | open | ok | `ms=3.456/100 bytes=177623/179700 api=540/548 rows=0/0 frames=0/0 widgets=0/0` |
| `blockCollapse` | transition | ok | `ms=2.499/32 bytes=125769/125800 api=304/311 rows=0/5 frames=0/0 widgets=0/0` |
| `windowFold` | transition | ok | `ms=2.699/32 bytes=118141/118300 api=294/300 rows=0/5 frames=0/0 widgets=0/0` |
| `treeFold` | transition | ok | `ms=2.507/32 bytes=179437/179600 api=453/463 rows=0/11 frames=0/0 widgets=0/0` |
| `repsExpandAll` | transition | ok | `ms=2.334/32 bytes=182588/183600 api=453/463 rows=0/11 frames=0/0 widgets=0/0` |
| `journalOpen` | open | ok | `ms=6.969/100 bytes=1577150/1599900 api=1254/1275 rows=0/0 frames=86/87 widgets=0/0` |
| `journalFirstAlts` | transition | ok | `ms=11.237/32 bytes=2488070/2530100 api=1656/1687 rows=0/0 frames=105/107 widgets=0/0` |
| `journalTab` | transition | ok | `ms=3.782/32 bytes=174025/178600 api=295/298 rows=0/0 frames=0/0 widgets=0/0` |
| `journalChip` | transition | ok | `ms=4.609/32 bytes=302560/311000 api=609/622 rows=0/0 frames=1/1 widgets=0/0` |
| `journalWheel` | frame | ok | `ms=0.983/32 bytes=32391/36400 api=182/186 rows=0/0 frames=0/0 widgets=0/0` |
| `journalRange` | repaint | ok | `ms=1.669/32 bytes=37578/38400 api=183/187 rows=0/0 frames=0/0 widgets=0/0` |
| `journalColumnFilter` | repaint | ok | `ms=1.644/32 bytes=37591/38400 api=183/187 rows=0/0 frames=0/0 widgets=0/0` |
| `trainerOpen` | open | ok | `ms=2.841/100 bytes=239046/240100 api=108/108 rows=0/0 frames=13/13 widgets=0/0` |
| `trainerReopen` | open | ok | `ms=0.626/100 bytes=8553/8800 api=20/21 rows=0/0 frames=0/0 widgets=0/0` |
| `hover_professions` | frame | ok | `ms=6.167/32 bytes=1121934/1137600 api=810/827 rows=8/8 frames=58/59 widgets=0/0` |
| `hover_skills` | frame | ok | `ms=5.690/32 bytes=790840/798800 api=971/991 rows=15/15 frames=28/28 widgets=0/0` |
| `hover_stats` | frame | ok | `ms=8.640/32 bytes=1640363/1657600 api=1928/1967 rows=29/29 frames=62/63 widgets=0/0` |
| `hover_currencies` | frame | ok | `ms=4.201/32 bytes=274054/276200 api=386/394 rows=6/6 frames=12/12 widgets=0/0` |
| `hover_reputations` | frame | ok | `ms=4.833/32 bytes=357275/400400 api=618/631 rows=12/12 frames=12/12 widgets=0/0` |
| `hover_statistics` | frame | ok | `ms=1.917/32 bytes=85223/87000 api=233/238 rows=5/5 frames=0/0 widgets=0/0` |
| `simStart` | transition | ok | `ms=3.699/32 bytes=912188/937500 api=205/210 rows=0/0 frames=42/42 widgets=0/0` |
| `simStop` | transition | ok | `ms=1.888/32 bytes=181154/184700 api=11/12 rows=0/0 frames=0/0 widgets=0/0` |
| `page_rows` | open | ok | `ms=5.026/100 bytes=1426295/1454400 api=65/67 rows=0/0 frames=41/41 widgets=38/38` |
| `tab_rows` | transition | ok | `ms=1.199/32 bytes=150698/153600 api=2/3 rows=0/0 frames=0/0 widgets=3/3` |
| `page_layout` | open | ok | `ms=5.772/100 bytes=1474847/1504200 api=70/72 rows=0/0 frames=43/43 widgets=37/37` |
| `tab_layout` | transition | ok | `ms=1.123/32 bytes=405643/413800 api=2/3 rows=0/0 frames=0/0 widgets=37/37` |
| `page_broker` | open | ok | `ms=1.619/100 bytes=506279/517700 api=7/8 rows=0/0 frames=4/4 widgets=44/44` |
| `tab_broker` | transition | ok | `ms=3.763/32 bytes=717378/731600 api=53/55 rows=0/0 frames=25/25 widgets=42/42` |
| `page_bars` | open | ok | `ms=3.997/100 bytes=1596887/1716100 api=23/24 rows=0/0 frames=6/6 widgets=155/158` |
| `tab_bars` | transition | ok | `ms=4.424/32 bytes=1626966/1717100 api=16/17 rows=0/0 frames=0/0 widgets=161/164` |
| `report_probe` | frame | ok | `ms=1.630/32 bytes=260522/263100 api=76/78 rows=0/0 frames=16/16 lines=3/3 widgets=0/0` |
| `report_diagnostics` | frame | ok | `ms=4.006/32 bytes=181136/186600 api=93/96 rows=0/0 frames=1/1 lines=88/90 widgets=0/0` |
| `report_list` | frame | ok | `ms=4.901/32 bytes=375097/383100 api=0/0 rows=0/0 frames=0/0 lines=621/634 widgets=0/0` |
| `statsExpandAll` | transition | ok | `ms=19.527/32 bytes=4471205/4525400 api=2324/2371 rows=33/41 frames=198/201 statApi=510/521 widgets=0/0` |
| `statsExpandSteps` | step | ok | `ms=1.871/10 bytes=920464/938300 api=16/17 rows=0/0 steps=3/3 frames=0/0 statApi=1530/1561 widgets=0/0` |
| `statsExpandRepaint` | repaint | ok | `ms=12.767/32 bytes=1844549/1885000 api=936/955 rows=0/41 frames=0/0 statApi=0/0 widgets=0/0` |
| `statsFold` | transition | ok | `ms=11.865/32 bytes=1833570/1872400 api=944/963 rows=0/41 frames=0/0 statApi=0/0 widgets=0/0` |
| `statsRelayout` | repaint | ok | `ms=13.219/32 bytes=1806060/1848700 api=935/954 rows=0/41 frames=0/0 statApi=0/0 widgets=0/0` |
| `statsRepaint` | repaint | ok | `ms=5.180/32 bytes=1076741/1107200 api=188/192 rows=0/0 frames=0/0 statApi=0/0 widgets=0/0` |
| `statsUpdated` | repaint | ok | `ms=6.320/32 bytes=1114013/1136100 api=189/193 rows=0/0 frames=0/0 statApi=0/0 widgets=0/0` |
| `hoverStats1000` | frame | ok | `ms=16.625/32 bytes=3404766/3466900 api=1972/2012 rows=41/41 frames=106/108 statApi=260/266 widgets=0/0` |
| `hoverStats1000Again` | frame | ok | `ms=12.360/32 bytes=1730779/1765400 api=1297/1323 rows=41/41 frames=0/0 statApi=260/266 widgets=0/0` |
| `hoverStats1000Wheel` | frame | ok | `ms=0.054/32 bytes=912/1000 api=4/5 rows=0/0 frames=0/0 statApi=0/0 widgets=0/0` |
| `fanoutTreeFold` | transition | ok | `ms=5.626/32 bytes=179546/183800 api=459/469 rows=0/11 frames=0/0 widgets=0/0` |
| `fanoutCollapse` | transition | ok | `ms=4.343/32 bytes=129010/131700 api=310/317 rows=0/5 frames=0/0 widgets=0/0` |
| `testModeOn` | transition | ok | `ms=4.085/32 bytes=306256/309300 api=301/303 rows=0/5 frames=0/0 widgets=0/0` |
| `testModeOnNext` | transition | ok | `ms=3.291/32 bytes=465676/474200 api=349/351 rows=0/0 frames=24/24 widgets=0/0` |
| `journalWheel2000` | frame | ok | `ms=1.893/32 bytes=31807/32800 api=182/186 rows=0/0 frames=0/0 widgets=0/0` |
| `journalFilter2000` | repaint | ok | `ms=7.742/32 bytes=265685/271600 api=185/189 rows=0/0 frames=0/0 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-112106`](20261226-112106/) — **this run's measurement, not its diff.** Max CCN **15** across 7555
functions, **0** of them warned on; 7 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1006 | **Already tracked as `F-007`** (`docs/module-map.md` › *File-size watch*): 1005 → 1006 since 2.1.0 (TS3-1's sample string); a locale table, not logic, so no split owed |
| 1000–1500 (on notice) | `modules/Blocks.lua` | 1021 | **Newly crossed** at this run (under 1000 at 2.1.0): the PL-R perf work (F1, F3, F4: rows bound in view, a fold re-lays only its window, values-only repaints); 479 lines short of the cap; **Already tracked as `F-007`** (`docs/module-map.md` › *File-size watch*, which lists it at 1021) |
| 1000–1500 (on notice) | `modules/Journal.lua` | 1493 | **Already tracked as `F-007`** (review 2026-11-28): 1493, unchanged since 2.1.0 and 7 lines short of the cap; split the Alts tab out into `modules/JournalAlts.lua` along the Log / Alts seam before the next Journal feature lands (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `modules/Window.lua` | 1222 | **Already tracked as `F-007`** (third release run; converted from Accepted, anti-pattern #53): 1166 → 1222 since 2.1.0 (rows on VirtualBand, bounded titles, F1 binding), 278 short of the cap (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1491 | **Already tracked as `F-007`** (third release run; converted from Accepted, anti-pattern #53): case count, not tangle; 1490 → 1491, 9 lines short of the cap; split the R6-11 cases into `tests/test_round6_arrow.lua` before the next case lands (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | **Already tracked as `F-007`** (third release run, unchanged since 2.0.0; converted from Accepted, anti-pattern #53): case count, not tangle; split its `(d) Per-surface render` sections when it passes 1400 (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | **Already tracked as `F-007`** (third release run, unchanged since 2.0.0; converted from Accepted, anti-pattern #53): case count, not tangle; 361 lines short of the cap (`docs/module-map.md` › *File-size watch*) |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

