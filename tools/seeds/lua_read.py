#!/usr/bin/env python3
"""tools/seeds/lua_read.py: the Lua literal reader and the seed-file readers behind seeds.py.

Reads Character Ledger's hand-made seed tables under defaults/ (Trainers_Forever.lua, the learn
sources in it, Fishing_Forever.lua, SkillCatalog_Forever.lua, Gathering_Forever.lua,
Specializations_Forever.lua) into plain
Python values. Peeled out of seeds.py (GitHub issue #21, the 1500-line cap); seeds.py re-exports
every name here, so `seeds.read_seeds` and the rest keep working. seeds.py's docstring is the
reference for what the values mean.

Python 3.8+ and its standard library only.
"""

from __future__ import annotations

import re
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent.parent
DEFAULTS = REPO / "defaults"


# ---------------------------------------------------------------------------
# A small Lua literal reader (strings, numbers, names, L["..."], tables, call argument lists)
# ---------------------------------------------------------------------------

class LuaTable:
    def __init__(self):
        self.items: list = []
        self.fields: dict = {}


class Name(str):
    """A bare Lua name (an upvalue such as J or E), kept as its text."""


_TOKEN = re.compile(r"""\s+|--[^\n]*|"((?:[^"\\]|\\.)*)"|'((?:[^'\\]|\\.)*)'|(-?\d+(?:\.\d+)?)|([A-Za-z_]\w*)|(.)""",
                    re.S)


def _unescape(text: str) -> str:
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), text)


def read_lua(text: str, pos: int):
    """`(value, end)` of the Lua literal starting at `text[pos]` (a `{` table or a `(` argument
    list, read as a table). Raises ValueError on anything it does not know."""
    tokens = _tokens(text, pos)
    value = _value(tokens)
    return value, tokens.end


class _Tokens:
    def __init__(self, text: str, pos: int):
        self.text, self.pos, self.peeked, self.end = text, pos, None, pos

    def next(self):
        if self.peeked is not None:
            tok, self.peeked = self.peeked, None
            return tok
        while self.pos < len(self.text):
            m = _TOKEN.match(self.text, self.pos)
            self.pos = m.end()
            self.end = self.pos
            if m.group(1) is not None or m.group(2) is not None:
                return ("str", _unescape(m.group(1) if m.group(1) is not None else m.group(2)))
            if m.group(3) is not None:
                num = m.group(3)
                return ("num", float(num) if "." in num else int(num))
            if m.group(4) is not None:
                return ("name", m.group(4))
            if m.group(5) is not None:
                return ("sym", m.group(5))
        return ("eof", None)

    def peek(self):
        if self.peeked is None:
            self.peeked = self.next()
        return self.peeked


def _tokens(text: str, pos: int) -> _Tokens:
    return _Tokens(text, pos)


def _value(t: _Tokens):
    kind, val = t.next()
    if kind == "sym" and val in "{(":
        return _table(t, "}" if val == "{" else ")")
    if kind in ("str", "num"):
        return val
    if kind == "name":
        if val in ("true", "false"):
            return val == "true"
        if val == "nil":
            return None
        if val == "L" and t.peek() == ("sym", "["):
            t.next()
            k, s = t.next()
            if k != "str" or t.next() != ("sym", "]"):
                raise ValueError("L[ must hold one string")
            return s
        return Name(val)
    raise ValueError("unexpected %s %r at %d" % (kind, val, t.pos))


def _table(t: _Tokens, close: str) -> LuaTable:
    out = LuaTable()
    while True:
        if t.peek() == ("sym", close):
            t.next()
            return out
        kind, val = t.peek()
        if kind == "name":
            t.next()
            if t.peek() == ("sym", "="):
                t.next()
                out.fields[val] = _value(t)
            else:
                out.items.append(_after_name(t, val))
        else:
            out.items.append(_value(t))
        sep = t.next()
        if sep == ("sym", close):
            return out
        if sep not in (("sym", ","), ("sym", ";")):
            raise ValueError("expected , or %s, got %r" % (close, sep))


