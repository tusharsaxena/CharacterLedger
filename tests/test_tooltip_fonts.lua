-- tests/test_tooltip_fonts.lua — Tooltips > Font size and the least width on the shared GameTooltip
-- (owner feedback round 4), the row tooltip and the LDB tooltip's Classic style: what each line is
-- drawn in while the tooltip is up, and what the next owner of GameTooltip finds once it hides or
-- clears. Drawn through LibKa0s-TooltipBlock-1.0's block (RV124A-CL): a line is pointed at a font
-- object of the block's, never given an explicit SetFont (which beat the string's own font object
-- until a reload), and the width is put back for the next owner.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local FACE = "Fonts\\FRIZQT__.TTF"
local LINES = 40

local function set(path, value)
    local ok, err = NS.SetByPath(path, value)
    assertTrue(ok, "write " .. path .. ": " .. tostring(err))
    M.__fireTimers()
end

--- A font object as the client's CreateFont makes one: a font, a shadow and a justification.
local function fontObject(face, size, flags)
    local o = { font = { face, size, flags or "" }, shadow = { 1, -1 }, shadowColor = { 0, 0, 0, 1 }, justify = "LEFT" }
    function o:SetFont(f, s, fl) self.font = { f, s, fl or "" } end
    function o:GetFont() return self.font[1], self.font[2], self.font[3] end
    function o:SetShadowOffset(x, y) self.shadow = { x, y } end
    function o:GetShadowOffset() return self.shadow[1], self.shadow[2] end
    function o:SetShadowColor(r, g, b, a) self.shadowColor = { r, g, b, a } end
    function o:GetShadowColor() return unpack(self.shadowColor) end
    function o:SetJustifyH(j) self.justify = j end
    function o:GetJustifyH() return self.justify end
    return o
end

--- The client's CreateFont, for the length of `fn` (the kit has none): the block makes its role fonts
--- with it. Put back afterward, so no other suite's skin path sees it.
local function withCreateFont(fn)
    local prev = rawget(M, "CreateFont")
    rawset(M, "CreateFont", function(name)
        local o = fontObject(FACE, 12)
        if name then _G[name] = o end
        return o
    end)
    local ok, err = pcall(fn)
    rawset(M, "CreateFont", prev)
    if not ok then error(err, 0) end
end

--- `tip` dressed as the client's GameTooltip named `name`: its lines' font strings (TextLeftN and
--- TextRightN, each in the client's font object: the header's for line 1, the body's below), a line
--- count, SetOwner and ClearLines clearing it (OnTooltipCleared), a shown one's Hide firing OnHide, a recorded
--- minimum width. Answers the strings by key ("Left1", "Right2", ...), the two font objects, and the
--- undo.
local function dress(tip, name)
    local holder = M.CreateFrame("Frame", nil, M.UIParent)
    local header, body = fontObject(FACE, 14), fontObject(FACE, 12)
    local strings = {}
    for n = 1, LINES do
        for _, side in ipairs({ "Left", "Right" }) do
            local fs = holder:CreateFontString()
            fs:SetFontObject(n == 1 and header or body)
            _G[name .. "Text" .. side .. n] = fs
            strings[side .. n] = fs
        end
    end
    local lines = 0
    local function clear(self)
        lines = 0
        self:__fire("OnTooltipCleared")
    end
    local methods = {
        GetName = function() return name end,
        NumLines = function() return lines end,
        AddLine = function() lines = lines + 1 end,
        AddDoubleLine = function() lines = lines + 1 end,
        ClearLines = clear,
        SetOwner = function(self, o) self.__owner = o clear(self) end,
        GetOwner = function(self) return self.__owner end,
        IsOwned = function(self, o) return self.__owner == o end,
        Hide = function(self)   -- as the client: a hidden frame's Hide fires nothing
            if not self.__shown then return end
            self.__shown = false
            self:__fire("OnHide")
        end,
        HasScript = function(_, script) return script == "OnHide" or script == "OnTooltipCleared" end,
        SetMinimumWidth = function(self, w) self.minWidth = w end,
        GetFrameLevel = function() return 1 end,   -- the base GameTooltip has no layers (the mini bars read it)
        -- Regions of its own, as the client's (LibKa0s#142: the TooltipBlock's rules and bands are made on the
        -- tooltip; the kit's plain stand-in answers itself, so a rule's Hide would hide the tooltip).
        CreateTexture = function(_, ...) return holder:CreateTexture(...) end,
        CreateFontString = function(_, ...) return holder:CreateFontString(...) end,
    }
    local saved = {}
    for k, f in pairs(methods) do saved[k] = rawget(tip, k) rawset(tip, k, f) end
    tip.minWidth = 0
    local function undo()
        tip:Hide()
        for k in pairs(methods) do rawset(tip, k, saved[k]) end
        tip.minWidth = nil
        for k in pairs(strings) do _G[name .. "Text" .. k] = nil end
    end
    return strings, { header = header, body = body }, undo
