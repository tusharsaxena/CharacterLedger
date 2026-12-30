# 01 — Current state: Ka0s Character Ledger, 2026-12-30

| Fact | Value |
|---|---|
| Kind | Addon (`profile=wow kind=addon`; roster row present) |
| Clients | `Forever` |
| Standard | **v2.153.1**, read from the sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`. Its tree was clean and its HEAD equaled `ls-remote origin refs/heads/master`. No network copy was fetched, so there was nothing to diff. |
| Audited commit | `a0741ea23eccff74a4796d62bdd92048a61c08b0` on `feat/2026-12-30-pre-release`, clean |
| Previous audit | `docs/audits/2026-12-08/`, standard v2.127.0 |
| Vendored library | LibKa0s v1.150.0, test kit revision 84, 29 icons, `sounds: none`, `forever: no` |

Run as the audit step of `/dev-copilot:wow-pre-release`. `prerelease.py holds --step audit` answered that the
last audit does not hold, because the standard moved from v2.127.0 to v2.153.1.

## Section by section

| Area | State |
|---|---|
| layout, toc-file | One TOC, `## Interface: 16001`, `LibKa0s.xml` listed once, own logo as `IconTexture`. 239 authored `.lua`, none over 1500 lines. Twelve same-section load positions carry no annotation, or one that says Conventional (SM-30). |
| library-stack | Ship folder and test kit match the v1.150.0 tag. The icon subset is exactly the declared one. Provenance line and the three declarations sit in root `CLAUDE.md`; none in `README.md`. |
| architecture, message bus | 13 messages in `NS.MSG`, one strict catalog, one write seam (`NS.SetByPath`). |
| debug-logging | `core/DebugLogSetup.lua`: descriptor with diagnostics sections, `[TIMING]` watch, and a stub that answers every member called. Library-consuming, so compliant. |
| slash-commands | 30 commands in `NS.COMMANDS` over `LibKa0s-Slash-1.0`. Reserved verbs, `config`, the bare command and the schema CLI answer while disabled. |
| disabled state | Real teardown on one latch with two holds (`core/LifecycleSetup.lua`, `core/CharacterLedger.lua:132-152`). One surface is missed: the LDB feed tooltip (SM-28). |
| options-ui | Composer-built Master controls, Window, Skin and Keybindings tabs. Nine pages. `H.RefuseInCombat` on the page resets. |
| skinning | Registered owner. Icon crop through the library. The Journal's figure card follows skinning-§12. |
| standalone-windows | Every window and HUD display shows and hides through `NS.Fade`. Five open-state reads bypass it (SM-29). Grips take `isLocked`; `Fold` on each window. |
| launcher | One launcher, `extraEntries` holds the Journal row, `debug` and `debugAtEnable` passed. |
| preview-mode | Test mode and simulator, mutually exclusive. The host reaches the step panel's frame by global name (SM-31). |
| performance | 62 budget checks, 0 over. The stepped Statistics read shows its own waiting row (SM-32). |
| savedvariables | Schema and migrations documented. No event-driven write while disabled. |
| testing | 1445 passed, 0 failed, 1 skipped (1446). Ten kit suites declared. |
| automated-tests | Newest bundle `20261226-112106` for release 2.2.0; HEAD is 27 commits on. The release battery runs later in this chain. |
| documentation | All Tier 1 docs present, each Tier 2 trigger answered, no orphan and no dangling row in the map. One frozen store is not named (SM-33). |
| packaging, lint, line endings | Clean. |

## Not adopted yet, by the standard's own terms

- **Settings coverage (options-ui-§25, §27).** There is no `docs/settings/` bundle naming `coverage` and no
  `docs/settings-coverage/`. `docs/settings-panel.md` has no `## Fixed by design` section. Before the first
  coverage bundle these are coverage items for `/dev-copilot:wow-settings`, not findings.
- **Settings words review (options-ui-§31 to §35).** Not run, so the same applies. This audit did not walk every
  label and tooltip by hand.
- **Debug coverage.** No `docs/debug-coverage/` bundle, and `docs/debug.md` names no flow it leaves untraced.