def _after_name(t: _Tokens, name: str):
    """A bare name already consumed as an item: L["x"], or a plain name."""
    if name == "L" and t.peek() == ("sym", "["):
        t.next()
        k, s = t.next()
        if k != "str" or t.next() != ("sym", "]"):
            raise ValueError("L[ must hold one string")
        return s
    if name in ("true", "false"):
        return name == "true"
    if name == "nil":
        return None
    return Name(name)


def _read_at(text: str, marker: str, opener: str = "{"):
    """The literal opened by the first `opener` after `marker`; SystemExit when `marker` is absent."""
    at = text.find(marker)
    if at < 0:
        raise SystemExit("seed parse: %r not found; the file's shape changed, so update the reader." % marker)
    start = text.index(opener, at + len(marker))
    return read_lua(text, start)[0]


# ---------------------------------------------------------------------------
# The seed files
# ---------------------------------------------------------------------------

def slug(name: str) -> str:
    """defaults/Trainers_Forever.lua's slug(): the record id when a row names none."""
    return re.sub(r"[^A-Za-z0-9]+", "_", name.lower()).strip("_")


# The add{} fields the trainer reader resolves, and how each value may be written: `{ r[N] }`,
# `r[N]`, `c.<field>` (city()'s head table), or a literal (a string, a number, a `{ ... }` table).
_ADD_FIELDS = ("name", "faction", "city", "subzone", "mapName", "mapID", "teaches", "npcID", "x", "y")
_ADD_FIELD = re.compile(r"\b(%s)\s*=\s*(?:\{\s*r\[(\d+)\]\s*\}|r\[(\d+)\]|c\.(\w+)|(\{[^{}]*\}|\"(?:[^\"\\\\]|\\\\.)*\"|-?\d+(?:\.\d+)?))"
                        % "|".join(_ADD_FIELDS))


def _close_brace(text: str, start: int) -> int:
    """The index just past the `}` that closes the `{` at `text[start]` (strings and comments skipped)."""
    depth, i = 0, start
    while i < len(text):
        ch = text[i]
        if ch in "\"'":
            j = i + 1
            while text[j] != ch:
                j += 2 if text[j] == "\\" else 1
            i = j
        elif text.startswith("--", i):
            i = text.find("\n", i)
            if i < 0:
                break
        elif ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise SystemExit("seed parse: an unclosed add{ at %d; update read_trainers." % start)


def _add_spec(body: str) -> dict:
    """`{field: (how, value)}` out of one add{ ... } body: ("wrap", N), ("row", N), ("head", name) or
    ("lit", value)."""
    spec = {}
    for m in _ADD_FIELD.finditer(body):
        field, wrap, row, head, lit = m.groups()
        if wrap:
            spec[field] = ("wrap", int(wrap))
        elif row:
            spec[field] = ("row", int(row))
        elif head:
            spec[field] = ("head", head)
        else:
            spec[field] = ("lit", read_lua("{" + lit + "}", 0)[0].items[0])
    return spec


def _plain(value):
    return list(value.items) if isinstance(value, LuaTable) else value


def _record(spec: dict, row: list, head=None) -> dict:
    out = {"subzone": None, "npcID": None, "x": None, "y": None}
    for field, (how, val) in spec.items():
        if how == "wrap":
            out[field] = [row[val - 1]]
        elif how == "row":
            out[field] = _plain(row[val - 1]) if val <= len(row) else None
        elif how == "head":
            out[field] = head.fields.get(val) if head is not None else None
        else:
            out[field] = _plain(val)
    missing = [f for f in ("name", "faction", "city", "mapName", "mapID", "teaches") if out.get(f) is None]
    if missing:
        raise SystemExit("seed parse: a trainer record without %s (%r); update read_trainers."
                         % (", ".join(missing), out.get("name")))
    return out


def _add_in(text: str, at: int, stop: int) -> dict:
    """The field spec of the first add{ between `at` and `stop`."""
    m = re.compile(r"\badd\s*\{").search(text, at, stop)
    if not m:
        raise SystemExit("seed parse: a trainer block with no add{ (at %d); update read_trainers." % at)
    brace = m.end() - 1
    return _add_spec(text[brace:_close_brace(text, brace)])


