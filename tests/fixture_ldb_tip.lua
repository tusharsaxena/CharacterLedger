-- tests/fixture_ldb_tip.lua — the feed's own Classic tooltip frame dressed as the client's GameTooltip:
-- a global name, its lines, and a TextLeftN / TextRightN font string per line (the addon finds a line
-- by the frame's name, as in the client). The harness frame has none of that, so a Classic tooltip
-- drawn on it counts no line and lays no chevron, hit or bar. tests/test_broker.lua dresses the frame
-- the same way; a suite that reads the Classic tooltip's lines dresses it itself rather than lean on
-- that suite having run first (docs/testing.md, Suite order and --jobs).
--
-- _G.CL_TEST.dressLdbTip()   -- the dressed frame; one already dressed is answered as it is
return function(NS)
    return function()
        local B = NS.Broker
        local ldb = NS.db.profile.tooltips.ldb
        local style = ldb.style
        ldb.style = "classic"
        local tip = B.Tip()
        ldb.style = style
        -- Apply skin off: the Classic style draws on GameTooltip, which is not the feed's to dress.
        if tip ~= B.OwnTip() then return tip end
        local name = B.TIP_NAME
        if tip.GetName and tip:GetName() == name and type(tip:NumLines()) == "number" then return tip end
        tip.lines = {}
        rawset(tip, "GetName", function() return name end)
        rawset(tip, "NumLines", function(self) return #self.lines end)
        rawset(tip, "ClearLines", function(self) self.lines = {} end)
        rawset(tip, "SetOwner", function(self, o) self.lines, self.__owner = {}, o end)
        rawset(tip, "GetOwner", function(self) return self.__owner end)
        local function region(n)
            for _, side in ipairs({ "Left", "Right" }) do
                local key = name .. "Text" .. side .. n
                _G[key] = _G[key] or tip:CreateFontString()
            end
        end
        rawset(tip, "AddLine", function(self, text) self.lines[#self.lines + 1] = { text } region(#self.lines) end)
        rawset(tip, "AddDoubleLine", function(self, l, r) self.lines[#self.lines + 1] = { l, r } region(#self.lines) end)
        return tip
    end
end
