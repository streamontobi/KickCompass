local ADDON, ns = ...
local L = ns.L

---------------------------------------------------------------------------
-- Dungeon kick list
--
-- In instances Blizzard hides spell IDs and mob identities from addons, so
-- an addon can NOT match a running cast against its own database. What works:
--   * live in combat: Blizzard's own "important" flag (see Casts.lua)
--   * before / between pulls: this list, built from ns.SEASON (SeasonData.lua,
--     generated on GitHub). Our spell IDs are plain numbers, so name, icon,
--     tooltip and Blizzard's important flag can all be read for them.
---------------------------------------------------------------------------
local WHITE = "Interface\\Buttons\\WHITE8X8"
local ROW_H, PAD, HEADER_H, WIDTH = 20, 4, 22, 300
local LOCALE = GetLocale()

local PRIO_COLOR = {
    [1] = { 1.00, 0.20, 0.20 },  -- must kick
    [2] = { 1.00, 0.60, 0.10 },  -- should kick
    [3] = { 0.35, 0.65, 1.00 },  -- stop (stun / cc, often not interruptible)
}

-- client language first, then the closest relative, then English
local FALLBACK = { esMX = "esES", esES = "esMX", zhTW = "zhCN", zhCN = "zhTW", ptPT = "ptBR" }
local function Loc(t)
    if type(t) ~= "table" then return t end
    if t[LOCALE] then return t[LOCALE] end
    local alt = FALLBACK[LOCALE]
    if alt and t[alt] then return t[alt] end
    if t.enUS then return t.enUS end
    for _, v in pairs(t) do return v end
    return ""
end

local List = CreateFrame("Frame", "KickCompassList", UIParent, "BackdropTemplate")
List:Hide()
ns.List = List

local dungeons = {}   -- ordered
local current = 1
local userClosed = false
local demo

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------
local function DungeonName(d)
    if d.id and C_ChallengeMode and C_ChallengeMode.GetMapUIInfo then
        local name = ns.Safe((C_ChallengeMode.GetMapUIInfo(d.id)))
        if type(name) == "string" and name ~= "" then return name end
    end
    return Loc(d.name) or "?"
end