def read_trainers(text: str) -> list[dict]:
    """Every trainer record, in file order: each `city()` call, each `for _, r in ipairs({...}) do
    add{...} end` loop, and each standalone `add{...}`. Field positions are read from the add{} the
    rows feed (its `r[N]` references), so a reordered or widened row shape needs no reader change."""
    out: list[dict] = []
    fn = re.search(r"^local function city\(", text, re.M)
    city_spec = _add_in(text, fn.end(), text.index("\nend", fn.end())) if fn else None
    blocks = []
    for m in re.finditer(r"^city\(", text, re.M):
        blocks.append((m.start(), "city", m))
    for m in re.finditer(r"^for _, r in ipairs\(", text, re.M):
        blocks.append((m.start(), "loop", m))
    for m in re.finditer(r"^add\s*\{", text, re.M):
        blocks.append((m.start(), "add", m))
    for _at, kind, m in sorted(blocks, key=lambda b: b[0]):
        if kind == "city":
            if city_spec is None:
                raise SystemExit("seed parse: city() rows but no `local function city`; update read_trainers.")
            call, _end = read_lua(text, m.end() - 1)
            head, rows = call.items[0], call.items[1]
            out += [_record(city_spec, r.items, head) for r in rows.items]
        elif kind == "loop":
            rows, end = read_lua(text, m.end())
            stop = re.compile(r"^end\b", re.M).search(text, end)
            spec = _add_in(text, end, stop.start() if stop else len(text))
            out += [_record(spec, r.items) for r in rows.items]
        else:
            rec, _end = read_lua(text, m.end() - 1)
            out.append(_record({k: ("lit", v) for k, v in rec.fields.items() if k in _ADD_FIELDS}, []))
    seen: dict[str, str] = {}
    for rec in out:
        rec["id"] = slug(rec["name"])
        if rec["id"] in seen:
            raise SystemExit("seed parse: two trainers share the id %r." % rec["id"])
        seen[rec["id"]] = rec["name"]
    return out


_LEARN_DEF = re.compile(r"^local (\w+) = \{ kind = ", re.M)


def read_learn(text: str) -> list[dict]:
    """Every `learn` table of defaults/Trainers_Forever.lua (`local X = { kind = "book"|"quest", ... }`,
    GitHub issue #4): `{id: book.<itemID>|quest.<questID>, kind, ident, name, skill, minSkill,
    minLevel, cost}`, in file order."""
    out = []
    for m in _LEARN_DEF.finditer(text):
        tab = read_lua(text, text.index("{", m.start()))[0].fields
        kind = tab.get("kind")
        if kind not in ("book", "quest"):
            raise SystemExit("seed parse: learn table %s has kind %r; update read_learn." % (m.group(1), kind))
        ident = tab.get("itemID" if kind == "book" else "questID")
        name = tab.get("item" if kind == "book" else "quest")
        if not isinstance(ident, int) or not name:
            raise SystemExit("seed parse: learn table %s names no id or name; update read_learn." % m.group(1))
        out.append({"id": "%s.%d" % (kind, ident), "kind": kind, "ident": ident, "name": name,
                    "skill": tab.get("skill"), "minSkill": tab.get("minSkill"), "minLevel": tab.get("minLevel"),
                    "cost": tab.get("cost")})
    return out


def read_gathering(text: str) -> list[dict]:
    """Every node row of defaults/Gathering_Forever.lua: `{id: <list>.<slug>, list, name, need}`."""
    tab = _read_at(text, "NS.Gathering_Forever =")
    out = []
    for lst in sorted(tab.fields):
        for row in tab.fields[lst].items:
            out.append({"id": "%s.%s" % (lst, slug(row.fields["name"])), "list": lst,
                        "name": row.fields["name"], "need": row.fields.get("need")})
    return out


def read_fishing(text: str) -> list[dict]:
    zones = _read_at(text, "zones =")
    return [{"zone": z.items[0], "id": z.items[1], "level": z.items[2]} for z in zones.items]


