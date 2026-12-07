local ADDON, ns = ...
local L = ns.L

local function Refresh()
    if ns.UI and ns.UI.rows then
        ns.UI:ApplyLock()
        ns.UI:ApplyScale()
        ns.UI:Rebuild()
    end
    if ns.RefreshCasts then ns.RefreshCasts() end
end

function ns.SetScale(v)
    v = math.max(0.5, math.min(2, v))
    ns.db.scale = math.floor(v * 100 + 0.5) / 100
    Refresh()
end

---------------------------------------------------------------------------
-- Options panel (Settings > AddOns > KickCompass)
-- Fixed grid, short labels, explanations live in tooltips.
---------------------------------------------------------------------------
local COL1, COL2 = 16, 330
local ROW = 28

local function Tooltip(frame, title, text)
    frame:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 0.82, 0)
        if text then GameTooltip:AddLine(text, 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", GameTooltip_Hide)
end

function ns.InitOptions()
    local panel = CreateFrame("Frame")
    panel.name = "KickCompass"
    local refreshers = {}

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", COL1, -16)
    title:SetText("KickCompass")

    local version = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    version:SetPoint("LEFT", title, "RIGHT", 8, -1)
    version:SetText("v" .. (C_AddOns and C_AddOns.GetAddOnMetadata(ADDON, "Version") or ""))

    local sub = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    sub:SetText(L.OPT_SUB)

    local function Button(label, w, x, y, onClick, tipTitle, tip)
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetText(label)
        local fs = b:GetFontString()
        local tw = fs and fs:GetStringWidth() or 0
        b:SetSize(math.max(w, tw + 28), 24)
        b:SetPoint("TOPLEFT", x, y)
        b:SetScript("OnClick", onClick)
        if tipTitle then Tooltip(b, tipTitle, tip) end
        return b
    end

    local function Header(label, y)
        local h = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        h:SetPoint("TOPLEFT", COL1, y)
        h:SetText(label)
        local line = panel:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(1, 0.82, 0, 0.25)
        line:SetHeight(1)
        line:SetPoint("LEFT", h, "RIGHT", 8, 0)
        line:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
    end

    local function Check(label, key, x, y, tip, after)
        local cb = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        cb:SetSize(26, 26)
        cb:SetPoint("TOPLEFT", x - 4, y + 4)
        local text = cb.Text or cb.text
        if text then
            text:SetText(label)
            text:SetFontObject("GameFontHighlight")
        end
        cb:SetScript("OnClick", function(self)
            ns.db[key] = self:GetChecked() and true or false
            Refresh()
            if after then after() end
        end)
        if tip then Tooltip(cb, label, tip) end
        refreshers[#refreshers + 1] = function() cb:SetChecked(ns.db[key]) end
        return cb
    end

    -- top buttons
    local y = -66
    local bTest = Button(L.OPT_TEST, 150, COL1, y, function() ns.ToggleTest() end, L.OPT_TEST, L.TIP_TEST)
    local bReset = Button(L.OPT_RESETPOS, 150, COL1 + bTest:GetWidth() + 8, y, function()
        ns.UI:ResetPosition()
        if ns.Alarm and ns.Alarm.ResetPosition then ns.Alarm:ResetPosition() end
        if ns.List then ns.db.listPoint = { "LEFT", "LEFT", 40, 60 } ns.List:RestorePosition() end
    end)
    Button(L.OPT_LIST, 150, COL1 + bTest:GetWidth() + bReset:GetWidth() + 16, y, function() ns.List:Toggle() end, L.OPT_LIST, L.TIP_LIST)

    -- display
    y = -108
    Header(L.OPT_H_DISPLAY, y)
    y = y - 24
    Check(L.OPT_LOCK, "locked", COL1, y, L.TIP_LOCK)
    do
        local label = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        label:SetPoint("TOPLEFT", COL2 + 22, y)
        local function Upd() label:SetText(("%s: %.2f"):format(L.OPT_SCALE, ns.db.scale)) end
        local minus = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        minus:SetSize(24, 20)
        minus:SetPoint("LEFT", label, "RIGHT", 10, 0)
        minus:SetText("-")
        minus:SetScript("OnClick", function() ns.SetScale(ns.db.scale - 0.05) Upd() end)
        local plus = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        plus:SetSize(24, 20)
        plus:SetPoint("LEFT", minus, "RIGHT", 2, 0)
        plus:SetText("+")
        plus:SetScript("OnClick", function() ns.SetScale(ns.db.scale + 0.05) Upd() end)
        refreshers[#refreshers + 1] = Upd
    end
    y = y - ROW
    Check(L.OPT_FEED, "showFeed", COL1, y, L.TIP_FEED)
    Check(L.OPT_NEXT, "showNext", COL2, y, L.TIP_NEXT)
    y = y - ROW
    Check(L.OPT_NOKICK, "hideNoKick", COL1, y)
    Check(L.OPT_SOLO, "showSolo", COL2, y)
    y = y - ROW
    Check(L.OPT_CASTS, "showCasts", COL1, y, L.TIP_CASTS)
    Check(L.OPT_LIST_AUTO, "listAuto", COL2, y, L.TIP_LIST_AUTO)
    y = y - ROW
    Check(L.OPT_LIST_COMBAT, "listHideCombat", COL2, y)

    -- alarm
    y = y - ROW - 14
    Header(L.OPT_H_ALARM, y)
    y = y - 24
    Check(L.OPT_ALARM, "alarm", COL1, y, L.TIP_ALARM)
    Check(L.OPT_ALARM_IMP, "alarmImportant", COL2, y, L.TIP_ALARM_IMP)
    y = y - ROW
    Check(L.OPT_ALARM_SOUND, "alarmSound", COL1, y)

    -- cast colours
    y = y - ROW - 14
    Header(L.OPT_H_COLORS, y)
    y = y - 26
    do
        local swatches = {}
        local function Get(key)
            local c = ns.db.colors[key] or ns.CAST_COLORS[key]
            return c[1], c[2], c[3]
        end
        local function Set(key, r, g, b)
            ns.db.colors[key] = { r, g, b }
            for _, sw in ipairs(swatches) do sw.tex:SetColorTexture(Get(sw.key)) end
            Refresh()
        end
        for i, key in ipairs(ns.CAST_COLOR_ORDER) do
            local sw = CreateFrame("Button", nil, panel, "BackdropTemplate")
            sw:SetSize(16, 16)
            sw.row = 0
            sw:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
            sw:SetBackdropBorderColor(0, 0, 0, 1)
            sw.tex = sw:CreateTexture(nil, "ARTWORK")
            sw.tex:SetPoint("TOPLEFT", 1, -1)
            sw.tex:SetPoint("BOTTOMRIGHT", -1, 1)
            sw.key = key
            local t = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            t:SetPoint("LEFT", sw, "RIGHT", 5, 0)
            t:SetText(L["COLOR_" .. key])
            sw:SetScript("OnClick", function()
                local r, g, b = Get(key)
                ColorPickerFrame:SetupColorPickerAndShow({
                    r = r, g = g, b = b, hasOpacity = false,
                    swatchFunc = function() Set(key, ColorPickerFrame:GetColorRGB()) end,
                    cancelFunc = function(prev) Set(key, prev.r, prev.g, prev.b) end,
                })
            end)
            Tooltip(sw, L["COLOR_" .. key], L["TIP_COLOR_" .. key])
            sw.label = t
            swatches[#swatches + 1] = sw
        end
        local reset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        reset:SetSize(80, 20)
        -- lay out by text width (languages differ a lot), wrap when the line is full
        local MAXW, cx, cy = 600, COL1 + 4, y
        for _, sw in ipairs(swatches) do
            local w = 16 + 5 + sw.label:GetStringWidth() + 18
            if cx + w > COL1 + 4 + MAXW then cx, cy = COL1 + 4, cy - 24 end
            sw:SetPoint("TOPLEFT", cx, cy)
            cx = cx + w
        end
        if cx + 90 > COL1 + 4 + MAXW then cx, cy = COL1 + 4, cy - 24 end
        reset:SetPoint("TOPLEFT", cx, cy + 2)
        reset:SetText(L.OPT_COLORS_RESET)
        local rfs = reset:GetFontString()
        reset:SetWidth(math.max(80, (rfs and rfs:GetStringWidth() or 0) + 24))
        reset:SetScript("OnClick", function()
            wipe(ns.db.colors)
            for _, sw in ipairs(swatches) do sw.tex:SetColorTexture(Get(sw.key)) end
            Refresh()
        end)
        refreshers[#refreshers + 1] = function()
            for _, sw in ipairs(swatches) do sw.tex:SetColorTexture(Get(sw.key)) end
        end
    end

    panel:SetScript("OnShow", function()
        for _, f in ipairs(refreshers) do f() end
    end)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, "KickCompass")
        Settings.RegisterAddOnCategory(category)
        ns.settingsCategory = category
    end
end

function ns.OpenOptions()
    if ns.settingsCategory and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(ns.settingsCategory:GetID())
    end
end

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
SLASH_KICKCOMPASS1 = "/kcomp"
SLASH_KICKCOMPASS2 = "/kickcompass"
SlashCmdList.KICKCOMPASS = function(msg)
    local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    cmd = (cmd or ""):lower()

    if cmd == "" or cmd == "options" or cmd == "config" then
        ns.OpenOptions()
    elseif cmd == "lock" then
        ns.db.locked = true; Refresh(); ns.Print(L.LOCKED)
    elseif cmd == "unlock" then
        ns.db.locked = false; Refresh(); ns.Print(L.UNLOCKED)
    elseif cmd == "test" then
        ns.ToggleTest()
    elseif cmd == "stats" then
        ns.PrintStats()
    elseif cmd == "reset" then
        ns.ResetStats(); ns.Print(L.STATS_RESET)
    elseif cmd == "scale" then
        local v = tonumber(rest)
        if v then ns.SetScale(v) end
        ns.Print(L.SCALE_SET:format(ns.db.scale))
    elseif cmd == "resetpos" then
        ns.UI:ResetPosition()
        if ns.Alarm and ns.Alarm.ResetPosition then ns.Alarm:ResetPosition() end
        ns.Print(L.POS_RESET)
    elseif cmd == "list" or cmd == "liste" then
        ns.List:Toggle()
    elseif cmd == "alarm" then
        ns.db.alarm = not ns.db.alarm; Refresh()
        ns.Print(ns.db.alarm and L.ALARM_ON or L.ALARM_OFF)
    elseif cmd == "rotation" or cmd == "rot" then
        wipe(ns.db.rotation)
        if rest == "" or rest:lower() == "clear" then
            ns.Print(L.ROT_CLEAR)
        else
            for name in rest:gmatch("%S+") do ns.db.rotation[#ns.db.rotation + 1] = name end
            ns.Print(L.ROT_SET:format(table.concat(ns.db.rotation, " > ")))
        end
    else
        for _, line in ipairs(L.HELP) do print(line) end
    end
end
