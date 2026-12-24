# Candidates: LibKa0s v1.141.0 -> v1.142.0

Sources: the tag's `CHANGELOG.md` v1.142.0 block; `docs/api/WaypointArrow/version-6.4.1-docs.md` and
`docs/api/Toast/version-6-docs.md` (the two consumed majors that moved). Callout and Feed moved but this addon does
not consume them.

- **Class A (delivered):** none visible. The consumed files (WaypointArrow 6, WaypointArrowSettings 4, Toast 6) draw
  exactly as before until a host names the new settings.
- **Class B (host change required), all deferred:** this run is a payload-only re-vendor (pre-release remediation
  round 2, owner pre-approved); no new surface is adopted here. Each is a candidate for this addon's next settings
  coverage pass (`/dev-copilot:wow-settings-coverage`), not filed as an issue:
  1. **Arrow opacity** (WaypointArrow 6 `alpha`, WaypointArrowSettings 4's row after Arrow scale; CHANGELOG v1.142.0,
     *The waypoint arrow's opacity*). Touches `modules/WaypointArrow.lua` (`WA.PATHS` gains
     `alpha = "waypoints.arrowAlpha"`), `defaults/Profile.lua` (`arrowAlpha = 1`, new key, no migration), the
     settings row count in `tests/test_options.lua`, locales (`ALPHA`/`ALPHA_TIP` words), a smoke row. Additive.
  2. **Toast opacity and sound channel** (Toast 6 `d.alpha`, `d.channel`, `SetAlpha`; CHANGELOG v1.142.0, *The
     toast's opacity and sound channel*). Touches `modules/Alerts.lua` (the `Toast:New` descriptor and
     `A.ToastStub`, which gains `SetAlpha`), the alerts settings rows, `defaults/Profile.lua` (`1`, `"Master"`), smoke
     rows. Additive.
- **Class C:** `LibKa0s-Callout-1.0` and `LibKa0s-Feed-1.0` remain unconsumed; this release changes only their
  settings, not the premise for adopting either. Not offered.