def read_catalog(text: str) -> dict:
    """`{keys: {key: {name, kind, openSpell, aliases}}, skillLineIDs, aliasIDs, openSpellIDs,
    iconSpellIDs}` out of defaults/SkillCatalog_Forever.lua."""
    keys: dict[str, dict] = {}
    body_at = text.index("NS.SkillCatalog = {")
    body_end = text.index("\n}\n", body_at)
    body = text[body_at:body_end]
    for m in re.finditer(r"^\s+(\w+)\s*=\s*(craft|gather|weapon)\(", body, re.M):
        args, _end = read_lua(body, m.end() - 1)
        a = args.items
        name = a[0]
        if m.group(2) == "craft":
            open_spell = a[3] if len(a) > 3 else name
        elif m.group(2) == "gather":
            open_spell = a[3] if len(a) > 3 else None
        else:
            open_spell = None
        keys[m.group(1)] = {"name": name, "kind": m.group(2), "openSpell": open_spell, "aliases": []}
    for m in re.finditer(r"^\s+(\w+)\s*=\s*\{\s*category =", body, re.M):
        tab, _end = read_lua(body, body.index("{", m.start()))
        aliases = tab.fields.get("aliases")
        keys[m.group(1)] = {"name": tab.fields["name"], "kind": tab.fields["kind"], "openSpell": None,
                            "aliases": list(aliases.items) if aliases else []}

    def ids(marker: str) -> dict:
        return {k: v for k, v in _read_at(text, marker).fields.items()}

    return {"keys": keys, "skillLineIDs": ids("local SKILL_LINE_IDS ="),
            "aliasIDs": list(_read_at(text, "NS.SkillCatalog.riding.aliasIDs =").items),
            "openSpellIDs": ids("local OPEN_SPELL_IDS ="), "iconSpellIDs": ids("local ICON_SPELL_IDS =")}


def read_specs(text: str) -> list[dict]:
    """Every specialization of defaults/Specializations_Forever.lua (GitHub issue #12): `{id: <key>.<spec>,
    profession, spec, name, spellID, spell, minSkill, minLevel, npcs: [{id: <spec>.<slug>, name, npcID,
    faction, city, subzone, mapName, mapID, x, y, teaches: [profession], quest: {id: quest.<questID>,
    kind, ident, name, skill, minSkill, minLevel}|None}]}`, professions sorted, specs in file order."""
    tab = _read_at(text, "NS.Specializations_Forever =")
    out = []
    for key in sorted(tab.fields):
        for spec in tab.fields[key].items:
            f = spec.fields
            npcs = []
            for n in f["npcs"].items:
                nf = n.fields
                q = nf.get("quest")
                quest = None
                if q is not None:
                    quest = {"id": "quest.%d" % q.fields["questID"], "kind": "quest", "ident": q.fields["questID"],
                             "name": q.fields["quest"], "skill": key, "minSkill": f.get("minSkill"),
                             "minLevel": f.get("minLevel")}
                npcs.append({"id": "%s.%s" % (f["id"], slug(nf["name"])), "name": nf["name"], "npcID": nf.get("npcID"),
                             "faction": nf.get("faction"), "city": nf.get("city"), "subzone": nf.get("subzone"),
                             "mapName": nf.get("mapName"), "mapID": nf.get("mapID"), "x": nf.get("x"), "y": nf.get("y"),
                             "teaches": [key], "quest": quest})
            out.append({"id": "%s.%s" % (key, f["id"]), "profession": key, "spec": f["id"], "name": f["name"],
                        "spellID": f.get("spellID"), "spell": f.get("spell"), "minSkill": f.get("minSkill"),
                        "minLevel": f.get("minLevel"), "npcs": npcs})
    return out


def read_seeds(defaults: Path = DEFAULTS) -> dict:
    def text(name: str) -> str:
        return (defaults / name).read_bytes().decode("utf-8").replace("\r\n", "\n")

    trainers = text("Trainers_Forever.lua")
    seeds = {"trainers": read_trainers(trainers), "learn": read_learn(trainers),
             "fishing": read_fishing(text("Fishing_Forever.lua")),
             "catalog": read_catalog(text("SkillCatalog_Forever.lua")),
             "gathering": read_gathering(text("Gathering_Forever.lua")),
             "specs": read_specs(text("Specializations_Forever.lua"))}
    return seeds
