# 05 — Execution plan: Ka0s Character Ledger

The ordered hand-off to the remediation engagement. Each step names its deviation IDs and is checkable. The green gate after every sprint is:
`KA0S_KIT_CLIENT=forever lua tests/run.lua` (1085/1/1086 today), `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0), and `python3 -m pytest -q -p no:cacheprovider tools/seeds` (26 passed). Work on a branch. Never stage, commit, push or bump without the owner's instruction (`CLAUDE.md`).

Headline: **14 roots** (0 High, 0 Medium, 11 Low, 3 Info). **16 entries** with dependents. **5 MUST roots, 7 with dependents.**

## Sprint 1 — The rename's damage (doc-only)

- [ ] **S1.1 (SM-13)** Run `/dev-copilot:wow-revendor-standards` on `docs/forever-quirks.md`. Check: `diff` of the block (between the markers) against the fetched `standards/standards/forever-quirks.md` prints nothing.
- [ ] **S1.2 (SM-13a)** Fix the four links (`docs/ARCHITECTURE.md:11`, `docs/forever-quirks.md:295`, `:324`, `docs/smoke-tests.md:1086`) to `…-skillmaster-windows-{design,recon}.md`. Check: the E-SYNC dangling-link loop prints nothing.
- [ ] **S1.3 (SM-13b)** Retitle `docs/automated-tests/README.md` and `docs/perf-analysis/README.md`, and name `CharacterLedgerPerfDB`. Check: the E-SYNC leftover-name grep prints nothing.

## Sprint 2 — The register (doc-only)

- [ ] **S2.1 (SM-16)** Delete the blank lines at `docs/ARCHITECTURE.md:565` and `:575`. Check: `awk 'NR>=562 && NR<=576 && /^$/' docs/ARCHITECTURE.md` prints nothing.
- [ ] **S2.2 (SM-17a)** Retire the `options-ui-§16` row. Re-cite the comment at `defaults/Profile.lua:171-174` to skinning-§9's owner override, and do the same in the hub paragraph. The value `borderStyleFromSkin = false` is unchanged. Check: the suite stays green, and `test_skin_defaults` still passes.
- [ ] **S2.3 (SM-17b)** File the LibKa0s issue (`HeaderButtons` host extras / badge state) and cite its number in the `standalone-windows (*Title-bar controls*)` row.
- [ ] **S2.4 (SM-17c)** Rewrite the two Rule cells as `skinning-§N` and `library-stack-§7`.

## Sprint 3 — The hub (doc-only, plus one comment)

- [ ] **S3.1 (SM-14)** Move whatever the hub's Settings Schema has that `docs/schema.md` lacks into `schema.md`. Then cut the hub section to a summary and the link, and delete the `profile.window.point` paragraph. Re-point the comment at `modules/Window.lua:201` to `docs/schema.md`. Check: `grep -n 'profile.window.point' docs/*.md` prints nothing, and every key in `schema.md` → *Writers* exists in `defaults/Profile.lua`, or is `global.*` / `char.*`.
- [ ] **S3.2 (SM-15)** Spill Module Map's chrome prose to `module-map.md`. Move `## Tooltip placement` and `### Trainer data provenance` out of the hub, registering any new Tier 3 doc in the map's Addon-specific table and updating the anchor at `:555`. Check: `wc -l docs/ARCHITECTURE.md` is near 400, and the map coverage check from `03_EVIDENCE.md` E-DOCS shows every live `.md` once.
- [ ] **S3.3 (SM-04)** Replace the five `path:line` citations with symbols, and date or rephrase "Thirteen messages". Check: the E-CITE path:line grep prints 0.

## Sprint 4 — Tests and perf (Lua)

- [ ] **S4.1 (SM-02)** Extend both step-8 loops in `tests/test_disabled.lua` to the five `__familyButtons`, with a `-- red under:` comment. Check: green; then in a scratch copy, remove the stand-down check from a family toggle and see step 8 go red.
- [ ] **S4.2 (SM-06)** Add the `repRead` and `currencyRead` buckets and their Shape A brackets in `readNow` (`modules/RepData.lua`, `modules/CurrencyData.lua`). Correct the `windowRender` comment and pin both buckets in `tests/test_perf.lua`. Check: green, and `tests/perf.lua` reports both buckets.
- [ ] **S4.3** Regenerate `docs/test-cases.md` and the README badge if the case inventory changed.

## Sprint 5 — Before the 1.0.0 release

- [ ] **S5.1 (SM-10)** Rule on the 12 shipped CCN warnings: refactor `M.Merge` and `M.Normalize` (`modules/Groups.lua`) behind characterization tests; disposition the guarding and defaulting ones (`Compat.TradeSkillLink`, `SO.MouseFoci`) with that reason. Give the three band files their dispositions.
- [ ] **S5.2 (SM-10)** Run `bash tests/_kit/run-automated-tests.sh --release 1.0.0` on a clean tree and write the bundle's `ANALYSIS.md` with `## Preview and simulation data`. Check: manifest `warnings` is 0, or every warning is dispositioned, and `blindFiles` and `crashedFiles` are both 0.
- [ ] **S5.3 (SM-07)** Add `## Screenshots`, with `media/screenshots/` and its `.pkgmeta` ignore line.
- [ ] **S5.4 (SM-11)** `bump-version` moves the TOC to 1.0.0 and dates the README row.

## Upstream and owner decisions (no repo change here)

- [ ] **U1 (SM-18)** WowAddonStandards `ADDONS.md:37`: the name, path, URL and "(the Professions window)".
- [ ] **U2 (SM-19)** Owner: import `SkillMasterDB` once, or accept the reset.
- [ ] **U3 (SM-08)** Owner: leave the v1 plan names as history, or rename.
- [ ] **U4 (SM-13 follow-up)** Suggest a vendored-block integrity check, a stamp-vs-content diff in the kit or the revendor command, so a sweep through the markers goes red.
