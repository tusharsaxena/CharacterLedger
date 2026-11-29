# Summary: LibKa0s v1.117.0 -> v1.120.0

- **Tag:** v1.117.0 -> v1.120.0. Base from the `CLAUDE.md` provenance line, agreeing with the last payload commit `61d5a5d`. No base correction owed; no span bundle (vendored and recorded tag lists match, 11 each).
- **Per-file minors:** Media 13->14, DebugLogDiagnostics 12->13, Sim 5->6; new Verdict (MINOR 3) plus ten Verdict* files; every other file unchanged. Kit.VERSION 65->67. No `NEEDS_*` floor rises; no cross-major skew.
- **Delivered free (class A):** A1 diagnostics `LibKa0s running:` line names Verdict (now loaded by this addon's own payload); A2 kit 66 runs the automated tests in a git worktree; A3 kit 67 vendor_sync skips an unresolvable tag with its reason; A4 Open Iconic `CREDITS.txt` ships with the icons.
- **Contract blockers (3g):** none. Media, DebugLog, Sim and testkit docs diffed old -> new; no new MUST, no moved host call site, no `__Attach*` sites.
- **Icons:** `LibKa0s icons:` line kept unchanged (27 names); `LibKa0s sounds: none.` kept. Prune kept 30 files (22 Open Iconic, 4 Phosphor, CREDITS.txt, 2 licenses). No provenance split, no README credit change, no dead stub mirror.
- **Adopted:** none.
- **Declined:** B1 dash icon (#14), B2 Sim:Cover (#15), C1 Verdict (#16), all `state:will-not-do`.
- **Unreached / skipped:** none.
- **Gates:** at `6bdd800`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` 1085 passed / 0 failed / 1 skipped (1086); luacheck 0/0 over 208 files; seed tests 26 passed. Independent verify pass re-ran both and confirmed the payload equals the tag apart from undeclared icons.
