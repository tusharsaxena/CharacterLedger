#!/usr/bin/env python3
"""tools/seeds/source.py: the pinned wago.tools build's tables behind seeds.py.

The build lookup, the streamed and cached table fetch, the CSV row iterator and DB, the facts the
checks read out of the tables. Peeled out of seeds.py (GitHub issue #21, the 1500-line cap);
seeds.py re-exports every name here. seeds.py's docstring is the reference for the fetch rules
(`?build=` always, a real User-Agent, the git-ignored cache).

Python 3.8+ and its standard library only.
"""

from __future__ import annotations

import csv
import gzip
import io
import json
import shutil
import sys
import urllib.error
import urllib.request
from collections import defaultdict
from pathlib import Path

BUILDS_URL = "https://wago.tools/api/builds"
TABLE_URL = "https://wago.tools/db2/%s/csv?build=%s"
USER_AGENT = "CharacterLedger-seed-check"
CHUNK = 1 << 16

# Ids the build must have, chosen from the game: a short or wrong table is a failed run, never a
# plausible diff.
SENTINELS = (
    ("UiMap", "1453", "Name_lang", "Stormwind City"),
    ("UiMap", "1445", "Name_lang", "Dustwallow Marsh"),
    ("AreaTable", "1519", "AreaName_lang", "Stormwind City"),
    ("AreaTable", "35", "AreaName_lang", "Booty Bay"),
    ("Map", "0", "MapName_lang", "Eastern Kingdoms"),
    ("Map", "1", "MapName_lang", "Kalimdor"),
    ("SkillLine", "356", "DisplayName_lang", "Fishing"),
    ("SkillLine", "43", "DisplayName_lang", "Swords"),
    ("SpellName", "2259", "Name_lang", "Alchemy"),
    ("ItemSparse", "16072", "Display_lang", "Expert Cookbook"),
)


def log(msg: str) -> None:
    print(msg, file=sys.stderr)


# ---------------------------------------------------------------------------
# The build's tables
# ---------------------------------------------------------------------------

def http_get(url: str, accept: str = "text/csv"):
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": accept})
    try:
        return urllib.request.urlopen(req, timeout=300)
    except urllib.error.HTTPError as err:   # 403: the User-Agent; 400: the table is not on the build
        raise SystemExit("HTTP %s fetching %s: %s" % (err.code, url, err.reason))
    except urllib.error.URLError as err:
        raise SystemExit("Could not reach %s: %s (a run that is not --replay needs the network)" % (url, err.reason))


def live_build(product: str) -> dict:
    """The newest live (non-background-download) build the builds API lists for `product`:
    `{version, created_at}`."""
    data = json.load(http_get(BUILDS_URL, accept="application/json"))
    builds = [b for b in data.get(product) or [] if not b.get("is_bgdl")]   # a background download is not live
    if not builds:
        raise SystemExit("The builds API lists no %r builds; pass --build." % product)
    return {"version": builds[0]["version"], "created_at": builds[0].get("created_at", "")}


def fetch_table(table: str, build: str, cache_dir: Path) -> Path:
    """One table's CSV in the per-build cache, streamed to a .part file renamed on completion."""
    path = cache_dir / build / ("%s.csv" % table)
    if path.exists():
        return path
    path.parent.mkdir(parents=True, exist_ok=True)
    part = path.with_suffix(".csv.part")
    log("  fetching %s ..." % (TABLE_URL % (table, build)))
    with http_get(TABLE_URL % (table, build)) as resp, part.open("wb") as out:
        shutil.copyfileobj(resp, out, CHUNK)
    part.replace(path)
    return path


def iter_rows(path: Path):
    """The rows of a `.csv` or `.csv.gz`, streamed, as dicts keyed by header name."""
    if path.suffix == ".gz":
        handle = io.TextIOWrapper(gzip.open(path, "rb"), encoding="utf-8", newline="")
    else:
        handle = path.open("r", encoding="utf-8", newline="")
    with handle:
        yield from csv.DictReader(handle)


