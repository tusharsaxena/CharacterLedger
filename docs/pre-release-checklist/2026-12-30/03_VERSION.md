# CharacterLedger: version proposal, 2026-12-30 (releasing-§3)

- Base: 2.2.0 (the TOC at 2.2.0-release)
- Proposed: **2.3.0 (minor)**. The owner confirms it.

## The commits

| Commit | Level | Reason |
|---|---|---|
| d09919f Settings review 2026-12-30: inventory, findings, proposal and 16 questions | none | touches only paths .pkgmeta ignores |
| 3036f8a Audit against standard v2.153.1: 7 findings, one Medium | none | touches only paths .pkgmeta ignores |
| a0741ea Refresh the standard reference to v2.153.1: Forever quirks block restamped | none | touches only paths .pkgmeta ignores |
| db4c618 Re-vendor LibKa0s v1.150.0: test kit 84, no change in game | none | touches only paths .pkgmeta ignores |
| 74f45d8 R2-CL: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| e61ad06 Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| 2a86511 RV-CL: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds default key(s) fade, toolScale |
| 707b8be Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 8abc4c9 Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| 949a945 Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| 2eeb797 Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 8c79065 Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 5a4c86f Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |
| 69b630e Docs: smoke row SM-FIG-1, the case inventory and the counts (the last merge left the Total one short) | patch | player files changed, nothing new named |
| 1070311 Journal: the session card wears the figure box look, the ETA card's heading and note match | patch | player files changed, nothing new named |
| 0f5ba46 Journal: no line under the tabs | patch | player files changed, nothing new named |

## What the diffs showed

- 2a86511 is minor: Tool window scale is a new settings row. The helper also counted `fade` as a new default key, but it only moved to
  its own line in defaults/Profile.lua.
- No level was raised or lowered. No setting, slash verb or public API member was removed or renamed.
- `proposal.flags` is empty.

## Release notes (drafted by this checklist from 2.2.0-release..HEAD, 16 commits)

- Added a Tool window scale setting (General → Window) that resizes the debug console and the copy, simulator, performance and skin picker windows<br>- Tooltips on many settings now give the setting's default<br>- Restyled the Journal's two side cards with small centered headings, and your skill-up count in large type<br>- Removed the line under the Journal's tabs

They trace to 2a86511 and 74f45d8 (the scale), 2a86511 (the defaults), 1070311 (the cards) and 0f5ba46 (the line). The cell was read once
against the usual signs of generated writing. Work the owner accepts from the open questions will change it.

No perf sentence: the addon ships `tests/perf.lua`, so the suite is measured. The battery for 2.3.0 has not run yet.
