# 01 — Current state: Ka0s Character Ledger, 2026-12-31, second run

| Fact | Value |
|---|---|
| Kind | Addon (`profile=wow kind=addon`; roster row present) |
| Clients | `Forever` |
| Standard | **v2.153.1**, read from the sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`. Its tree was clean and its HEAD equaled `ls-remote origin refs/heads/master`. No network copy was fetched, so there was nothing to diff. |
| Audited commit | `081ae7cd13a084c5762e674fc32a1246d5dab28f` on `feat/2026-12-30-pre-release`, clean |
| Previous audit | `docs/audits/2026-12-31/`, the same standard version, at `5dfa51c`, 28 commits back |
| Vendored library | LibKa0s v1.152.0 (local tag, `91c9a84`, not pushed yet), 29 icons, `sounds: none`, `forever: no` |

Run as the audit step of `/dev-copilot:wow-pre-release`. `prerelease.py holds --step audit` answered that the last
audit does not hold, because `ceed221` changed code outside a chain.

## What changed since the last audit

- The fixes for SM-28 to SM-33 landed.
- The settings review added ten settings: the Journal's scale, opacity and strata; the alert toasts' durations,
  scale, chat line and sound channel; the trainer popup's scale and maximum height; the row tooltip's two switches.
  It also reworded rows, and added the missing `## Fixed by design` register.
- The simulator gained three steps: a level-up, a weapon trained and a statistic counted.
- LibKa0s v1.152.0 came in, and the settings page save box went out.

SM-34, SM-35 and SM-36 are answered and wait for the chain's `fixes` step, which runs after this one.

## Section by section

| Area | State |
|---|---|
| layout, toc-file | One TOC, `## Interface: 16001` with both load-gating lines, `LibKa0s.xml` once, own logo as `IconTexture`. 241 authored `.lua`, none over 1500 lines. The twelve lines of SM-30 are marked. One more, in `# Core`, is marked Conventional and is not (SM-38). |
| library-stack | Ship folder and test kit match the v1.152.0 tag. The icon subset is exactly the declared one. |
| shared media | No private copy: `media/` holds only the logo and the screenshots. No window control draws a Unicode glyph or a Blizzard atlas where the catalog has a mark. The one `SetAtlas` draws the class icon, which has no catalog mark. |
| architecture, message bus | Messages go through `NS.MSG`. One write seam (`NS.SetByPath`). The direct writes are window geometry, each named with its owner in `docs/schema.md`. |
| debug-logging | `core/DebugLogSetup.lua`: a library descriptor and a stub. Compliant. |
| slash-commands | Every verb goes through `LibKa0s-Slash-1.0`. Reserved verbs, `config`, the bare command and the schema CLI answer while disabled. |
| disabled state | A real teardown on one latch with two holds. The feed tooltip now goes down with it. Two gaps: the Statistics module's own timers (SM-35), and a settings cache the stand-up does not refresh (SM-37). |
| options-ui | Composer-built Master controls and Window tabs. Every tab has sections; the register is present. Tabs over the density ceilings are the ones the 2026-12-30 settings bundle ruled on. |
| standalone-windows | Shown and hidden through `NS.Fade`. The five sites of SM-29 read the logical state. One more does not (SM-39). |
| preview-mode | The step panel reports its show and hide through the library's `onShown`. |
| performance | 63 budget checks, **1 over**: the diagnostics report's bytes (SM-34). |
| savedvariables | No event-driven write while disabled. The new settings have defaults and need no migration. |
| testing | 1483 passed, 0 failed, 1 declared skip. Ten kit suites declared. |
| automated-tests | Newest bundle `20261231-062622`, complexity only, 10 commits back. The release battery runs later in this chain. |
| documentation | Every live `docs/` page is in the map exactly once, and every frozen store is named. The README's Tests badge matches the Total. |
| audit-review-history | Every LibKa0s tag vendored since the store opened has its bundle. |
| packaging, lint, line endings | Clean. |

## Scope

Everything a command can measure was measured again on this tree. Beyond that, the code read by hand is what changed
since `5dfa51c`, the whole disabled state and the open findings. Sections with no change since the last audit were not
read again line by line. The settings labels were counted from the schema (631 rows), not judged row by row: the
2026-12-30 and 2026-12-31 settings bundles did that.