class DB:
    """The facts the checks read, out of the tables `{name: path}`."""

    def __init__(self, tables: dict[str, Path]):
        self.uimap = {int(r["ID"]): {"name": r["Name_lang"], "type": int(r["Type"]), "parent": int(r["ParentUiMapID"])}
                      for r in iter_rows(tables["UiMap"])}
        self.ui_areas: dict[int, set] = defaultdict(set)
        self.ui_maps: dict[int, set] = defaultdict(set)
        for r in iter_rows(tables["UiMapAssignment"]):
            ui = int(r["UiMapID"])
            if int(r["AreaID"]):
                self.ui_areas[ui].add(int(r["AreaID"]))
            self.ui_maps[ui].add(int(r["MapID"]))
        self.maps = {int(r["ID"]): r["MapName_lang"] for r in iter_rows(tables["Map"])}
        self.areas = {int(r["ID"]): {"name": r["AreaName_lang"], "parent": int(r["ParentAreaID"])}
                      for r in iter_rows(tables["AreaTable"])}
        self.children: dict[int, set] = defaultdict(set)
        for aid, a in self.areas.items():
            self.children[a["parent"]].add(aid)
        self.wmo: dict[str, set] = defaultdict(set)
        for r in iter_rows(tables["WMOAreaTable"]):
            self.wmo[r["AreaName_lang"]].add(int(r["AreaTableID"]))
        self.area_by_name: dict[str, set] = defaultdict(set)
        for aid, a in self.areas.items():
            self.area_by_name[a["name"]].add(aid)
        self.skills = {int(r["ID"]): {"name": r["DisplayName_lang"], "category": r["CategoryID"],
                                      "parent": int(r["ParentSkillLineID"] or 0), "flags": int(r["Flags"] or 0)}
                       for r in iter_rows(tables["SkillLine"])}
        self.spells = {int(r["ID"]): r["Name_lang"] for r in iter_rows(tables["SpellName"])}
        self.creatures = {r["Name_lang"] for r in iter_rows(tables["Creature"])}
        self.items = {int(r["ID"]): {"name": r["Display_lang"], "buy": int(r["BuyPrice"] or 0),
                                     "level": int(r["RequiredLevel"] or 0), "skill": int(r["RequiredSkill"] or 0),
                                     "rank": int(r["RequiredSkillRank"] or 0)}
                      for r in iter_rows(tables["ItemSparse"])}
        self._raw = tables

    def sentinels(self) -> list[str]:
        facts = {"UiMap": lambda i: self.uimap.get(i, {}).get("name"),
                 "AreaTable": lambda i: self.areas.get(i, {}).get("name"),
                 "Map": lambda i: self.maps.get(i),
                 "SkillLine": lambda i: self.skills.get(i, {}).get("name"),
                 "SpellName": lambda i: self.spells.get(i),
                 "ItemSparse": lambda i: self.items.get(i, {}).get("name")}
        missing = ["%s %s is %r, expected %r" % (t, i, facts[t](int(i)), want)
                   for t, i, _col, want in SENTINELS if facts[t](int(i)) != want]
        if not self.wmo.get("The Great Forge"):
            missing.append("WMOAreaTable has no 'The Great Forge'")
        return missing

    def zone_areas(self, ui_map: int) -> set:
        """Every AreaTable id under the UiMap's assigned areas (the areas and all their children)."""
        todo, seen = list(self.ui_areas.get(ui_map, ())), set()
        while todo:
            aid = todo.pop()
            if aid in seen:
                continue
            seen.add(aid)
            todo.extend(self.children.get(aid, ()))
        return seen

    def place_status(self, name: str, ui_map: int) -> str:
        """`ok`, `elsewhere` (the name exists under another zone) or `unknown`."""
        under = self.zone_areas(ui_map)
        ids = self.area_by_name.get(name, set()) | self.wmo.get(name, set())
        if ids & under:
            return "ok"
        return "elsewhere" if ids else "unknown"
