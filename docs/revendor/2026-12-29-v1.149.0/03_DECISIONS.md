# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| `debugEnabled` | Not used here: no verdict host |
| Charts `valueW` | Not used here: no charts |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:103` builds it, `settings/Slash.lua:81` toggles it (`/cl debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`) |
| `export` | no | No `LibKa0s-Export-1.0` in `core`, `modules` or `settings` |
| `simulator` | yes | `modules/Simulator.lua:477` hands the step panel's fields to `LibKa0s-Sim-1.0`; `settings/Slash.lua:64` runs `/cl sim` |
| `performance` | yes | `core/PerfSetup.lua:23` builds it, `settings/Slash.lua:18` opens it (`/cl perf`) |
| `icon` | no | No `LibKa0s-IconBrowser-1.0` and no `IconChooser` call in `core`, `modules` or `settings` |
| `skinPicker` | yes | `core/SkinSetup.lua:214` (`/cl skin`), and `:206` for a new profile |

`masterScale = true`: Master controls compose a row labelled "Master scale" (path `scale`), read from the running schema.
