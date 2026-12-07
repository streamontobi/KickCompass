local ADDON, ns = ...
local L = ns.L

local UI = CreateFrame("Frame", "KickCompassFrame", UIParent, "BackdropTemplate")
ns.UI = UI
UI:Hide()

local ROW_H    = 18
local ROW_GAP  = 2
local PAD      = 3
local HEADER_H = 16
local FEED_H   = 13
local TEX      = "Interface\\TargetingFrame\\UI-StatusBar"
local WHITE    = "Interface\\Buttons\\WHITE8X8"

local GetTime, ipairs, max, min = GetTime, ipairs, math.max, math.min

local function ClassColor(class)
    local c = class and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return 0.6, 0.6, 0.6
end

local function ColorName(name, class)
    local c = class and RAID_CLASS_COLORS[class]
    if c then return c:WrapTextInColorCode(name or "?") end
    return name or "?"
end

---------------------------------------------------------------------------
-- Position
---------------------------------------------------------------------------
function UI:SavePosition()
    local p, _, rp, x, y = self:GetPoint()
    ns.db.point = { p, rp, x, y }
end

function UI:RestorePosition()
    local pt = ns.db.point
    self:ClearAllPoints()
    self:SetPoint(pt[1] or "CENTER", UIParent, pt[2] or "CENTER", pt[3] or 0, pt[4] or 0)
end

function UI:ResetPosition()
    ns.db.point = { "CENTER", "CENTER", 320, -40 }
    self:RestorePosition()
end

function UI:ApplyLock()
    self.header:SetShown(not ns.db.locked)
end

function UI:ApplyScale()
    self:SetScale(ns.db.scale)
end

