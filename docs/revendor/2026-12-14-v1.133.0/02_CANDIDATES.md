# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0`, the tag's `CHANGELOG.md` v1.133.0 block (*What a
consumer owes*), and `docs/api/DebugLog/version-24.17.2.6-docs.md`.

## A. Delivered on the copy

- **DebugLogWindow 6** (LK-139, LibKa0s#139, ruling D9): the `/cl debug` console carries the stock minimize mark and
  folds to its title bar, session-only, with no host wiring. The host owes only the icon declaration (01, 3g).

## B. Host change required

None from this tag. The windows' adoption of the stock mark and `W.Fold` (WidgetsHeader 5, declined "not now" in the
v1.132.0 bundle) is now owed by WowAddonStandards v2.132.0's *The minimize mark* and runs as its own item, MIN-CL.

## C. Whole-module adoption

None: no major is new.
