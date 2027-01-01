# CharacterLedger: release checklist, 2026-12-30

- Moment: check
- Standard: v2.153.1 (sibling checkout, clean, `2a41941` = origin/master)
- HEAD: d09919f on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 16 commits since
- The date is the chain's. This step ran just after midnight, local time.

Verdict: blocked by B4, B8, B13, B15, B17, B18, and by 21 open questions that change files or block the release (SM-28, SM-29, SM-30, SM-31, SM-32, SM-33 and 15 settings questions, all listed in 02_OWED.md)

Proposed version: 2.3.0 (minor, set by 2a86511 "RV-CL: re-vendor LibKa0s v1.148.0 and add Tool window scale"); the owner confirms it

Next: releasing-§4 step 1, `/dev-copilot:wow-pre-release CharacterLedger` again, once the seeds step can run and the red test is fixed

Blockers: 7 passed / 5 blocking / 2 owed / 3 n/a / 1 not evaluated (blocks too). Warnings raised: 4, and W7 not evaluated.

The chain stopped at its seeds step. Its debug, test data, docs, README and battery steps did not run.
