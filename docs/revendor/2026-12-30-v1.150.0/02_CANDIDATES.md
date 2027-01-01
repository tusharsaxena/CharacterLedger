# Candidates: LibKa0s v1.149.0 -> v1.150.0

Read from the library's `CHANGELOG.md` block v1.150.0.

## Delivered by the copy alone

Nothing this addon uses in game.

## Candidates

None to ask. The range adds one surface:

| Surface | What it is | Why it is not asked |
|---|---|---|
| `RecipeTaught(spellID)` (TradeCraft#8), `docs/api/ForeverDB/version-12.6.3.1.1.2-docs.md` | Who and what teaches a recipe | It reads ForeverDB. The owner's settled ruling is that this addon reads none (ISF-SM-01, `tests/test_no_foreverdb.lua:1`), and nothing in this range changes that |
