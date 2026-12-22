local addonName, NS = ...
-- settings/BoxList.lua — the boxed list the Rows page, the Layout page's Block order and Broker > Pins share
-- (feedback round 2, after ConsumableMaster's Priority list): one bounded box per row (LibKa0s-Widgets-1.0's
-- row box, options-ui-§18), a drag handle on the left where the list reorders, the entry's icon and name
-- vertically centered, and square action marks on the right; unboxed heading and caption lines over them.
--
-- NS.OptionsList.Begin(ctx, opts) -> list | nil   a render's list; opts = { key = name (one pooled list per
--   page and key, kept for the session: "rows", "order", "pins"), onMove = fn(from, to, fromSpec, toSpec) | nil
--   (data indexes: headings take none; the specs are the dragged and the target Row specs),
--   actionWidth = px | nil (each action column's width, ACTION_W by default),
--   labelWidth = 0..1 | nil (the name's relative width when the row has actions) }
-- NS.OptionsList.Row(scroll, list, spec) -> entry    spec = { text, icon, dimmed, reorders, actions = { action... } }
--   action = { image, title, tooltip, dimmed, onClick }; `reorders` (default: the list's) false draws the
--   row with the lead and no handle in a list that drags (Pins' "Nothing pinned.")
-- NS.OptionsList.Header(scroll, list, spec) -> entry  an unboxed line over the rows, its cells in the same
--   columns as the rows' actions (round 5, R5-13): spec = { text, heading, reorders, columns = { cell... } },
--   a cell an action (it has `image`) or a caption { text }; `heading` draws the text as a section heading,
--   else the line is the column captions' own. A heading splits the list: a drag stays in its section.
-- NS.OptionsList.Finish(list, scroll)               the list onto a holder in `scroll`, bound
-- NS.OptionsList.Cancel(ctx)                        before anything is drawn (the page's beforeRender):
--   parks every list the page holds, so the holder can go back to AceGUI's pool; a holder's own
--   release parks its list too (a tab-strip click clears the page without the renderer)
-- NS.OptionsList.Mark(action, width) -> Icon        one painted action mark (the suites' and the rows' own)
-- NS.OptionsList.For(ctx, key), .Shown(list), .Layout(list, width), .HandleGutter()   reads the suites use
--
-- FU-CL-BOX (Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS, the owner's call C6, option A: the same
-- rows, pooled). Each list is one LibKa0s ReorderPool (WidgetsReorderPool 2) kept per page and key, built
-- once and bound again on every render: its kinds are `caption` and `head` (fixed: no box, no handle,
-- never a drop target, and a heading splits the list into sections, which keeps a pin inside its feed),
-- `row` and `bare` (a row with no action, Pins' "Nothing pinned."). A row holds this addon's own AceGUI
-- widgets, acquired once and parented to the pooled row by frame only, never AddChild'd to the page, so
-- the page's ReleaseChildren never takes them: the label ("CharacterLedgerListLabel": a fixed row-high
-- frame, the icon and the text centered on it, since AceGUI's Label hangs its text from the top and Flow
-- gives a row no vertical alignment), a header's text ("CharacterLedgerListHeading", a section heading;
-- "CharacterLedgerListCaption", a column's caption) and AceGUI Icon marks with the skin's tint and their
-- tooltips. They sit where the page's Flow row put them: the lead (8 px, or the 30 px handle gutter where
-- the row drags), the name at the list's relative width of the row, then one action column per mark; the
-- row's width comes in through the holder's layout. Rows are 28 px a stride of 32 apart, and the holder
-- keeps the last row's 4 px gap, so the page measures what the rows and their spacers did.
-- Before, it stayed on ReorderList (LibKa0s#161, IR-R-CharacterLedger) for its AceGUI rows and its heading
-- lines; v1.139.0's kinds and host widgets carry both.

local List = {}
NS.OptionsList = List

-- ROW_H is the box's height, ROW_GAP the gap under it, STRIDE one row top to the next.
-- The same trio, for the same reason, as ConsumableMaster's Priority list (settings/Category.lua).
List.ROW_H, List.ROW_GAP = 28, 4
List.STRIDE = List.ROW_H + List.ROW_GAP
List.ACTION_W, List.LEAD_W, List.HANDLE_W_FALLBACK = 32, 8, 30
List.ICON = 18

local WIDGET, WIDGET_VERSION = "CharacterLedgerListLabel", 1
local HEADING, CAPTION, TEXT_VERSION = "CharacterLedgerListHeading", "CharacterLedgerListCaption", 1
local LAYOUT = "CharacterLedgerBoxList"

--- The label's image: `path` on `tex`, game icon art cropped through the library (skinning-§11) and a
--- glyph drawn whole, hidden for none.
function List.PaintImage(tex, path)
    if path ~= nil then NS.SetIcon(tex, path) else tex:SetTexture(nil) end
    tex:SetShown(path ~= nil)
end

local function aceGUI() return NS.AceGUI or (LibStub and LibStub("AceGUI-3.0", true)) end

local function widgets()
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    return W and W.ReorderPool and W or nil
end

-- ---------------------------------------------------------------------------------------------
-- The label widget: an icon and a name, centered in a row-high frame
-- ---------------------------------------------------------------------------------------------

local function registerLabel()
    local AceGUI = aceGUI()
    -- The real AceGUI only: a harness factory has no RegisterAsWidget, and its generic widget
    -- answers the same setters (SetText, SetImage, SetColor), so the page draws there too.
    if not (AceGUI and AceGUI.RegisterAsWidget and AceGUI.RegisterWidgetType) then return end
    if (AceGUI.GetWidgetVersion and AceGUI:GetWidgetVersion(WIDGET) or 0) >= WIDGET_VERSION then return end

    local methods = {
        OnAcquire = function(self)
            self:SetHeight(List.ROW_H)
            self:SetText("")
            self:SetImage(nil)
            self:SetColor()
        end,
        SetText = function(self, text) self.label:SetText(text or "") end,
        SetImage = function(self, path)
            List.PaintImage(self.image, path)
            self.label:ClearAllPoints()
            if path then
                self.label:SetPoint("LEFT", self.image, "RIGHT", 6, 0)
            else
                self.label:SetPoint("LEFT", self.frame, "LEFT", 4, 0)
            end
            self.label:SetPoint("RIGHT", self.frame, "RIGHT", -4, 0)
        end,
        -- No color: the skin's body text (a token, never a literal: the skin-values gate).
        SetColor = function(self, r, g, b)
            if r then
                self.label:SetTextColor(r, g or r, b or r)
            else
                NS.Skin.Text(self.label, "body")
            end
            self.image:SetDesaturated(r ~= nil)
        end,
    }

    local function constructor()
        local frame = CreateFrame("Frame", nil, UIParent)
        frame:SetHeight(List.ROW_H)
        frame:Hide()
        local image = frame:CreateTexture(nil, "ARTWORK")
        image:SetSize(List.ICON, List.ICON)
        image:SetPoint("LEFT", frame, "LEFT", 4, 0)
        local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        label:SetJustifyH("LEFT")
        label:SetJustifyV("MIDDLE")
        label:SetWordWrap(false)
        local widget = { type = WIDGET, frame = frame, image = image, label = label }
        for k, fn in pairs(methods) do widget[k] = fn end
        return AceGUI:RegisterAsWidget(widget)
    end

    AceGUI:RegisterWidgetType(WIDGET, constructor, WIDGET_VERSION)
end
registerLabel()

--- A header's text: a row-high frame with one vertically centered line, in `role`'s skin color.
local function registerText(wtype, font, justify, role)
    local AceGUI = aceGUI()
    if not (AceGUI and AceGUI.RegisterAsWidget and AceGUI.RegisterWidgetType) then return end
    if (AceGUI.GetWidgetVersion and AceGUI:GetWidgetVersion(wtype) or 0) >= TEXT_VERSION then return end
    local methods = {
        OnAcquire = function(self)
            self:SetHeight(List.ROW_H)
            self:SetText("")
            NS.Skin.Text(self.label, role)
        end,
        SetText = function(self, text) self.label:SetText(text or "") end,
    }
    local function constructor()
        local frame = CreateFrame("Frame", nil, UIParent)
        frame:SetHeight(List.ROW_H)
        frame:Hide()
        local label = frame:CreateFontString(nil, "OVERLAY", font)
        label:SetPoint("LEFT", frame, "LEFT", 4, 0)
        label:SetPoint("RIGHT", frame, "RIGHT", -4, 0)
        label:SetJustifyH(justify)
        label:SetJustifyV("MIDDLE")
        label:SetWordWrap(false)
        local widget = { type = wtype, frame = frame, label = label }
        for k, fn in pairs(methods) do widget[k] = fn end
        return AceGUI:RegisterAsWidget(widget)
    end
    AceGUI:RegisterWidgetType(wtype, constructor, TEXT_VERSION)
end
registerText(HEADING, "GameFontNormal", "LEFT", "heading")
registerText(CAPTION, "GameFontNormalSmall", "CENTER", "muted")

-- ---------------------------------------------------------------------------------------------
-- The marks
-- ---------------------------------------------------------------------------------------------

-- The client's white under an action mark: what Ignore settings panel and a release give back.
local function stockMark(tex) tex:SetVertexColor(1, 1, 1, 1) end

-- The marks whose release already gives their alpha back (once an acquire: the chain is spent there).
local armed = setmetatable({}, { __mode = "k" })

--- The mark's tint and its dim (SD-SK-SM.1): the skin's icon.tint through S.Mark on the settings
--- panel (`panel = true`: the client's white while the Scope ignores the panel, live both ways), and
--- the dim as alpha only, so it survives the tint. S.Mark gives the tint back when AceGUI releases
--- the Icon; the alpha goes back to full there too, so a dimmed mark never leaks into the next page
--- that borrows the widget. A kept mark is painted again on every bind, its release armed once.
local function paintMark(b, dimmed)
    local tex = b.image
    if not (type(tex) == "table" and tex.SetVertexColor) then return end
    NS.Skin.Mark(tex, { panel = true, widget = b, stock = stockMark })
    if tex.SetAlpha then tex:SetAlpha(dimmed and 0.35 or 1) end
    if armed[b] then return end
    local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    if Skin and type(Skin.OnRelease) == "function" and tex.SetAlpha then
        armed[b] = true
        Skin:OnRelease(b, function()
            armed[b] = nil
            tex:SetAlpha(1)
        end)
    end
end

local function newMark(AceGUI, width)
    local b = AceGUI:Create("Icon")
    b:SetImageSize(16, 16)
    b:SetWidth(width or List.ACTION_W)
    b:SetHeight(List.ROW_H)
    return b
end

--- Dress mark `b` for action `a`: its art, tint, dim and tooltip (the click reads the row's action).
local function dressMark(b, a)
    b:SetImage(a.image)
    paintMark(b, a.dimmed)
    if NS.Helpers.AttachTooltip then NS.Helpers.AttachTooltip(b, a.title, a.tooltip) end
end

--- One painted action mark, not on any row: `a` as a row's action, `width` its column.
function List.Mark(a, width)
    local AceGUI = aceGUI()
    if not AceGUI then return nil end
    local b = newMark(AceGUI, width)
    dressMark(b, a)
    if a.onClick then b:SetCallback("OnClick", function() a.onClick() end) end
    return b
end

-- ---------------------------------------------------------------------------------------------
-- The pooled row: the host's widgets on the library's row
-- ---------------------------------------------------------------------------------------------

function List.HandleGutter()
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    local box = W and W.ROW_BOX
    return (box and box.HANDLE_W) or List.HANDLE_W_FALLBACK
end

--- The name's relative width in a row of `n` actions: the list's own (Begin's labelWidth), or the
--- one-mark default.
function List.LabelWidth(list, n)
    if n == 0 then return 0.9 end
    if list and list.clLabelW then return list.clLabelW end
    return list and list.clReorders and 0.78 or 0.84
end

local LABEL_TYPE = { caption = CAPTION, head = HEADING, row = WIDGET, bare = WIDGET }

local function adopt(row, w)
    local f = w.frame
    f:SetParent(row)
    f:Show()
end

--- Place `w` on `row` at `x`, `width` wide: the spot the page's Flow row gave it.
local function place(row, w, x, width)
    local f = w.frame
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", row, "TOPLEFT", x, 0)
    w:SetWidth(width)
end

--- Lay a bound row out at the list's width (pushed in by the holder's layout; the row's own until then).
local function layOut(row)
    local r = row.cl
    local e = r and r.entry
    if not e then return end
    local list = e.list
    local width = list.width or row:GetWidth() or 0
    local lead = e.reorders and List.HandleGutter() or List.LEAD_W
    local nameW = width * List.LabelWidth(list, #r.cells)
    r.lead = lead
    place(row, r.label, lead, nameW)
    local aw, x = list.clActionW or List.ACTION_W, lead + nameW
    for _, c in ipairs(r.cells) do
        place(row, c, x, aw)
        x = x + aw
    end
end

local function releaseCells(r)
    for i = #r.cells, 1, -1 do
        r.cells[i]:Release()
        r.cells[i] = nil
    end
    r.sig = ""
end

--- The cell types a line of `cols` needs: "m" a mark, "c" a caption.
local function sigOf(cols)
    local s = ""
    for _, c in ipairs(cols) do s = s .. (c.image and "m" or "c") end
    return s
end

local function buildCells(AceGUI, row, r, sig)
    for j = 1, #sig do
        local w
        if sig:sub(j, j) == "m" then
            w = newMark(AceGUI)
            w:SetCallback("OnClick", function()
                local a = r.cols and r.cols[j]
                if a and a.onClick then a.onClick() end
            end)
        else
            w = AceGUI:Create(CAPTION)
        end
        adopt(row, w)
        r.cells[j] = w
    end
    r.sig = sig
end

--- A kind's `create`: the row's text widget, once; its cells come with its first bind.
local function create(kindName)
    return function(row)
        local AceGUI = aceGUI()
        if not AceGUI then return end
        local label = AceGUI:Create(LABEL_TYPE[kindName])
        adopt(row, label)
        row.cl = { kind = kindName, label = label, cells = {}, sig = "" }
    end
end

--- A kind's `release`: every widget the row acquired, back to AceGUI.
local function release(row)
    local r = row.cl
    if not r then return end
    releaseCells(r)
    r.label:Release()
    row.cl = nil
end

local function bindText(r, spec)
    r.label:SetText(spec.text)
    if r.kind ~= "row" and r.kind ~= "bare" then return end
    r.label:SetImage(spec.icon)
    local muted = spec.dimmed and NS.SkinColor("cl.muted")
    if muted then r.label:SetColor(muted[1], muted[2], muted[3]) else r.label:SetColor() end
end

--- A kind's `bind`, for list `list`: entry `i`'s text, icon, marks and place; a row answers its box's
--- dim, its handle and the drag ghost's text.
local function binder(list)
    return function(row, i)
        local e, r = list.entries[i], row.cl
        if not (e and r) then return nil end
        r.entry, r.cols = e, e.cols
        local sig = sigOf(e.cols)
        if r.sig ~= sig then
            releaseCells(r)
            buildCells(aceGUI(), row, r, sig)
        end
        bindText(r, e.spec)
        for j, c in ipairs(e.cols) do
            if c.image then dressMark(r.cells[j], c) else r.cells[j]:SetText(c.text) end
        end
        layOut(row)
        if e.fixed then return nil end
        return { ghostText = e.spec.text, dimmed = e.spec.dimmed, draggable = e.reorders }
    end
end

-- ---------------------------------------------------------------------------------------------
-- The list
-- ---------------------------------------------------------------------------------------------

-- Each holder's content frame and the list on it: the holder's layout pushes its width to the rows.
local onContent = setmetatable({}, { __mode = "k" })

--- Lay every bound row of `list` out at `width` (the holder's layout calls it; the suites too).
function List.Layout(list, width)
    if not (list and list.pool) then return end
    list.width = width
    for _, row in ipairs(list.pool.frames) do
        if row.index then layOut(row) end
    end
end

local function registerLayout(AceGUI)
    if List.__layout or not (AceGUI and AceGUI.RegisterLayout) then return end
    List.__layout = true
    AceGUI:RegisterLayout(LAYOUT, function(content)
        local list = onContent[content]
        if list then List.Layout(list, content.width or content:GetWidth() or 0) end
    end)
end

local function newPool(W, list, parent)
    local bind = binder(list)
    local function kind(name, fixed)
        return { fixed = fixed, height = List.ROW_H, create = create(name), bind = bind, release = release }
    end
    return W.ReorderPool(parent, {
        owner = addonName, stride = List.STRIDE, rowHeight = List.ROW_H,
        count = function() return #list.entries end,
        kinds = { caption = kind("caption", true), head = kind("head", true), row = kind("row"), bare = kind("bare") },
        kindOf = function(i) local e = list.entries[i]; return e and e.kind or "row" end,
        handleIcon = NS.Icon and NS.Icon("segment") or nil,
        handleTooltip = NS.L["Drag to reorder"],
        onMove = function(from, to)
            if list.onMove then list.onMove(from, to, list.data[from], list.data[to]) end
        end,
    })
end

--- The list a page keeps under `key`, or nil before its first render.
function List.For(ctx, key)
    return ctx and ctx.clPools and ctx.clPools[key or "list"] or nil
end

--- Park every list the page holds: off its holder (which AceGUI takes back next) onto the library's
--- attic, a drag in flight ended, every row and widget kept for the next render.
local function park(list)
    if list.pool then list.pool:Park() end
    if list.holder then onContent[list.holder.content or list.holder.frame] = nil end
    list.holder = nil
end

function List.Cancel(ctx)
    if not (ctx and ctx.clPools) then return end
    for _, list in pairs(ctx.clPools) do park(list) end
end

--- A render's list: the page's list under `opts.key`, emptied for this render's entries.
function List.Begin(ctx, opts)
    opts = opts or {}
    if not (ctx and widgets()) then return nil end
    ctx.clPools = ctx.clPools or {}
    local key = opts.key or "list"
    local list = ctx.clPools[key] or { key = key }
    ctx.clPools[key] = list
    list.entries, list.data = {}, {}
    list.onMove = opts.onMove
    list.clReorders = opts.onMove ~= nil
    list.clActionW, list.clLabelW = opts.actionWidth, opts.labelWidth
    return list
end

local function reordersOf(list, spec)
    if spec.reorders ~= nil then return spec.reorders and list.clReorders end
    return list.clReorders
end

--- One boxed row: [handle | lead] [icon + name] [actions...]. Answers its entry.
function List.Row(_, list, spec)
    if not list then return nil end
    local cols = spec.actions or {}
    local e = { list = list, spec = spec, cols = cols, kind = #cols > 0 and "row" or "bare",
                reorders = reordersOf(list, spec) }
    list.entries[#list.entries + 1] = e
    list.data[#list.data + 1] = spec
    return e
end

--- One unboxed line, laid as a row is (the lead, the text at the name's width, then one cell per
--- column at the action's width), so its cells sit over the rows' marks. A fixed row: no box, no
--- drag, never a drop target.
function List.Header(_, list, spec)
    if not list then return nil end
    local e = { list = list, spec = spec, cols = spec.columns or {}, fixed = true,
                kind = spec.heading and "head" or "caption", reorders = reordersOf(list, spec) }
    list.entries[#list.entries + 1] = e
    return e
end

--- The render's entries onto a holder in `scroll`: the kept list attached and bound, the holder as tall
--- as the rows and the last row's gap.
function List.Finish(list, scroll)
    local AceGUI, W = aceGUI(), widgets()
    if not (list and scroll and AceGUI and W) then return end
    registerLayout(AceGUI)
    local holder = AceGUI:Create("SimpleGroup")
    holder:SetFullWidth(true)
    holder:SetLayout(LAYOUT)
    if holder.SetAutoAdjustHeight then holder:SetAutoAdjustHeight(false) end
    scroll:AddChild(holder)
    local parent = holder.content or holder.frame
    onContent[parent] = list
    list.holder = holder
    -- FU-CL-REV: a tab-strip click clears the page without the renderer (OptionsTabbed's selectTab:
    -- ClearScroll, then a render), so beforeRender's Cancel never runs. The holder's own release parks
    -- the list, unless the next render already took it onto a new holder. AceGUI wipes the callback
    -- with the release, so the SimpleGroup it hands out next carries none of this.
    holder:SetCallback("OnRelease", function(w)
        if list.holder == w then park(list) end
    end)
    if list.pool then
        list.pool:Attach(parent)
        list.pool:Refresh()
    else
        list.pool = newPool(W, list, parent)
    end
    local h = list.pool:Height()
    holder:SetHeight(h > 0 and h + List.ROW_GAP or 0)
    list.renders = (list.renders or 0) + 1
end

--- The rows `list` shows, top to bottom: { kind, row, label, cells, lead } each (the suites read them).
function List.Shown(list)
    local out = {}
    if not (list and list.pool) then return out end
    for _, row in ipairs(list.pool.frames) do
        local r = row.cl
        if row.index and r then
            out[#out + 1] = { kind = r.kind, row = row, label = r.label, cells = r.cells, lead = r.lead }
        end
    end
    return out
end
