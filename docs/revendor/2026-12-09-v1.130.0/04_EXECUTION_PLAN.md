# 04 Execution plan

Each step: the test first where code that lacks one is modified, then the change, then the gate
(`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` 0/0; `KA0S_KIT_CLIENT=forever
~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`, the Forever profile being this addon's only
one, pinned by `tests/client_pin.lua`; `python3 -m pytest -q -p no:cacheprovider tools/seeds`; the
1500-line cap; `docs/test-cases.md` and the README badge when the count moves; CR bytes per
`git check-attr eol`), then its own commit, subject prefix `LG: `.

| Step | Files | Test that proves it | Commit |
|---|---|---|---|
| R | both payloads, `CLAUDE.md` line 43, `settings/OptionsSetup.lua` (B1), `tests/test_flow_report.lua`, `tests/run.lua`, this bundle (01-04) | the kit's `test_vendor_sync`; the parity case (red before B1); the flow probe (falsified with a planted row) | the re-vendor |
| C2 | `settings/Bars.lua`, `settings/General.lua`, `settings/Slash.lua`, a test, smoke row | in combat, each accept writes nothing and prints the library's notice once, never *Not available in combat.*; a slash-opened reset still resets (red before: the General accept reset in combat) | own |
| C3 | `modules/Alerts.lua`, `locales/enUS.lua`, `tests/test_testsim.lua`, SM-TEST-2, SM-SIM-1, `docs/module-map.md` | each test toast's title starts with TEST and no strip shows on the stack; a toast built while a sim runs starts with SIM; a real toast during test mode carries none (red before: the title had no tag) | own |
| C1 | `settings/General.lua`, the existing reset case | *Reset all settings ends test mode* still green with the patch gone; the composed row itself declares the default | own |
| C4 | `modules/WaypointArrow.lua`, `modules/Chrome.lua`, `tests/test_testsim.lua`, `docs/module-map.md` | the sample's strip is `inst:SampleStrip()`, shown on the arrow's top edge with the addon's line, hidden after; exactly one strip on the frame | own |
| C5 | `tests/run.lua` and three suites | the same cases pass with `T.secret` / `T.installSecretValue` | own |
| C6 | `docs/ARCHITECTURE.md` | the prose gate | own |
| S | `05_SUMMARY.md` | none | own |