local function LoadData()
    wipe(dungeons)
    local s = ns.SEASON
    if not s or not s.dungeons then return end
    for _, d in ipairs(s.dungeons) do
        -- instance ID is read from the game, so the data only needs the challenge map ID
        if not d.instanceID and d.id and C_ChallengeMode and C_ChallengeMode.GetMapUIInfo then
            local ok, _, _, _, _, _, mapID = pcall(C_ChallengeMode.GetMapUIInfo, d.id)
            if ok then d.instanceID = ns.Safe(mapID) end
        end
        dungeons[#dungeons + 1] = d
    end
end

-- built on demand so the texts come from the client language
local function Demo()
    return {
        name = L.DEMO_DUNGEON,
        spells = {
            { id = 8092, prio = 1, mob = L.DEMO_MOB_2, note = L.DEMO_NOTE_1 },
            { id = 116,  prio = 2, mob = L.DEMO_MOB_1 },
            { id = 5782, prio = 3, mob = L.DEMO_MOB_3, note = L.DEMO_NOTE_3 },
        },
    }
end

-- which dungeon are we in? challenge map ID in a key, instance ID otherwise
local function CurrentIndex()
    local cm = C_ChallengeMode and C_ChallengeMode.GetActiveChallengeMapID and C_ChallengeMode.GetActiveChallengeMapID()
    cm = ns.Safe(cm)
    local _, instType, _, _, _, _, _, instanceID = GetInstanceInfo()
    instanceID = ns.Safe(instanceID)
    for i, d in ipairs(dungeons) do
        if (cm and d.id == cm) or (instanceID and d.instanceID == instanceID) then return i end
    end
end

---------------------------------------------------------------------------
-- UI
---------------------------------------------------------------------------
local function CreateRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(ROW_H)

    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetAllPoints()
    r.hl:SetColorTexture(1, 1, 1, 0.06)
    r.hl:Hide()

    r.prio = r:CreateTexture(nil, "ARTWORK")
    r.prio:SetSize(3, ROW_H - 2)
    r.prio:SetPoint("LEFT")

    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(ROW_H - 2, ROW_H - 2)
    r.icon:SetPoint("LEFT", r.prio, "RIGHT", 3, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    r.blizz = r:CreateTexture(nil, "OVERLAY")
    r.blizz:SetSize(12, 12)
    r.blizz:SetPoint("RIGHT", -2, 0)
    r.blizz:SetTexture("Interface\\COMMON\\ReputationStar")
    r.blizz:SetTexCoord(0, 0.5, 0, 0.5)

    r.mob = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    r.mob:SetPoint("RIGHT", r.blizz, "LEFT", -4, 0)
    r.mob:SetJustifyH("RIGHT")
    r.mob:SetWidth(100)
    r.mob:SetWordWrap(false)

    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 5, 0)
    r.name:SetPoint("RIGHT", r.mob, "LEFT", -4, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)

    r:SetScript("OnEnter", function(self)
        self.hl:Show()
        local e = self.entry
        if not e then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetSpellByID(e.id)
        GameTooltip:AddLine(" ")
        local pc = PRIO_COLOR[e.prio or 2]
        GameTooltip:AddLine(L["PRIO_" .. (e.prio or 2)], pc[1], pc[2], pc[3])
        if e.note then GameTooltip:AddLine(Loc(e.note), 1, 1, 1, true) end
        if self.important then
            GameTooltip:AddLine(L.LIST_BLIZZ, 1, 0.82, 0, true)
        else
            GameTooltip:AddLine(L.LIST_NOBLIZZ, 0.6, 0.6, 0.6, true)
        end
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function(self)
        self.hl:Hide()
        GameTooltip:Hide()
    end)
    return r
end

function List:Build()
    self:SetWidth(WIDTH)
    self:SetFrameStrata("MEDIUM")
    self:SetClampedToScreen(true)
    self:SetMovable(true)
    self:EnableMouse(true)
    self:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    self:SetBackdropColor(0, 0, 0, 0.6)
    self:SetBackdropBorderColor(0, 0, 0, 0.9)
    self.rows = {}

    local h = CreateFrame("Frame", nil, self, "BackdropTemplate")
    h:SetPoint("TOPLEFT")
    h:SetPoint("TOPRIGHT")
    h:SetHeight(HEADER_H)
    h:SetBackdrop({ bgFile = WHITE })
    h:SetBackdropColor(0.1, 0.45, 0.6, 0.85)
    h:EnableMouse(true)
    h:RegisterForDrag("LeftButton")
    h:SetScript("OnDragStart", function() List:StartMoving() end)
    h:SetScript("OnDragStop", function()
        List:StopMovingOrSizing()
        local p, _, rp, x, y = List:GetPoint()
        ns.db.listPoint = { p, rp, x, y }
    end)

    local function Arrow(dir)
        local b = CreateFrame("Button", nil, h)
        b:SetSize(20, 20)
        local base = "Interface\\Buttons\\UI-SpellbookIcon-" .. (dir < 0 and "PrevPage" or "NextPage")
        b:SetNormalTexture(base .. "-Up")
        b:SetPushedTexture(base .. "-Down")
        b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        b:SetScript("OnClick", function() List:Step(dir) end)
        return b
    end
    self.prev = Arrow(-1)
    self.prev:SetPoint("LEFT", 3, 0)
    self.next = Arrow(1)
    self.next:SetPoint("LEFT", self.prev, "RIGHT", 0, 0)

    local close = CreateFrame("Button", nil, h, "UIPanelCloseButtonNoScripts")
    close:SetSize(20, 20)
    close:SetPoint("RIGHT", -1, 0)
    close:SetScript("OnClick", function() userClosed = true List:Hide() end)

    self.title = h:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    self.title:SetPoint("LEFT", self.next, "RIGHT", 4, 0)
    self.title:SetPoint("RIGHT", close, "LEFT", -4, 0)
    self.title:SetJustifyH("LEFT")
    self.title:SetWordWrap(false)

    self.empty = self:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    self.empty:SetPoint("TOPLEFT", PAD + 2, -HEADER_H - 6)
    self.empty:SetPoint("RIGHT", -PAD, 0)
    self.empty:SetJustifyH("LEFT")

    self.footer = self:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    self.footer:SetPoint("BOTTOMLEFT", PAD + 2, 4)
    self.footer:SetPoint("RIGHT", -PAD, 0)
    self.footer:SetJustifyH("LEFT")
    self.header = h
end

function List:RestorePosition()
    local p = ns.db.listPoint
    self:ClearAllPoints()
    self:SetPoint(p[1] or "LEFT", UIParent, p[2] or "LEFT", p[3] or 40, p[4] or 60)
end

function List:Step(dir)
    local n = demo and 1 or #dungeons
    if n == 0 then return end
    current = ((current - 1 + dir) % n) + 1
    self:Render()
end

function List:Render()
    local d = demo or dungeons[current]
    local n = demo and 1 or #dungeons
    self.prev:SetShown(n > 1)
    self.next:SetShown(n > 1)
    local spells = d and d.spells or {}
    self.title:SetText(d and DungeonName(d) or L.LIST_TITLE)

    local shown = 0
    for i, e in ipairs(spells) do
        local r = self.rows[i] or CreateRow(self)
        self.rows[i] = r
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", PAD, -HEADER_H - PAD - (i - 1) * ROW_H)
        r:SetPoint("RIGHT", -PAD, 0)
        r.entry = e
        local pc = PRIO_COLOR[e.prio or 2] or PRIO_COLOR[2]
        r.prio:SetColorTexture(pc[1], pc[2], pc[3], 1)
        r.icon:SetTexture(C_Spell.GetSpellTexture(e.id) or 134400)
        r.name:SetText(C_Spell.GetSpellName(e.id) or ("#" .. e.id))
        r.name:SetTextColor(pc[1], pc[2], pc[3])
        r.mob:SetText(Loc(e.mob) or "")
        local imp
        if C_Spell.IsSpellImportant then
            local ok, v = pcall(C_Spell.IsSpellImportant, e.id)
            if ok then imp = ns.Safe(v) end
        end
        r.important = imp and true or false
        r.blizz:SetShown(r.important)
        r:Show()
        shown = i
    end
    for i = shown + 1, #self.rows do self.rows[i]:Hide() end

    if shown == 0 then
        self.empty:SetText(n == 0 and L.LIST_NODATA or L.LIST_EMPTY)
        self.empty:Show()
    else
        self.empty:Hide()
    end
    local s = ns.SEASON
    self.footer:SetText((s and s.updated) and L.LIST_FOOTER:format(s.updated) or "")
    local body = shown > 0 and shown * ROW_H or 30
    self:SetHeight(HEADER_H + PAD * 2 + body + 16)
end

function List:Open(index)
    LoadData()
    current = index or CurrentIndex() or current
    if current > #dungeons then current = 1 end
    userClosed = false
    self:Render()
    self:Show()
end

function List:Toggle()
    if self:IsShown() then
        userClosed = true
        self:Hide()
    else
        self:Open()
    end
end

function ns.ListTest(on)
    demo = on and Demo() or nil
    if on then
        List:Render()
        List:Show()
    else
        List:Hide()
    end
end

---------------------------------------------------------------------------
-- Auto show / hide
---------------------------------------------------------------------------
local function AutoCheck()
    if demo then return end
    LoadData()
    local idx = CurrentIndex()
    if not idx then
        userClosed = false
        if List:IsShown() and List.autoOpened then List:Hide() end
        return
    end
    if ns.db.listAuto and not userClosed and not (ns.db.listHideCombat and InCombatLockdown()) then
        if not List:IsShown() or current ~= idx then
            current = idx
            List:Render()
            List:Show()
            List.autoOpened = true
        end
    end
end

local ev = CreateFrame("Frame")
function ns.InitList()
    List:Build()
    List:RestorePosition()
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "CHALLENGE_MODE_START",
                         "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then
            if ns.db.listHideCombat and List:IsShown() and not demo then
                List.hiddenByCombat = true
                List:Hide()
            end
        elseif event == "PLAYER_REGEN_ENABLED" then
            if List.hiddenByCombat then
                List.hiddenByCombat = nil
                if not userClosed then List:Show() end
            end
            AutoCheck()
        else
            C_Timer.After(1, AutoCheck)
        end
    end)
end
