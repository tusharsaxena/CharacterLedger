# 01 — Current state: Ka0s Character Ledger, 2026-12-31

| Fact | Value |
|---|---|
| Kind | Addon (`profile=wow kind=addon`; roster row present) |
| Clients | `Forever` |
| Standard | **v2.153.1**, read from the sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`. Its tree was clean and its HEAD equaled `ls-remote origin refs/heads/master`. No network copy was fetched, so there was nothing to diff. |
| Audited commit | `5dfa51cce4cb03af62ec90efcd714a5332412211` on `feat/2026-12-30-pre-release`, clean |
| Previous audit | `docs/audits/2026-12-30/`, the same standard version |
| Vendored library | LibKa0s v1.151.0 (local tag `ac03634`, not pushed yet), test kit revision 84, 29 icons, `sounds: none`, `forever: no` |

Run as the audit step of `/dev-copilot:wow-pre-release`. `prerelease.py holds --step audit` answered that the
last audit does not hold, because `2c0a957` changed `tests/test_sample_names.lua` outside a chain.

## What changed since the last audit

The addon's own shipped code moved by five lines: `core/CharacterLedger.lua` forgets unsaved settings text on a
profile change, and the Options stub answers the three new save-box members. The rest is the LibKa0s v1.151.0 copy,
tests and docs. None of the six open MUST findings of 2026-12-30 has been worked on yet: the owner answered them
on 2026-12-31 and the chain's `fixes` step, which runs after this one, carries them out.

## Section by section

| Area | State |
|---|---|
| layout, toc-file | One TOC, `## Interface: 16001` with both load-gating lines, `LibKa0s.xml` once, own logo as `IconTexture`. 239 authored `.lua`, none over 1500 lines. Twelve same-section load positions are not marked load-bearing (SM-30). |
| library-stack | Ship folder and test kit match the v1.151.0 tag. The icon subset is exactly the declared one. |
| shared media | No private copy: `media/` holds only the logo and the screenshots. Every control mark goes through `NS.Icon` or `NS.Chrome.SetIcon`; the text characters there are fallbacks for a missing library. The one `SetAtlas` draws the class icon, which has no catalog mark. |
| architecture, message bus | 13 messages in `NS.MSG`, no literal at a call site, one write seam (`NS.SetByPath`). |
| debug-logging | `core/DebugLogSetup.lua`: a library descriptor and a stub. Compliant. |
| slash-commands | Every verb goes through `LibKa0s-Slash-1.0`. Reserved verbs, `config`, the bare command and the schema CLI answer while disabled. |
| disabled state | A real teardown on one latch with two holds. Two things escape it: the LDB feed tooltip (SM-28) and the Statistics module's own timers (SM-35). |
| options-ui | Composer-built Master controls, Window, Skin and Keybindings tabs. |
| standalone-windows | Shown and hidden through `NS.Fade`. Five open-state reads bypass it (SM-29). |
| preview-mode | The host reaches the step panel's frame by global name (SM-31). |
| performance | 62 budget checks, **1 over**: the diagnostics report's bytes (SM-34). The stepped Statistics read shows its own waiting row (SM-32). |
| savedvariables | No event-driven write while disabled. |
| testing | 1446 passed, 0 failed, 1 declared skip. Ten kit suites declared. |
| automated-tests | Newest bundle `20261226-112106`, for release 2.2.0; HEAD is 34 commits on. The release battery runs later in this chain. |
| documentation | Every live `docs/` page is in the map exactly once. One frozen store is not named (SM-33). The README's Tests badge is one behind (SM-36). |
| audit-review-history | Every LibKa0s tag vendored since the store opened has its bundle. |
| packaging, lint, line endings | Clean. |

## In progress, and not refiled here

- **Settings coverage and wording (options-ui-§25 to §35).** `docs/settings/2026-12-30/` is the first bundle, its
  lenses are coverage, layout and words, and the owner ruled on it on 2026-12-31. The rulings are in
  `docs/pre-release-checklist/attempt.json` as `SETTINGS:*`, waiting for the settings step. That includes
  the missing `## Fixed by design` section of `docs/settings-panel.md`.
- **Debug coverage.** No `docs/debug-coverage/` bundle yet; the chain has its own debug step.
