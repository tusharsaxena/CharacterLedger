# 01 — Current state: Ka0s Character Ledger, 2026-12-31, third run

| Fact | Value |
|---|---|
| Kind | Addon (`profile=wow kind=addon`; roster row present) |
| Clients | `Forever` |
| Standard | **v2.154.0**, read from the sibling checkout `../WowAddonStandards` at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`. Its tree was clean and its HEAD equaled `ls-remote origin refs/heads/master`. No network copy was fetched, so there was nothing to diff. |
| Audited commit | `58b50819fd636bb047d755655974e8a55475c73a` on `feat/2026-12-30-pre-release`, clean |
| Previous audit | `docs/audits/2026-12-31-2/`, standard v2.153.1, at `081ae7c`, 3 commits back |
| Vendored library | LibKa0s v1.152.0 (`dab58d1`, published), 29 icons, `sounds: none`, `forever: no`; test kit revision 84 |

Run as the audit step of `/dev-copilot:wow-pre-release`. `prerelease.py holds --step audit` answered that the last
audit does not hold, because `58b5081` changed code and carries no chain trailer.

**The standard moved during this run.** It read v2.153.1 (`2a41941`) at the start, and v2.154.0 was published at 15:54.
Everything between the two was then read and measured. The only new rule for an addon is the save box
(standalone-windows, *Typed text is saved on Enter or Save*; options-ui-§36; anti-pattern #151).

## What changed since the last audit

- `e3718d6` gave the Statistics module its own stand-down (SM-35, SM-35a, SM-35b).
- `58b5081` removed nine names that nothing used, from eight files, and corrected two docs.

## Section by section

| Area | State |
|---|---|
| layout, toc-file | One TOC, `## Interface: 16001` with both load-gating lines, `LibKa0s.xml` once, own logo as `IconTexture`. 241 authored `.lua`, none over 1500 lines. One `# Core` line is marked Conventional and is not (SM-38). |
| library-stack | Ship folder and test kit match the v1.152.0 tag. The icon subset is exactly the declared one. |
| shared media | No private copy: `media/` holds only the logo and the screenshots. No window control draws a word, a Unicode glyph or a Blizzard atlas where the catalog has a mark. The one `SetAtlas` draws the class icon, which has no catalog mark. |
| architecture, message bus | Messages go through `NS.MSG`. One write seam (`NS.SetByPath`). The direct writes are window geometry, folds, pins and migrations. |
| debug-logging | `core/DebugLogSetup.lua`: a library descriptor and a stub. Compliant. |
| slash-commands | Every verb goes through `LibKa0s-Slash-1.0`. Reserved verbs, `config`, the bare command and the schema CLI answer while disabled. |
| disabled state | A real teardown on one latch with two holds; the Statistics module's timers and watch now go with it. One gap: a kept settings record the stand-up does not refresh (SM-37). |
| options-ui | Composer-built Master controls and Window tabs. Text rows are AceGUI's own box (§36). |
| standalone-windows | Shown and hidden through `NS.Fade`. One read of an open window asks the physical state (SM-39). No window of the addon's own holds a text box, so the save-box rule has nothing to bind to. |
| performance | 63 budget checks, **1 over**: the diagnostics report's bytes (SM-34). |
| savedvariables | No event-driven write while disabled. No setting deletes history by age: the log keeps a count. |
| testing | 1486 passed, 0 failed, 1 declared skip. Ten kit suites declared. |
| automated-tests | Newest bundle `20261231-062622`, complexity only, 13 commits back. The release battery runs later in this chain. |
| documentation | Every live `docs/` page is in the map exactly once. The README's Tests badge matches the Total. |
| forever-quirks | The vendored block equals the catalog word for word. Its stamp reads v2.153.1 and the catalog did not change in v2.154.0, but releasing-§2.B3 wants the current stamp at the release, so the chain's `standard` step is owed another run. |
| releasing | `2.2.0-release` sits on its record commit; the tag's tree holds the battery bundle and a record that reads *ready*. Local and remote tags agree. |
| packaging, lint, line endings | Clean. `.pytest_cache/` is untracked and ignored by git, so it owes no line. |

## Scope

Everything a command can measure was measured again on this tree. Beyond that, the code read by hand is the diff since
the last audit, the whole disabled state (each reaction that a settings write runs while the addon is off included), the
TOC's order comments against a fresh scan of file-scope reads, the new rules of v2.154.0 and the open findings. Sections
with no change since the last audit were not read again line by line. The settings rows were not judged one by one: the
2026-12-30 and 2026-12-31 settings bundles did that.
