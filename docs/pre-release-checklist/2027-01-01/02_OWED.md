# CharacterLedger: owed before the release, 2027-01-01

No smoke row and no capture is owed for this release: every row new since 2.2.0-release is cleared, and the owner waived B11.

## The owner, a decision

- **The version**: confirm 2.3.0 and its notes (03_VERSION.md).

The attempt file has no open question.

### Warnings to read

- W1: 225 older smoke checks, not among the rows marked passed today (ids in facts.json `smoke.older_open`).
- W3: the settings pages and the Skills window changed after the screenshots.
- W5: a newer ForeverDB tag exists for the same game build.

## A command

- **B4**: run the commit gate of `CLAUDE.md` at HEAD, which `/dev-copilot:wow-release-checklist commit` does unless told not to. It is
  the only row that blocks.
- W3, optional: `/dev-copilot:wow-screenshot-showcase`.
- W5, optional: `/dev-copilot:wow-validate-seeds CharacterLedger forever`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this check reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