end

--- The size a font string is drawn at: its explicit font, else its font object's (the client's rule).
local function drawnSize(fs) return select(2, fs:GetFont()) end

local function windowRow(key)
    for _, row in ipairs(NS.MainWindow.Rows()) do
        if row.kind == "skill" and row.entry and row.entry.key == key then return row end
    end
end

--- The row tooltip of a learned skill on the sample character, on a dressed GameTooltip, at Tooltips >
--- Main window tooltip > Font size `size`: fn(strings, objects).
local function withRowTip(size, fn)
    withCreateFont(function()
        NS.Preview.Apply(true)
        NS.MainWindow.Show()
        local strings, objects, undo = dress(M.GameTooltip, "GameTooltip")
        set("tooltips.row.fontSize", size)
        local ok, err = pcall(fn, strings, objects)
        undo()
        set("tooltips.row.fontSize", NS.defaults.profile.tooltips.row.fontSize)
        NS.MainWindow.Hide()
        NS.Preview.Apply(false)
        M.__fireTimers()
        if not ok then error(err, 0) end
    end)
end

--- The LDB tooltip's Classic style on the plain GameTooltip (Apply skin off), dressed, at Tooltips >
--- LDB tooltip > Font size `size`: fn(strings, objects).
local function withClassicTip(size, fn)
    withCreateFont(function()
        local ldb, bt = NS.db.profile.tooltips.ldb, NS.db.profile.broker.tooltip
        local style, skin = ldb.style, bt.skin
        ldb.style, bt.skin = "classic", false
        NS.Preview.Apply(true)
        local strings, objects, undo = dress(M.GameTooltip, "GameTooltip")
        set("tooltips.ldb.fontSize", size)
        local ok, err = pcall(fn, strings, objects)
        NS.Broker.HideTooltip()
        undo()
        set("tooltips.ldb.fontSize", NS.defaults.profile.tooltips.ldb.fontSize)
        ldb.style, bt.skin = style, skin
        NS.Preview.Apply(false)
        M.__fireTimers()
        if not ok then error(err, 0) end
    end)
end

-- ── characterization: what is drawn while up, and what comes back ───────────────────────────

