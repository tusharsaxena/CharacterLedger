local _, NS = ...
-- settings/Tooltips.lua — the Tooltips page (owner feedback round 4): each tooltip's own frame, apart
-- from its bars.
--
--   Main window tooltip   the tooltip of a main window or detached row (modules/RowTooltip.lua):
--                         bar width, font size
--   LDB tooltip           the broker feed's tooltip (modules/Broker.lua, modules/BrokerPanel.lua):
--                         Tooltip style, width and height (Main window style), Apply skin to the
--                         tooltip, bar width, font size (Classic style)
--
-- The tooltips' bars are drawn on the Bars page: their heights (bars.tooltipHeight / tooltipRowHeight,
-- bars.miniHeight / brokerRowHeight) and their look are set on Bars > Main window tooltip and Bars >
-- LDB tooltip (GitHub issue #1); the rows moved, their paths did not, so no migration. The skin row
-- keeps its own path (broker.tooltip.skin); the widths and font sizes are tooltips.row.* and
-- tooltips.ldb.*.
--
-- The main window tooltip is the game's shared GameTooltip: its font size reaches Character Ledger's own
-- lines only, and each goes back to its own font object when the tooltip clears (NS.Chrome.TooltipFontSize,
-- LibKa0s-TooltipBlock's block).
local L = NS.L
local PT, PBR = NS.defaults.profile.tooltips, NS.defaults.profile.broker
local PAGE = "tooltips"
local ROW, LDB = L["Main window tooltip"], L["LDB tooltip"]

local function px(path, group, label, desc, default, lo, hi)
    return { path = path, page = PAGE, group = group, type = "number", label = label, desc = desc,
             default = default, min = lo, max = hi, step = 1, commitOn = "change" }
end

NS.RegisterSchemaRows(NS.Live({
    px("tooltips.row.barWidth", ROW, L["Bar width (px)"],
        L["Width of the bar in the tooltip of a main window or detached row."], PT.row.barWidth, 80, 400),
    px("tooltips.row.fontSize", ROW, L["Font size"],
        L["Size of Character Ledger's lines in the tooltip of a main window or detached row. The game's other tooltips keep theirs."],
        PT.row.fontSize, 8, 20),
}))

-- The LDB tooltip's style (round 6, R6-10): Main window draws it as the main window, at its own Width
-- and Height; Classic is the tooltip lines with mini bars, and only it reads the skin switch, the bar
-- width and the font size below (each dimmed in the other style; its heights are on Bars > LDB tooltip).
local function classic() return NS.GetSetting("tooltips.ldb.style") == "classic" end
local function windowStyle() return not classic() end

local function onlyIn(row, off)
    row.disabledIf = off
    return row
end

local ldbRows = NS.Live({
    { path = "tooltips.ldb.style", page = PAGE, group = LDB, type = "string", default = PT.ldb.style,
      label = L["Tooltip style"],
      desc = L["Main window draws the LDB tooltip as the main window: its block headers, rows, bars and fonts, the window's sort and filter, at the Width and Height below. Classic is the tooltip lines with mini bars. In both, a click on a section's header folds it in the tooltip alone."],
      values = { { value = "window", text = L["Main window"] }, { value = "classic", text = L["Classic"] } } },
    -- Round 7's Open a row from (tooltips.ldb.openFrom) went with SMW-07: a tooltip row opens nothing,
    -- only a section's fold chevron acts (schemaVersion 16 drops a stored value).
    onlyIn(px("tooltips.ldb.width", LDB, L["Width (px)"],
        L["Width of the LDB tooltip in the Main window style, counted as Layout > Window width is."],
        PT.ldb.width, 300, 800), classic),
    onlyIn(px("tooltips.ldb.height", LDB, L["Height (px)"],
        L["The tallest the LDB tooltip grows in the Main window style; past it, it scrolls (the mouse wheel or its scroll bar)."],
        PT.ldb.height, 200, 1000), classic),
    onlyIn({ path = "broker.tooltip.skin", page = PAGE, group = LDB, type = "bool",
      default = PBR.tooltip.skin, label = L["Apply skin to the tooltip"],
      desc = L["Draw the feed's tooltip in the skin's backdrop, border and fonts. Off, it is the game's plain tooltip. Classic style only: the Main window style always wears the skin."] },
      windowStyle),
    onlyIn(px("tooltips.ldb.barWidth", LDB, L["Bar width (px)"],
        L["Width of the bars in the LDB (broker) tooltip, Classic style. The tooltip widens to fit them; a wide value column can stretch them further."],
        PT.ldb.barWidth, 60, 400), windowStyle),
    onlyIn(px("tooltips.ldb.fontSize", LDB, L["Font size"],
        L["Size of the text in the LDB (broker) tooltip, Classic style. The Main window style takes the window's fonts."],
        PT.ldb.fontSize, 8, 20), windowStyle),
})
-- Any LDB look change closes the open tooltip, so the next hover draws it new (the shared seam).
NS.RegisterSchemaRows(NS.ClosesLdb(ldbRows))

NS.RegisterSchemaPage(PAGE, L["Tooltips"], {
    defaultsTooltip = L["Restore every Tooltips setting on this profile to its default. The tooltips' bar and row heights are set on Bars > Main window tooltip and Bars > LDB tooltip."],
})
