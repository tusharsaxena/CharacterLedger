local _, NS = ...
-- modules/RowTooltip.lua — the row tooltip (design §6.2/§6.3, mockup "Tooltips", plan Task 3.3): the
-- numbers with the effective rank, the bar, every bonus source (a temp one with its time left), the
-- session's gains and the ETA (T4.3's session log, when loaded), the next rank and its trainer, a
-- weapon's distance to its cap, the gathering and fishing helpers (design §12 item 4), a stat's
-- markers and scale, what a stat or weapon-skill value does in game (NS.StatMeaning, GitHub issue #20), and the
-- click hints. Drawn on GameTooltip with one tooltip-style Widgets Bar laid
-- under its header; GameTooltip is never re-skinned (Skin's Tooltip is for library tooltips).
--
-- The layout is option A of the 2026-12-15 tooltip mockup (CL-TIP): the name with its numbers on the right and a
-- muted kind line under it (a stat: its bar scale), the bar; muted labels with body values; "What it means" (a
-- primary stat: "What it gives you") after a divider, a target group's rows indented under its muted sub-heading;
-- the footnotes after a divider at the foot; then the click hints, one per line, the key left and what it does
-- right. Every row tooltip opens at least RT.MIN_WIDTH wide (or the bar's room), so each wraps alike.
--
-- NS.RowTooltip.Lines(entry, kind, openFrom[, alt]) -> { { left, right, tone, rightTone } | { bar = true } |
--   { divider = true } }, pure; tones: body, muted, heading, accent, temp, perm, good, warn, bad.
-- NS.RowTooltip.Show(row), .ShowEntry(owner, entry, kind, opts), .Hide(row), .Bar()
--
-- `alt` (R6-SM-04, the Journal's Alts cells): { level, faction, race, specs } of another character, whose entry is its
-- snapshot row (modules/Alts.lua). The lines then leave out what only the player's own client knows: the bonus
-- breakdown (live buffs, items, racials), this session's gains and ETA (the log is the player's), the fishing
-- helper (the player's zone); the next rank, its trainer and a weapon's cap are that character's own.

NS.RowTooltip = {}
local RT = NS.RowTooltip
local L = NS.L
local Bar = NS.BarStyle   -- the bar's settings; the bar itself is NS.Widgets.Bar (AD-80-SM)
local DOT = " \194\183 "

-- The muted line under a skill's name: what kind of skill it is (CL-TIP).
local KIND_WORD = { primary = L["Primary skill"], secondary = L["Secondary skill"], weapon = L["Weapon skill"],
                    other = L["Other skill"] }

-- An indented row (CL-TIP): GameTooltip draws a line's leading spaces, so a row under a sub-heading starts in.
local INDENT = "    "
RT.INDENT = INDENT

-- The least width every row tooltip opens at, so each wraps alike (CL-TIP); the bar's own room wins when wider.
RT.MIN_WIDTH = 310

local function line(out, left, right, tone, rightTone)
    out[#out + 1] = { left = left, right = right, tone = tone or "body", rightTone = rightTone or tone or "body" }
end

-- ---------------------------------------------------------------------------------------------
-- Skill lines
-- ---------------------------------------------------------------------------------------------

--- The header (CL-TIP): the name with its numbers on the right, the kind of skill muted under it, the bar.
local function header(out, e)
    local mod = tonumber(e.modifier) or 0
    local text = NS.Widgets.BarText(e.rank, mod, e.max)
    if mod ~= 0 then text = text .. DOT .. L["effective %d"]:format(e.rank + mod) end
    line(out, e.name, text, "heading", "body")
    line(out, KIND_WORD[e.category] or L["Other skill"], nil, "muted")
    out[#out + 1] = { bar = true }
end

local function bonusLines(out, e)
    local b = NS.Bonuses and NS.Bonuses:Breakdown(e.key)
    local sources = b and b.sources or {}
    if #sources == 0 then
        line(out, L["Bonuses"], L["none"], "muted")
        return
    end
    line(out, L["Bonuses"], nil, "heading")
    for _, s in ipairs(sources) do
        local amount = ("%+d"):format(s.amount or 0)
        if s.kind == "temp" and s.expires then
            amount = amount .. DOT .. NS.Widgets.BarFormatTimer(s.expires - GetTime())
        end
        line(out, s.label, amount, "body", s.kind == "temp" and "temp" or "perm")
        out[#out].tone = s.kind == "temp" and "temp" or "perm"
    end
end

--- An ETA as the mockup reads it: "~30 m", "~14 h" (the Journal and the alerts).
function RT.FormatETA(sec)
    if sec < 3600 then return L["~%d m"]:format(math.max(1, math.floor(sec / 60 + 0.5))) end
    return L["~%d h"]:format(math.floor(sec / 3600 + 0.5))
end

--- An ETA as the row tooltip words it (CL-TIP): "about 26 min", "about 14 h".
function RT.AboutETA(sec)
    if sec < 3600 then return L["about %d min"]:format(math.max(1, math.floor(sec / 60 + 0.5))) end
    return L["about %d h"]:format(math.floor(sec / 3600 + 0.5))
end

local function sessionLines(out, e)
    local log = NS.Preview.Log()
    if not log then return end
    -- This skill's points and its rate over the whole session ("+6 \194\183 3 per hour").
    local gains = log:GainsFor(e.key)
    if gains > 0 then
        local rate = math.floor(log:Rate(math.huge, nil, e.key) + 0.5)
        line(out, L["This session"], L["+%d \194\183 %d per hour"]:format(gains, rate), "muted", "body")
    end
    local eta = log:ETA(e.key)
    if type(eta) == "number" then
        line(out, L["To %d"]:format(e.max), RT.AboutETA(eta), "muted", "body")
    end
end

local function trainerText(t)
    local text = ("%s, %s"):format(t.name, NS.Rows.Place(t))
    local learn = NS.Trainers.LearnNote(t)   -- GitHub issue #3: a book or quest, not a trainer
    if learn then text = text .. " \194\183 " .. learn end
    return NS.Specs and NS.Specs.WithRole(t, text) or text   -- GitHub issue #12: Melbin's school
end

local function rankLines(out, e, alt)
    local nr = NS.Trainers and (alt and NS.Trainers:NextRank(e.key, e.rank, e.max, alt.level, alt.faction, alt.race)
        or NS.Trainers:NextRank(e.key, e.rank, e.max))
    if not nr then return end
    line(out, L["Next rank"], L["%s at %d \194\183 Lv %d"]:format(nr.rankName, e.max, nr.minLevel), "muted", "body")
    if nr.trainers[1] then line(out, L["Trainer"], trainerText(nr.trainers[1]), "muted", "body") end
end

-- GitHub issue #12: the character's specializations, else the hint at the gate (NS.Specs.TooltipLines); another
-- character's from its snapshot (alt.specs), the player's from the spellbook over the stored record.
local function specLines(out, e, alt)
    local S = NS.Specs
    if not (S and S.For(e.key)) then return end
    local map, level = alt and alt.specs, alt and alt.level
    if not alt then map, level = S.Mine(), NS.Preview.Character().level end   -- the sample's level in test mode
    for _, l in ipairs(S.TooltipLines(map, e, level)) do
        line(out, l.left, l.right, l.tone, l.rightTone)
    end
end

local function weaponLines(out, e, alt)
    local level = tonumber(alt and alt.level or NS.Preview.Character().level) or 0
    local cap = NS.SkillHelpers.WeaponCap(level)
    line(out, (alt and L["Their cap (Lv %d)"] or L["Your cap (Lv %d)"]):format(level), tostring(cap), "muted", "body")
    local gap = cap - e.rank   -- the base rank's distance, as the weapon-gap alert measures it
    local tone, word = "good", L["fine"]
    if gap >= 25 then tone, word = "bad", L["far below"] elseif gap > 10 then tone, word = "warn", L["low"] end
    line(out, L["Below cap"], ("%d" .. DOT .. "%s"):format(math.max(gap, 0), word), "muted", tone)
end

-- GitHub issue #20: what the value does in game, with this character's numbers (NS.StatMeaning), under the
-- numbers while Bars > Main window tooltip > Explain stats and weapon skills is on. Its rows come in copies (the
-- memo's tables stay as they are): an indented one starts INDENT in, and a footnote goes to `notes`, which
-- footer draws at the tooltip's foot (CL-TIP).
local function meaningLines(out, notes, e, kind, alt)
    local lines = NS.StatMeaning and NS.StatMeaning.Lines(e, kind, alt) or {}
    if #lines == 0 then return end
    out[#out + 1] = { divider = true }
    for _, l in ipairs(lines) do
        if l.note then
            notes[#notes + 1] = l.left
        else
            line(out, l.indent and (INDENT .. l.left) or l.left, l.right, l.tone, l.rightTone)
        end
    end
end

--- The footnotes, after a divider: muted, one per line, wrapping.
local function footer(out, notes)
    if #notes == 0 then return end
    out[#out + 1] = { divider = true }
    for _, n in ipairs(notes) do line(out, n, nil, "muted") end
end

--- The rank that next raises the skinnable level: every 5 from 100, every 10 below.
local function skinBreakpoint(rank)
    if rank >= 100 then return rank - rank % 5 + 5 end
    return rank - rank % 10 + 10
end

local HELPERS = {}

-- Layout > Professions > Gathering hints' Gathering and fishing hints row (skills.helperTooltip).
local function helpersOn()
    return not (NS.GetSetting and NS.db and NS.GetSetting("skills.helperTooltip") == false)
end

function HELPERS.skinning(out, e)
    local H = NS.SkillHelpers
    line(out, L["Skinning %d: mobs up to Lv %d"]:format(e.rank, H.SkinnableLevel(e.rank)), nil, "body")
    local nxt = skinBreakpoint(e.rank)
    line(out, L["Next breakpoint: %d (mobs up to Lv %d)"]:format(nxt, H.SkinnableLevel(nxt)), nil, "muted")
end

local function nodeLines(out, e)
    local n = NS.SkillHelpers.Nodes(e.key, e.rank)
    if not n then return end
    local best = n.gatherable[#n.gatherable]
    if best then line(out, L["Can gather"], best.name, "muted", "body") end
    if n.next then line(out, L["Next"], L["%s at %d"]:format(n.next.name, n.next.need), "muted", "body") end
end
HELPERS.mining, HELPERS.herbalism = nodeLines, nodeLines

function HELPERS.fishing(out, e)
    local need = NS.SkillHelpers.FishingNeedHere()
    if not need then return end
    local zone = type(GetZoneText) == "function" and GetZoneText() or ""
    local mod = tonumber(e.modifier) or 0
    local ok = e.rank + mod >= need
    line(out, L["Fishing in %s needs ~%d (you: %d +%d)"]:format(zone, need, e.rank, mod),
        ok and L["no fish escape"] or L["fish will escape"], "body", ok and "good" or "warn")
end

-- The click hints, one per line, the key left and what it does right (CL-TIP), as Open a row from says (round 8,
-- R8-1): Go icon only names the Arrow (the go icon), Full row a Click anywhere on the row. A trainer row links
-- nothing, so it has no Shift-click line. A double line never wraps.
local ACTION = {
    secure = L["open the profession"], tradeskill = L["open the profession"], skills = L["Skills tab"],
    trainer = L["trainers and waypoint"], paperdoll = L["character panel"],
}
local NO_LINK = { trainer = true }

local function hint(out, kind, e, openFrom)
    if openFrom == "none" then return end   -- a row nothing opens from (the LDB tooltip's, SMW-07)
    out[#out + 1] = { divider = true }
    local target = NS.Interact.Target({ kind = kind, entry = e })
    if ACTION[target] then line(out, openFrom == "icon" and L["Arrow"] or L["Click"], ACTION[target], "muted") end
    if not NO_LINK[target] then line(out, L["Shift-click"], L["link in chat"], "muted") end
    line(out, L["Right-click"], L["menu"], "muted")
end

-- The helpers that read the player's own world (the zone's fishing need): never for another character.
local LIVE_HELPERS = { fishing = true }

local function skillLines(e, openFrom, alt)
    local out, notes = {}, {}
    if e.learned == false then
        line(out, e.name, nil, "heading")
        line(out, KIND_WORD[e.category] or L["Other skill"], nil, "muted")
        line(out, NS.Rows.UnlearnedText(e), nil, "muted")
        hint(out, "skill", e, openFrom)
        return out
    end
    header(out, e)
    if not alt then bonusLines(out, e) end
    out[#out + 1] = { divider = true }
    if not alt then sessionLines(out, e) end
    rankLines(out, e, alt)
    specLines(out, e, alt)
    if e.category == "weapon" or e.key == "defense" then weaponLines(out, e, alt) end
    meaningLines(out, notes, e, "skill", alt)
    if HELPERS[e.key] and helpersOn() and not (alt and LIVE_HELPERS[e.key]) then HELPERS[e.key](out, e) end
    footer(out, notes)
    hint(out, "skill", e, openFrom)
    return out
end

-- ---------------------------------------------------------------------------------------------
-- Stat lines
-- ---------------------------------------------------------------------------------------------

-- What a stat's full bar stands for (its catalog `ref`, defaults/Stats_Forever.lua; StatData resolves it into
-- e.ref): a plain number, the group's highest primary stat, the top threshold, the skill cap or the resist cap.
local SCALE = {
    number = L["Bar scale: %s is full"],
    maxInGroup = L["Bar scale: %s is full, your highest primary stat"],
    cap = L["Bar scale: %s is full, the top threshold"],
    skillCap = L["Bar scale: %s is full, the skill cap at your level"],
    resistCap = L["Bar scale: %s is full, the resist cap at your level"],
}

local function refSpecOf(key)
    for _, def in ipairs(NS.STAT_DEFS or {}) do if def.key == key then return def.ref end end
    return nil
end

--- The bar-scale line under a stat's name (CL-TIP), or nil with no reference (an alt's snapshot row has none).
function RT.ScaleText(e, pct)
    local ref = tonumber(e.ref)
    if not ref or ref <= 0 then return nil end
    local spec = refSpecOf(e.key)
    local value = (ref == math.floor(ref) and ("%d"):format(ref) or ("%.1f"):format(ref)) .. (pct or "")
    return (SCALE[type(spec) == "string" and spec or "number"] or SCALE.number):format(value)
end

local function statLines(e, openFrom, alt)
    local out, notes = {}, {}
    local pct = tostring(e.display or ""):find("%%") and "%" or ""
    line(out, e.label, e.display, "heading", "body")
    local scale = RT.ScaleText(e, pct)
    if scale then line(out, scale, nil, "muted") end
    out[#out + 1] = { bar = true }
    -- The threshold lines follow Bars > Main window > Marks > Thresholds in the row tooltip, as its bar does (R6-4).
    for _, m in ipairs(Bar.ShowMarkers("tooltip", "rowTooltip") and e.markers or {}) do
        line(out, ("\194\183 %s%s %s"):format(tostring(m.value or ""), pct, m.label or ""), nil, "muted")
    end
    meaningLines(out, notes, e, "stat", alt)
    footer(out, notes)
    hint(out, "stat", e, openFrom)
    return out
end

--- The tooltip's lines for a skill or stat entry; `openFrom` ("row", the default, or "icon": the
--- row's Open a row from, NS.Rows.OpenFrom) words the click hint; `alt` another character's (header): its
--- explanation is at that character's level, with no reading of the player's own client.
function RT.Lines(e, kind, openFrom, alt)
    local tree = NS.Tree.Kind(kind)   -- a tree family's row (SMW-08..10): its kind's own lines
    if tree then return tree.lines(e, alt) end
    if kind == "stat" then return statLines(e, openFrom, alt) end
    return skillLines(e, openFrom, alt)
end

-- ---------------------------------------------------------------------------------------------
-- Drawing on GameTooltip
-- ---------------------------------------------------------------------------------------------

-- A line's tone and its token. Lines on the stock GameTooltip read the gtip family, drawn for its
-- dark backing (the owner's U-7, skinning-§7); the good, warn and bad tones are meaning colors and
-- keep their semantic tokens.
local TONES = {
    body = "gtip.body", muted = "gtip.muted", heading = "gtip.title", accent = "gtip.title",
    good = "sem.good", warn = "sem.warn", bad = "sem.bad",
}
RT.TONES = TONES

local function toneColor(tone)
    if tone == "temp" then return Bar.PlayerColor("bonusTemp", "cl.bonusTemp", "rowTooltip") end
    if tone == "perm" then return Bar.PlayerColor("bonusPerm", "cl.bonusPerm", "rowTooltip") end
    return NS.SkinColor(TONES[tone] or "gtip.body") or NS.SkinColor("cl.barText")
end

local tipBar

function RT.Bar() return tipBar end

-- The bar's line, sized to Bars > Main window tooltip row height; back to auto height (0) with
-- the bar, since GameTooltip keeps a font string's height for whoever fills the line next.
local sizedLine

-- The tooltip's own settings (Bars > Main window tooltip > Size, owner feedback round 4).
local function tipSettings()
    local t = NS.db and NS.db.profile.tooltips
    return t and t.row or NS.defaults.profile.tooltips.row
end

--- The one tooltip bar, on GameTooltip, down with its sized line. It goes with the tooltip's CONTENT,
--- not only with the tooltip: SetOwner on a shown GameTooltip clears it (OnTooltipCleared) without
--- hiding it, and a bar hidden by OnHide alone stayed on screen over whatever the tooltip showed next,
--- the broker feed's rows among them (feedback round 2, FB-9). NS.Chrome.MarkTip runs it on either.
local function hideBar()
    if tipBar then tipBar:Hide() end
    if sizedLine then sizedLine:SetHeight(0) sizedLine = nil end
end

local function ensureBar()
    if tipBar then return tipBar end
    tipBar = NS.Widgets.Bar(GameTooltip, Bar.Opts("tooltip", "rowTooltip"))
    return tipBar
end

local function addLine(l)
    local c, r = toneColor(l.tone), toneColor(l.rightTone)
    if l.right then
        GameTooltip:AddDoubleLine(l.left, l.right, c[1], c[2], c[3], r[1], r[2], r[3])
    else
        GameTooltip:AddLine(l.left, c[1], c[2], c[3], true)
    end
end

local function sizeBarLine(n)
    local fs = _G["GameTooltipTextLeft" .. n]
    if not (fs and fs.SetHeight) then return end
    fs:SetHeight(Bar.TooltipRowHeight("tooltip"))
    sizedLine = fs
end

local function placeBar(entry, kind, n)
    local b = ensureBar()
    b:ApplyStyle(Bar.Resolve("tooltip", "rowTooltip"))   -- each show, so a skin switch since the last one lands
    local anchor = _G["GameTooltipTextLeft" .. n]
    b:ClearAllPoints()
    if anchor then
        local w = tonumber(tipSettings().barWidth) or 200   -- Bar width (px)
        b:SetPoint("LEFT", anchor, "LEFT", 0, 0)
        b:SetWidth(w)
        b.knownWidth = w   -- the width Layout uses when the tooltip answers its own as secret
    end
    local tree = NS.Tree.Kind(kind)
    local v = tree and tree.values(entry, "rowTooltip")
    if not v then
        local stat = kind == "stat"
        v = stat and NS.Rows.StatValues(entry) or (NS.Rows.SkillValues(entry))
        v.color = NS.Rows.FillColor(entry, stat, "rowTooltip")   -- the row's own fill: Color mode, the palette, Bar color
    end
    b:SetValues(v)
    b:Show()
end

--- Show `row`'s tooltip. A row is a BODY element (standalone-windows, *Tooltip placement*;
--- LibKa0s#92, AD-92-SM): owned at ANCHOR_NONE, filled, shown, then placed beside its window group
--- (NS.Chrome.PlaceBeside, the group GroupOf: the main window, the detached or merged HUD, the
--- broker panel), right when it fits and otherwise left, level with the row. It was owned at
--- ANCHOR_RIGHT, the corner offset the rule retires. The bar is laid after the placement.
function RT.Show(row)
    if not row then return end
    return RT.ShowEntry(row, row.entry, row.kind, { openFrom = NS.Rows.OpenFrom(row) })
end

--- Show `entry`'s tooltip (its `kind`'s lines and bar) owned by `owner`, as RT.Show does for a row. `opts`:
--- { openFrom (the hint's wording; "none" for none), alt (RT.Lines), group (the window PlaceBeside sets it
--- beside; nil, the owner's own group) }. The Journal's Alts cells call it with their character (R6-SM-04).
function RT.ShowEntry(owner, entry, kind, opts)
    if not (GameTooltip and owner and entry) then return end
    opts = opts or {}
    hideBar()   -- shown again below only when this row's lines ask for it
    GameTooltip:SetOwner(owner, "ANCHOR_NONE")
    local n = 0
    local barAt
    for _, l in ipairs(RT.Lines(entry, kind, opts.openFrom, opts.alt)) do
        if l.bar then
            GameTooltip:AddLine(" ")
            n = n + 1
            barAt = n
        elseif l.divider then
            GameTooltip:AddLine(" ")
            n = n + 1
        else
            addLine(l)
            n = n + 1
        end
    end
    if barAt then sizeBarLine(barAt) end
    -- Its Font size on this tooltip's lines, and room for its Bar width (px). GameTooltip is
    -- shared: its lines' fonts and its least width go back for the next owner, and the bar goes down,
    -- when it clears or hides (LibKa0s-TooltipBlock's block, through NS.Chrome).
    local t = tipSettings()
    NS.Chrome.MarkTip(GameTooltip, hideBar)
    NS.Chrome.TooltipFontSize(GameTooltip, t.fontSize, "row")
    -- The least width (CL-TIP): RT.MIN_WIDTH, or the bar's room when that is wider, so every row tooltip wraps alike.
    NS.Chrome.TipWidth(GameTooltip, math.max(RT.MIN_WIDTH, barAt and (tonumber(t.barWidth) or 200) + 20 or 0))
    GameTooltip:Show()
    NS.Chrome.PlaceBeside(GameTooltip, owner, opts.group)
    if barAt then placeBar(entry, kind, barAt) end
end

function RT.Hide(row)
    if GameTooltip and GameTooltip:IsOwned(row) then GameTooltip:Hide() end
end
