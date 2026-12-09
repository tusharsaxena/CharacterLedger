-- tests/test_note_gaps.lua — the note above each drag list sits one row gap above it (LibKa0s#127,
-- ISS-LK127 of the 2026-12-08 collection sweep). The Block order list (Layout > All windows), a Rows tab
-- (settings/Rows.lua) and the Broker page's Pins tab (settings/BrokerPins.lua) each draw a note with
-- H.TextRow and then their own list. The gap under the note is the library's row gap,
-- O.ROW_VSPACER, drawn by TextRow's gapBelow (OptionsWidgets minor 47), never a copied number, and
-- no note on those pages sits flush on the control below it (the kit's flushNotes, revision 72).
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local L, H = NS.L, NS.Helpers

local function fire(panel)
    panel:Show()
    panel:__fire("OnShow")
    M.__fireTimers()
end

local function hide(panel)
    panel:Hide()
    panel:__fire("OnHide")
    M.__fireTimers()
end

--- Open the page named `title`, select `tabKey` on it, and answer its rendered ctx.
local function openTab(title, pageKey, tabKey)
    local panel = M.__subcategories[title]
    assertTrue(panel ~= nil, title .. ": the page is registered")
    fire(panel)
    assertTrue(H.SelectTab(pageKey, tabKey), title .. ": the tab is selected")
    M.__fireTimers()
    local ctx = H.__panelFor(pageKey)
    assertTrue(ctx ~= nil and ctx.scroll ~= nil, title .. ": a rendered page")
    return panel, ctx
end

--- The child after the first Label whose text starts with `prefix`, and that label's index.
local function afterNote(scroll, prefix)
    local kids = scroll.children or {}
    for i, w in ipairs(kids) do
        local text = w.type == "Label" and w.text
        if type(text) == "string" and text:sub(1, #prefix) == prefix then return kids[i + 1], i end
    end
end

local PAGES = {
    { what = "Block order", title = L["Layout"], page = "layout", tab = L["All windows"],
      note = "Drag a block by its handle to move it." },
    { what = "Rows", title = L["Rows"], page = "rows", tab = function() return NS.OptionsRows.TabKey(NS.BLOCKS[1]) end,
      note = "The first eye hides a row from the window" },
    { what = "Broker pins", title = L["Broker"], page = "broker", tab = function() return NS.OptionsBrokerPins.KEY end,
      note = "Each broker shows its own pins" },
}

for _, p in ipairs(PAGES) do
    test("note gaps: the " .. p.what .. " note sits ROW_VSPACER above its list, and no note is flush (LibKa0s#127)", function()
        -- red under: the note followed by a copied spacer number (the old 4) instead of TextRow's
        -- gapBelow, or by the list with no gap at all; and a second hand-written AddSpacer kept beside
        -- gapBelow (16 px: the spacer is then followed by another spacer, not the list).
        local tab = type(p.tab) == "function" and p.tab() or p.tab
        local panel, ctx = openTab(p.title, p.page, tab)
        local ok, err = pcall(function()
            local sp, at = afterNote(ctx.scroll, p.note)
            assertTrue(at ~= nil, p.what .. ": the note is drawn")
            assertTrue(sp ~= nil and H.__isSpacer(sp), p.what .. ": a library spacer under the note")
            assertEqual(sp.height, H.ROW_VSPACER, p.what .. ": the library's row gap, not a copied number")
            local nxt = ctx.scroll.children[at + 2]
            assertTrue(not (nxt and H.__isSpacer(nxt)), p.what .. ": one gap, not two")
            assertEqual(#T.flushNotes(ctx.scroll), 0, p.what .. ": no note sits flush on a control")
        end)
        hide(panel)
        if not ok then error(err, 0) end
    end)
end