test("tooltip fonts: the row tooltip draws every line at its Font size and its role's step, and widens for its bar", function()
    -- red under: a size that misses a side or a line, a title not 2 px over the body, a line off its role's step
    -- (R8-CL2: a heading one up, the kind line, notes and hints one down), or no room for Tooltips > Bar width
    withRowTip(16, function(fs)
        local row = windowRow("leatherworking")
        NS.RowTooltip.Show(row)
        local lines = NS.RowTooltip.Lines(row.entry, row.kind, NS.Rows.OpenFrom(row))
        local n = M.GameTooltip:NumLines()
        assertTrue(n > 3, "the row tooltip has lines")
        assertEqual(n, #lines, "one tooltip line per line")
        assertEqual(drawnSize(fs.Left1), 18, "the title line 2 px larger")
        assertEqual(drawnSize(fs.Right1), 18, "both sides of the title")
        assertEqual(drawnSize(fs.Left2), 15, "the kind line one smaller (R8-CL2)")
        for k = 2, n do
            local want = 16 + (lines[k].size or 0)
            assertEqual(drawnSize(fs["Left" .. k]), want, "line " .. k .. " at its size")
            assertEqual(drawnSize(fs["Right" .. k]), want, "line " .. k .. "'s right side at its size")
        end
        assertEqual(drawnSize(fs["Left" .. (n + 1)]), 12, "a line past the tooltip's own is left alone")
        -- CL-TIP: the least width is RT.MIN_WIDTH (310) when the bar's room (200 + 20) is narrower
        assertEqual(M.GameTooltip.minWidth, math.max(NS.RowTooltip.MIN_WIDTH,
            NS.defaults.profile.tooltips.row.barWidth + 20), "the least width, room for Tooltips > Bar width")
    end)
end)

-- red under: RT.ShowEntry widening only for the bar (a 220 px tooltip that wraps its notes apart from the next),
-- or the 310 px floor winning over a wider Bar width (the bar would overhang the tooltip)
test("tooltip fonts CL-TIP: the row tooltip opens at least 310 px wide, or its Bar width's room when that is wider", function()
    withRowTip(12, function()
        NS.RowTooltip.Show(windowRow("leatherworking"))
        assertEqual(M.GameTooltip.minWidth, 310, "the floor")
        M.GameTooltip:Hide()
        set("tooltips.row.barWidth", 400)
        local ok, err = pcall(function()
            NS.RowTooltip.Show(windowRow("leatherworking"))
            assertEqual(M.GameTooltip.minWidth, 420, "the bar's room")
        end)
        M.GameTooltip:Hide()
        set("tooltips.row.barWidth", NS.defaults.profile.tooltips.row.barWidth)
        if not ok then error(err, 0) end
    end)
end)

test("tooltip fonts: the row tooltip's hide gives the next owner its own fonts, no least width and no bar", function()
    -- red under: a size left on GameTooltip's shared strings, a least width left for whoever shows
    -- GameTooltip next, or the bar left over the next tooltip (FB-9)
    withRowTip(16, function(fs)
        NS.RowTooltip.Show(windowRow("leatherworking"))
        assertTrue(NS.RowTooltip.Bar():IsShown(), "the bar is up")
        M.GameTooltip:Hide()
        assertEqual(drawnSize(fs.Left1), 14, "the title's own size back")
        assertEqual(drawnSize(fs.Left2), 12, "each line's own size back")
        assertEqual(drawnSize(fs.Right3), 12)
        assertEqual(M.GameTooltip.minWidth, 0, "no least width for the next owner")
        assertFalse(NS.RowTooltip.Bar():IsShown(), "the bar goes with the tooltip")
    end)
end)

test("tooltip fonts: a SetOwner over the shown row tooltip clears it: fonts, width and bar go back", function()
    -- red under: state undone on OnHide alone (SetOwner on a shown GameTooltip clears it without a hide)
    withRowTip(16, function(fs)
        NS.RowTooltip.Show(windowRow("leatherworking"))
        M.GameTooltip:SetOwner(M.UIParent, "ANCHOR_NONE")   -- another addon takes the shown tooltip
        assertEqual(drawnSize(fs.Left2), 12, "the line's own size back on the clear")
        assertEqual(M.GameTooltip.minWidth, 0, "the width back on the clear")
        assertFalse(NS.RowTooltip.Bar():IsShown(), "the bar down on the clear")
    end)
end)

test("tooltip fonts: the LDB tooltip's Classic style draws its lines at its own Font size and least width", function()
    -- red under: the LDB lines at the row tooltip's size, or no least width for the mini bars
    withClassicTip(11, function(fs)
        NS.Broker.OnEnter(M.UIParent)
        assertTrue(NS.Broker.Tip() == M.GameTooltip, "drawn on the plain GameTooltip")
        local n = M.GameTooltip:NumLines()
        assertTrue(n > 2, "the Classic lines")
        assertEqual(drawnSize(fs.Left1), 13, "the title 2 px larger")
        assertEqual(drawnSize(fs.Left2), 11, "a body line at the LDB size")
        assertEqual(drawnSize(fs["Right" .. n]), 11, "the last line's right side")
        assertEqual(M.GameTooltip.minWidth, NS.Broker.MinWidth(), "the least width the bars draw")
        NS.Broker.HideTooltip()
        assertEqual(drawnSize(fs.Left1), 14, "the title's own size back")
        assertEqual(drawnSize(fs.Left2), 12, "the line's own size back")
    end)
end)

-- ── the block (RV124A-CL): own font objects back, and the width reset ───────────────────────

test("tooltip fonts: a sized line is drawn in a font object, never an explicit font, and gets its own object back", function()
    -- red under: SetFont on the client's shared string (an explicit font beats the string's font object
    -- for good, so a later skin or addon setting that string's object drew nothing until a reload)
    withRowTip(16, function(fs, objects)
        NS.RowTooltip.Show(windowRow("leatherworking"))
        assertTrue(rawget(fs.Left2, "__font") == nil, "no explicit font while up")
        assertTrue(fs.Left2:GetFontObject() ~= objects.body, "drawn in another font object while up")
        M.GameTooltip:Hide()
        for _, k in ipairs({ "Left1", "Right1", "Left2", "Right2", "Left3" }) do
            assertTrue(rawget(fs[k], "__font") == nil, k .. ": no explicit font left on the shared string")
        end
        assertTrue(fs.Left1:GetFontObject() == objects.header, "the title's own font object back")
        assertTrue(fs.Left2:GetFontObject() == objects.body, "the line's own font object back")
        objects.body:SetFont(FACE, 10, "")   -- the client's object moves (a skin, another addon)
        assertEqual(drawnSize(fs.Left2), 10, "the string follows its own object again")
    end)
end)

test("tooltip fonts: the LDB tooltip's Classic style gives the next owner no least width", function()
    -- red under: the Classic style's SetMinimumWidth left on the shared GameTooltip, so the next
    -- addon's tooltip opened 380 px wide for no reason it could find
    withClassicTip(11, function(fs)
        NS.Broker.OnEnter(M.UIParent)
        assertEqual(M.GameTooltip.minWidth, NS.Broker.MinWidth(), "widened while up")
        NS.Broker.HideTooltip()
        assertEqual(M.GameTooltip.minWidth, 0, "the width back on the hide")
        assertTrue(rawget(fs.Left2, "__font") == nil, "and no explicit font left")
    end)
end)

test("tooltip fonts: the two tooltips size in their own fonts (one font object per tooltip and side)", function()
    -- red under: one shared role font for both tooltips, so the row tooltip's size moved the LDB lines
    -- (a role's font object is shared by every tooltip that uses it)
    local roles = {}
    withRowTip(16, function(fs)
        NS.RowTooltip.Show(windowRow("leatherworking"))
        roles.rowTitle, roles.rowBody, roles.rowRight = fs.Left1:GetFontObject(), fs.Left3:GetFontObject(),
            fs.Right3:GetFontObject()   -- line 3, the bar's: a body line (line 2 is the smaller kind line, R8-CL2)
    end)
    withClassicTip(11, function(fs)
        NS.Broker.OnEnter(M.UIParent)
        roles.ldbBody = fs.Left2:GetFontObject()
    end)
    assertTrue(roles.rowTitle ~= roles.rowBody, "the title and the body in their own objects")
    assertTrue(roles.rowBody ~= roles.rowRight, "each side in its own object (a side may come in another face)")
    assertTrue(roles.rowBody ~= roles.ldbBody, "the LDB tooltip's body in its own object")
    assertEqual(select(2, roles.rowBody:GetFont()), 16, "the row body object stays at the row size")
end)

test("tooltip fonts: Chrome's font size guards (no tooltip, no name, not a number)", function()
    -- red under: a guard dropped (a nil tooltip or a non-number size raising, or sizing lines)
    local C = NS.Chrome
    C.TooltipFontSize(nil, 12, "row")
    C.TooltipFontSize({}, 12, "row")
    withRowTip(16, function(fs)
        M.GameTooltip:AddLine("one")
        M.GameTooltip:AddLine("two")
        C.TooltipFontSize(M.GameTooltip, "not a size", "row")
        assertEqual(drawnSize(fs.Left2), 12, "a size that is not a number leaves every line")
        C.TooltipFontSize(M.GameTooltip, "15", "row")
        assertEqual(drawnSize(fs.Left2), 15, "a numeric string is a size")
        assertEqual(drawnSize(fs.Left1), 17, "the title 2 px larger")
    end)
end)

-- ── R8-CL2: the rules, option B's bands and its table's column, hung on the row tooltip's lines ────────────

--- `fn()` with GameTooltip able to make regions of its own (the kit's plain stand-in answers itself).
local function withRegions(fn)
    local holder = M.CreateFrame("Frame", nil, M.UIParent)
    local tip = M.GameTooltip
    local ct, cfs = rawget(tip, "CreateTexture"), rawget(tip, "CreateFontString")
    rawset(tip, "CreateTexture", function(_, ...) return holder:CreateTexture(...) end)
    rawset(tip, "CreateFontString", function(_, ...) return holder:CreateFontString(...) end)
    local ok, err = pcall(fn)
    rawset(tip, "CreateTexture", ct)
    rawset(tip, "CreateFontString", cfs)
    if not ok then error(err, 0) end
end

-- Since LibKa0s#142 (IR-R-CharacterLedger) the rules and bands are the TooltipBlock's own (block:Rule, block:Band),
-- read through its diagnostics; the columns stay the addon's pool (RT.__decor.col).
local function tipBlock() return NS.Chrome.TipBlock() end
local function rules() return tipBlock():Rules(M.GameTooltip) end
local function bands() return tipBlock():Bands(M.GameTooltip) end

--- Every rule and band texture the block holds on GameTooltip now, line by line.
local function claimedDecor()
    local out = {}
    for n = 1, LINES do
        out[#out + 1] = tipBlock():RuleAt(M.GameTooltip, n)
        out[#out + 1] = tipBlock():BandAt(M.GameTooltip, n)
    end
    return out
end

-- red under: a divider left a blank line with no rule, option B's heading with no band, the table's same-level
-- column not hung beside the boss column (or drawn in the wrong value), no room for the table, or anything left up
-- for the next owner
test("tooltip fonts R8-CL2: dividers draw a hairline, a skill's heading a band, its table's first column hung", function()
    withRowTip(12, function()
        withRegions(function()
            local RT = NS.RowTooltip
            local e = { key = "daggers", name = "Daggers", category = "weapon", rank = 50, max = 75, modifier = 0,
                        learned = true }
            RT.ShowEntry(M.UIParent, e, "skill", { openFrom = "row" })
            local lines = RT.Lines(e, "skill", "row")
            local dividers, sections, cols = 0, 0, {}
            for _, l in ipairs(lines) do
                if l.divider then dividers = dividers + 1 end
                if l.section then sections = sections + 1 end
                if l.cols then cols[#cols + 1] = l end
            end
            local D = RT.__decor
            assertTrue(dividers > 0 and #cols > 0, "a weapon skill's tooltip has dividers and a table")
            assertEqual(rules(), dividers, "a rule per divider (the block's, several per tooltip)")
            assertEqual(bands(), sections, "a band per section heading (option B)")
            assertEqual(D.col.used, #cols, "a hung column per table row")
            assertEqual(NS.Chrome.TipBlock():Hung(M.GameTooltip), #cols, "the columns hung by the block")
            for i, l in ipairs(cols) do
                assertEqual(D.col[i]:GetText():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""), l.cols[1],
                    "row " .. i .. "'s same-level value")
                assertTrue(D.col[i]:IsShown(), "shown")
            end
            local firstDivider
            for n, l in ipairs(lines) do if l.divider and not firstDivider then firstDivider = n end end
            local rule = tipBlock():RuleAt(M.GameTooltip, firstDivider)
            assertTrue(rule ~= nil and rule:IsShown(), "the first divider's rule")
            assertEqual(rule:GetHeight(), 1, "a hairline")
            assertEqual(M.GameTooltip.minWidth, RT.TABLE_WIDTH, "room for the table")
            local decor = claimedDecor()
            M.GameTooltip:Hide()
            for _, pool in pairs(D) do
                for i = 1, #pool do assertFalse(pool[i]:IsShown(), "nothing left up for the next owner") end
            end
            for _, t in ipairs(decor) do assertFalse(t:IsShown(), "no rule or band left up for the next owner") end
        end)
    end)
end)

-- red under: a stat's tooltip (option A) drawn with a band or a table column
test("tooltip fonts R8-CL2: a stat's tooltip draws its rules and no band", function()
    withRowTip(12, function()
        withRegions(function()
            local RT = NS.RowTooltip
            local stat = { key = "armor", label = "Armor", value = 40, raw = 5000, display = "40%", markers = {} }
            RT.ShowEntry(M.UIParent, stat, "stat", { openFrom = "row" })
            assertTrue(rules() > 0, "rules")
            assertEqual(bands(), 0, "no band")
            assertEqual(RT.__decor.col.used, 0, "no column")
            M.GameTooltip:Hide()
        end)
    end)
end)

-- ── R8B-CL1: the owner's round-8b Axes tooltip, and every Character Ledger tooltip kind ────────────────────

--- Record each line's texts as the row tooltip hands them to GameTooltip (the dressed tip counts only), for `fn`.
local function recordLines(fn)
    local tip = M.GameTooltip
    local add, addDouble, clearLines = rawget(tip, "AddLine"), rawget(tip, "AddDoubleLine"), rawget(tip, "ClearLines")
    local setOwner = rawget(tip, "SetOwner")
    local got = {}
    rawset(tip, "AddLine", function(self, left, ...) got[#got + 1] = { left = left } return add(self, left, ...) end)
    rawset(tip, "AddDoubleLine", function(self, left, right, ...)
        got[#got + 1] = { left = left, right = right }
        return addDouble(self, left, right, ...)
    end)
    rawset(tip, "SetOwner", function(self, ...)
        for i = #got, 1, -1 do got[i] = nil end
        return setOwner(self, ...)
    end)
    local ok, err = pcall(fn, got)
    rawset(tip, "AddLine", add)
    rawset(tip, "AddDoubleLine", addDouble)
    rawset(tip, "ClearLines", clearLines)
    rawset(tip, "SetOwner", setOwner)
    if not ok then error(err, 0) end
end

local AXES = { key = "axes", name = "Axes", category = "weapon", rank = 1, max = 255, modifier = 0, learned = true }

-- red under (master, the owner's 32.png): the table's header row handed to GameTooltip with an empty left text. The
-- client collapses such a line to no height, so "Lv 51 / Lv 54 boss" sat over "target defense" and up in the band.
test("tooltip fonts R8B-CL1: no row tooltip line has an empty left text (the client collapses it to no height)", function()
    withRowTip(12, function()
        withRegions(function()
            recordLines(function(got)
                NS.RowTooltip.ShowEntry(M.UIParent, AXES, "skill", { openFrom = "row" })
                assertTrue(#got > 10, "the Axes tooltip has its lines")
                local header
                for i, l in ipairs(got) do
                    assertTrue(type(l.left) == "string" and l.left ~= "", "line " .. i .. " has a left text")
                    if type(l.right) == "string" and l.right:find(" boss", 1, true) then header = l end
                end
                assertTrue(header ~= nil, "the table's header row is drawn")
                M.GameTooltip:Hide()
            end)
        end)
    end)
end)

-- red under (master): the same-level column hung a fixed 72 px in from the boss column's right edge, so a boss value
-- wider than that ("Lv 54 boss" at a larger Font size) ran under it, and no room made for the widest row's label
test("tooltip fonts R8B-CL1: the table's same-level column clears the boss column, and the tooltip makes room", function()
    withRowTip(12, function(fs)
        withRegions(function()
            local RT = NS.RowTooltip
            for n = 1, LINES do   -- every string measures: right ones 90 px, left ones 230 px
                rawset(fs["Right" .. n], "GetStringWidth", function() return 90 end)
                rawset(fs["Left" .. n], "GetStringWidth", function() return 230 end)
            end
            RT.ShowEntry(M.UIParent, AXES, "skill", { openFrom = "row" })
            local D = RT.__decor
            assertTrue(D.col.used > 0, "the table's column is hung")
            local _, _, _, x = D.col[1]:GetPoint(1)
            assertTrue(x <= -(90 + (RT.COL_GAP or 12)), "the column sits clear of the boss column: " .. tostring(x))
            assertTrue(M.GameTooltip.minWidth >= 230 + (RT.COL_GAP or 12) * 2 + 90 + 20,
                "room for the label, both columns and the edges: " .. tostring(M.GameTooltip.minWidth))
            M.GameTooltip:Hide()
        end)
    end)
end)

--- Every row of every window (Professions, Skills, Character Stats, Reputations, Currencies, Statistics).
local FAMILY_IDS = { "professions", "skills", "stats", "reputations", "currencies", "statistics" }

-- checkRowTip's parts, for row tooltip `what` (its decoration pools `D`).
local function assertLeftTexts(got, what)
    for i, l in ipairs(got) do
        assertTrue(type(l.left) == "string" and l.left ~= "", what .. ": line " .. i .. " has a left text")
    end
end

local function assertNoStaleDecor(D, what, before)
    for name, pool in pairs(D) do
        for i = pool.used + 1, #pool do
            assertFalse(pool[i]:IsShown(), what .. ": no stale " .. name .. " " .. i)
        end
    end
    local now = {}
    for _, t in ipairs(claimedDecor()) do now[t] = true end
    for _, t in ipairs(before) do
        if not now[t] then assertFalse(t:IsShown(), what .. ": no stale rule or band") end
    end
end

local function assertBandAndColOnlyStyleB(row, D, what)
    local styleB = row.kind == "skill" and row.entry.learned ~= false
    if styleB then return end
    assertEqual(bands(), 0, what .. ": no band")
    assertEqual(D.col.used, 0, what .. ": no column")
end

local function assertBarUp(row, bar, what)
    local lines = NS.RowTooltip.Lines(row.entry, row.kind, NS.Rows.OpenFrom(row))
    local barAt
    for n, l in ipairs(lines) do if l.bar then barAt = n end end
    if not barAt then return end
    -- the bar up and sized, its line as tall as the bar's row
    local barLine = _G["GameTooltipTextLeft" .. barAt]
    assertTrue(bar:IsShown(), what .. ": the bar is up")
    assertTrue((tonumber(bar.knownWidth) or 0) > 0, what .. ": the bar has a width")
    assertTrue((tonumber(barLine:GetHeight()) or 0) > 0, what .. ": the bar's line has its height")
end

local function assertAllDown(D, what, decor)
    for name, pool in pairs(D) do
        for i = 1, #pool do assertFalse(pool[i]:IsShown(), what .. ": " .. name .. " down on the hide") end
    end
    for _, t in ipairs(decor) do assertFalse(t:IsShown(), what .. ": rules and bands down on the hide") end
    local RT = NS.RowTooltip
    assertFalse(RT.Bar() and RT.Bar():IsShown() or false, what .. ": the bar down on the hide")
end

-- Window `fid`'s row `row`: its tooltip shown over a weapon skill's, checked, hidden and checked down; its
-- window and kind noted in `seen`. `got` is recordLines' capture.
local function checkRowTip(fid, row, got, seen)
    local RT = NS.RowTooltip
    local D = RT.__decor
    local what = fid .. " " .. tostring(row.entry.key or row.entry.name)
    -- a weapon skill first, so the next row's tooltip shows over its band, rules and column
    RT.ShowEntry(M.UIParent, AXES, "skill", { openFrom = "row" })
    local before = claimedDecor()
    local bar = RT.Bar()
    RT.Show(row)
    local kind = NS.Tree.Kind(row.kind) and "tree" or row.kind
    seen[fid .. ":" .. kind] = true
    assertLeftTexts(got, what)
    assertNoStaleDecor(D, what, before)
    assertBandAndColOnlyStyleB(row, D, what)
    assertBarUp(row, bar, what)
    local decor = claimedDecor()
    for _, t in ipairs(before) do decor[#decor + 1] = t end
    M.GameTooltip:Hide()
    M.__fireTimers()
    assertAllDown(D, what, decor)
end

-- red under: a kind whose tooltip hands GameTooltip an empty left line, a skill or stat with no bar (or a bar of no
-- size), a band or column left up from the tooltip before (a skill's decorations on a stat's or a tree row's),
-- more decorations shown than the tooltip hung, or anything left up after the hide
test("tooltip fonts R8B-CL1: every window's every row tooltip: its lines, its bar and no decoration left over", function()
    withRowTip(12, function()
        withRegions(function()
            local seen, rows = {}, 0
            recordLines(function(got)
                for _, fid in ipairs(FAMILY_IDS) do
                    local w = NS.Windows.Get(fid)
                    w.Show()
                    for _, row in ipairs(w.Rows()) do
                        if row.entry then
                            rows = rows + 1
                            checkRowTip(fid, row, got, seen)
                        end
                    end
                end
            end)
            assertTrue(rows > 20, "every window's rows: " .. rows)
            for _, k in ipairs({ "professions:skill", "skills:skill", "stats:stat", "reputations:tree", "currencies:tree",
                                 "statistics:tree" }) do
                assertTrue(seen[k], "a " .. k .. " row")
            end
        end)
    end)
end)

-- red under: an alt cell's or an unlearned skill's tooltip handing GameTooltip an empty line, or the Journal's alt
-- cell drawing the table without room (R6-SM-04's alt lines are option B too)
test("tooltip fonts R8B-CL1: an alt cell's weapon tooltip and an unlearned skill's draw every line", function()
    withRowTip(12, function()
        withRegions(function()
            local RT = NS.RowTooltip
            recordLines(function(got)
                local alt = { level = 40, faction = "Alliance", race = "Human", specs = {} }
                RT.ShowEntry(M.UIParent, AXES, "skill", { openFrom = "none", alt = alt })
                assertTrue(#got > 5 and RT.__decor.col.used > 0, "the alt's table")
                for i, l in ipairs(got) do assertTrue(l.left ~= nil and l.left ~= "", "alt line " .. i) end
                assertTrue(M.GameTooltip.minWidth >= RT.TABLE_WIDTH, "room for the alt's table")
                local unlearned = { key = "maces", name = "Maces", category = "weapon", rank = 0, max = 0, learned = false }
                RT.ShowEntry(M.UIParent, unlearned, "skill", { openFrom = "row" })
                for i, l in ipairs(got) do assertTrue(l.left ~= nil and l.left ~= "", "unlearned line " .. i) end
                assertEqual(RT.__decor.col.used + bands(), 0, "no table and no band on an unlearned skill")
                assertFalse(RT.Bar():IsShown(), "no bar on an unlearned skill")
                M.GameTooltip:Hide()
            end)
        end)
    end)
end)

-- red under: a skill tooltip's rules, bands, column or bar left up over the LDB tooltip's Classic style (the next
-- owner of GameTooltip), or a Classic line handed over empty
test("tooltip fonts R8B-CL1: the LDB tooltip's Classic style after a skill tooltip finds nothing of it left", function()
    withClassicTip(12, function()
        withRegions(function()
            local RT = NS.RowTooltip
            RT.ShowEntry(M.UIParent, AXES, "skill", { openFrom = "row" })
            assertTrue(bands() > 0 and RT.__decor.col.used > 0, "the skill tooltip's decorations")
            local decor = claimedDecor()
            recordLines(function(got)
                NS.Broker.OnEnter(M.UIParent)
                M.__fireTimers()
                assertTrue(#got > 2, "the Classic lines")
                for i, l in ipairs(got) do assertTrue(l.left ~= nil and l.left ~= "", "Classic line " .. i) end
            end)
            for name, pool in pairs(RT.__decor) do
                for i = 1, #pool do assertFalse(pool[i]:IsShown(), name .. " " .. i .. " down under the LDB tooltip") end
            end
            for _, t in ipairs(decor) do assertFalse(t:IsShown(), "rules and bands down under the LDB tooltip") end
            assertFalse(RT.Bar():IsShown(), "the bar down under the LDB tooltip")
            assertEqual(NS.Chrome.TipBlock():Hung(M.GameTooltip), 0, "nothing of the skill tooltip still hung")
        end)
    end)
end)

-- ── R9-CL2: the summary's spacers ─────────────────────────────────────────────────────────────────────────────

-- red under: a spacer drawn as an ordinary line (no height of its own) or with a rule, or its height left on the line
-- for the next owner
test("tooltip fonts R9-CL2: the summary's spacers are short lines with no rule", function()
    withRowTip(12, function(strings)
        withRegions(function()
            local RT = NS.RowTooltip
            local e = { key = "daggers", name = "Daggers", category = "weapon", rank = 50, max = 75, modifier = 0,
                        learned = true }
            RT.ShowEntry(M.UIParent, e, "skill", { openFrom = "row" })
            local lines = RT.Lines(e, "skill", "row")
            local at, dividers = {}, 0
            for n, l in ipairs(lines) do
                if l.spacer then at[#at + 1] = n end
                if l.divider then dividers = dividers + 1 end
            end
            assertEqual(#at, 2, "a spacer above and below the cap sentence")
            assertTrue(lines[at[1] + 1].summary and at[2] == at[1] + 2, "the cap sentence between them")
            for _, n in ipairs(at) do
                assertEqual(strings["Left" .. n]:GetHeight(), RT.SPACER_H, "spacer line " .. n .. " is RT.SPACER_H high")
            end
            assertEqual(rules(), dividers, "a rule per divider, none for a spacer")
            M.GameTooltip:Hide()
            for _, n in ipairs(at) do assertEqual(strings["Left" .. n]:GetHeight(), 0, "the height back for the next owner") end
        end)
    end)
end)

-- ── R9-CL1: the table's per-column tones ──────────────────────────────────────────────────────────────────────

-- red under: the same-level column drawn in the boss column's tone (one colTone for the row)
test("tooltip fonts R9-CL1: the table's same-level column is drawn in its own tone", function()
    withRowTip(12, function()
        withRegions(function()
            local RT = NS.RowTooltip
            local e = { key = "daggers", name = "Daggers", category = "weapon", rank = 50, max = 75, modifier = 0,
                        learned = true }
            RT.ShowEntry(M.UIParent, e, "skill", { openFrom = "row" })
            local cols = {}
            for _, l in ipairs(RT.Lines(e, "skill", "row")) do if l.cols then cols[#cols + 1] = l end end
            local D = RT.__decor
            assertEqual(D.col.used, #cols, "a hung column per table row")
            for i, l in ipairs(cols) do
                assertTrue(l.colTones ~= nil, "row " .. i .. " carries its column tones")
                local want = NS.SkinColor(RT.TONES[RT.ColTone(l, 1)])
                local r, g, b = D.col[i]:GetTextColor()
                assertTrue(math.abs(r - want[1]) < 0.01 and math.abs(g - want[2]) < 0.01 and math.abs(b - want[3]) < 0.01,
                    "row " .. i .. "'s same-level column in its own tone")
            end
            M.GameTooltip:Hide()
        end)
    end)
end)

-- ── LibKa0s#142 (IR-R-CharacterLedger, the owner's R16): the row tooltip reads the library's role table ─────────

-- red under: RT.SIZES or the role tones kept as a table of the addon's own, drifting from the shared hierarchy
test("tooltip fonts #142: the size steps and the role tones are the library's role table", function()
    local TB = M.LibStub("LibKa0s-TooltipBlock-1.0")
    local RT = NS.RowTooltip
    assertTrue(RT.SIZES == TB.SIZES, "the library's SIZES")
    local R, TN = TB.ROLES, RT.TONES
    assertEqual(TN.body, R.row.token)
    assertEqual(TN.value, R.row.value)
    assertEqual(TN.heading, R.heading.token)
    assertEqual(TN.info, R.group.token)
    assertEqual(TN.subtle, R.subrow.token)
    assertEqual(TN.muted, R.rate.token)
    assertEqual(TN.footer, R.note.token)
    assertEqual(TN.emphasis, R["hint-key"].token)
end)