---------------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------------
local function CreateRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(ROW_H)

    row.glow = row:CreateTexture(nil, "BACKGROUND")
    row.glow:SetPoint("TOPLEFT", -1, 1)
    row.glow:SetPoint("BOTTOMRIGHT", 1, -1)
    row.glow:SetColorTexture(1, 0.82, 0, 0.9)
    row.glow:Hide()

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(ROW_H, ROW_H)
    row.icon:SetPoint("LEFT")
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.bar = CreateFrame("StatusBar", nil, row)
    row.bar:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 1, 0)
    row.bar:SetPoint("BOTTOMRIGHT")
    row.bar:SetStatusBarTexture(TEX)
    row.bar:SetMinMaxValues(0, 1)

    row.bg = row.bar:CreateTexture(nil, "BACKGROUND")
    row.bg:SetAllPoints()
    row.bg:SetColorTexture(0.05, 0.05, 0.05, 0.85)

    row.name = row.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.name:SetPoint("LEFT", 4, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetShadowOffset(1, -1)

    row.time = row.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.time:SetPoint("RIGHT", -4, 0)
    row.time:SetJustifyH("RIGHT")
    row.time:SetShadowOffset(1, -1)
    row.name:SetPoint("RIGHT", row.time, "LEFT", -4, 0)

    return row
end

local function CreateFeedLine(parent)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    fs:SetShadowOffset(1, -1)
    return fs
end

function UI:ShouldShow()
    if ns.testMode then return true end
    if not ns.db then return false end
    if #self.visibleRows == 0 then return false end
    if IsInGroup() and #ns.order > 1 then return true end
    return ns.db.showSolo
end

function UI:Rebuild()
    if not self.rows then return end
    local db = ns.db
    local width = db.width
    self:SetWidth(width)
    self.visibleRows = {}

    local idx = 0
    for _, unit in ipairs(ns.order) do
        local m = ns.members[unit]
        if m and (m.spellID or not db.hideNoKick) then
            idx = idx + 1
            local row = self.rows[idx] or CreateRow(self)
            self.rows[idx] = row
            row.member = m
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", PAD, -PAD - (idx - 1) * (ROW_H + ROW_GAP))
            row:SetPoint("RIGHT", self, "RIGHT", -PAD, 0)
            row.icon:SetTexture(m.spellID and C_Spell.GetSpellTexture(m.spellID) or 134400)
            row.icon:SetDesaturated(not m.spellID)
            row.name:SetText(m.name or "?")
            local r, g, b = ClassColor(m.class)
            row.cr, row.cg, row.cb = r, g, b
            row:Show()
            self.visibleRows[idx] = row
        end
    end
    for i = idx + 1, #self.rows do
        self.rows[i]:Hide()
        self.rows[i].member = nil
    end

    -- feed
    local lines = db.showFeed and db.feedLines or 0
    local feedTop = -PAD - idx * (ROW_H + ROW_GAP) - 2
    for i = 1, max(lines, #self.feedLines) do
        local fs = self.feedLines[i]
        if i <= lines then
            fs = fs or CreateFeedLine(self)
            self.feedLines[i] = fs
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", PAD + 2, feedTop - (i - 1) * FEED_H)
            fs:SetPoint("RIGHT", self, "RIGHT", -PAD, 0)
            fs:Show()
        elseif fs then
            fs:Hide()
        end
    end

    local height = PAD * 2 + idx * (ROW_H + ROW_GAP) - ROW_GAP
    if lines > 0 then height = height + 2 + lines * FEED_H end
    self:SetHeight(max(height, ROW_H))

    self:SetShown(self:ShouldShow())
    self:UpdateBars()
    self:UpdateFeed()
end

function UI:UpdateBars()
    if not self.visibleRows then return end
    local now = GetTime()
    local nextM = ns.db.showNext and ns.GetNext(now) or nil
    for _, row in ipairs(self.visibleRows) do
        local m = row.member
        if not m.spellID then
            row.bar:SetValue(0)
            row.bar:SetStatusBarColor(0.3, 0.3, 0.3)
            row.time:SetText("|cff888888" .. L.NO_KICK .. "|r")
            row.glow:Hide()
        else
            local rem = (m.cdEnd or 0) - now
            if rem > 0 then
                local cd = m.cd or 15
                row.bar:SetValue(1 - min(rem / cd, 1))
                row.bar:SetStatusBarColor(row.cr * 0.45, row.cg * 0.45, row.cb * 0.45)
                local txt = rem >= 10 and ("%d"):format(rem + 0.5) or ("%.1f"):format(rem)
                row.time:SetText((m.estimated and "|cffaaaaaa~|r" or "") .. txt)
            else
                row.bar:SetValue(1)
                row.bar:SetStatusBarColor(row.cr, row.cg, row.cb)
                row.time:SetText("|cff55ff55" .. L.READY .. "|r")
            end
            row.glow:SetShown(m == nextM)
        end
    end
end

function UI:UpdateFeed()
    if not self.feedLines or not ns.db.showFeed then return end
    local now = GetTime()
    for i = 1, ns.db.feedLines do
        local fs = self.feedLines[i]
        if not fs then break end
        local e = ns.feed[i]
        local age = e and (now - e.t) or 999
        if e and age < 20 then
            local text
            if e.missed then
                text = ColorName(e.name, e.class) .. " |cffff5555" .. L.MISSED .. "|r"
            else
                local target = "|cff999999" .. L.CAST .. "|r"
                if e.spell then
                    local name = C_Spell.GetSpellName(e.spell)
                    local icon = C_Spell.GetSpellTexture(e.spell)
                    if name then target = (icon and ("|T" .. icon .. ":0|t ") or "") .. name end
                end
                local who = e.name and ColorName(e.name, e.class) or ("|cff999999" .. L.UNKNOWN .. "|r")
                text = (e.est and "|cffaaaaaa~|r" or "") .. who .. " |cffffd100»|r " .. target
            end
            fs:SetText(text)
            fs:SetAlpha(age > 12 and max(0, 1 - (age - 12) / 8) or 1)
        else
            fs:SetText("")
        end
    end
end

---------------------------------------------------------------------------
-- Init
---------------------------------------------------------------------------
function UI:Init()
    local db = ns.db
    self.rows, self.feedLines, self.visibleRows = {}, {}, {}

    self:SetSize(db.width, 40)
    self:SetFrameStrata("MEDIUM")
    self:SetClampedToScreen(true)
    self:SetMovable(true)
    self:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    self:SetBackdropColor(0, 0, 0, 0.35)
    self:SetBackdropBorderColor(0, 0, 0, 0.9)
    self:ApplyScale()
    self:RestorePosition()

    local header = CreateFrame("Frame", nil, self, "BackdropTemplate")
    header:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 1)
    header:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 1)
    header:SetHeight(HEADER_H)
    header:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    header:SetBackdropColor(0.1, 0.45, 0.6, 0.85)
    header:SetBackdropBorderColor(0, 0, 0, 0.9)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function()
        if not ns.db.locked then UI:StartMoving() end
    end)
    header:SetScript("OnDragStop", function()
        UI:StopMovingOrSizing()
        UI:SavePosition()
    end)
    header.text = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    header.text:SetPoint("CENTER")
    header.text:SetText("KickCompass")
    self.header = header

    local barAcc, feedAcc = 0, 0
    self:SetScript("OnUpdate", function(s, elapsed)
        barAcc, feedAcc = barAcc + elapsed, feedAcc + elapsed
        if barAcc >= 0.05 then barAcc = 0; s:UpdateBars() end
        if feedAcc >= 0.25 then feedAcc = 0; s:UpdateFeed() end
    end)

    self:ApplyLock()
    self:Rebuild()
end
