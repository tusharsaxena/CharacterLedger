# CharacterLedger: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0
- HEAD: f5654f1 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 85 commits since

Verdict: blocked by B4 alone, its commit gate half: this check was told to run no suite, so the gate was not run at HEAD. The
battery half holds. B8 is met and B11 is waived by the owner (2027-01-01). No question in the attempt file is open.

Proposed version: 2.3.0 (minor); the owner confirms it

Next: releasing-§4 step 1. Run the commit gate at HEAD and this check again (`/dev-copilot:wow-release-checklist commit`).

Blockers: 12 passed / 1 blocking (B11), waived / 2 owed / 2 n/a / 1 not evaluated (B4). Warnings raised: 3.
