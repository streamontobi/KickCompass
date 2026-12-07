local ADDON, ns = ...
local L = ns.L

---------------------------------------------------------------------------
-- Enemy casts + kick alarm
--
-- Inside keys almost everything about an enemy cast is a secret value: name,
-- icon, spell ID, "not interruptible" and "important". Addons may hand those
-- to widgets (SetText, SetTexture, SetTimerDuration, SetAlphaFromBoolean) but
-- must never compare them. So all decisions here are made on non-secret facts
-- (which unit casts, when it started, is MY kick ready), and every secret only
-- drives the look of a widget.
---------------------------------------------------------------------------
local issecret = issecretvalue or function() return false end
local Safe = ns.Safe
local GetTime, pcall, ipairs, pairs, wipe, sort, min = GetTime, pcall, ipairs, pairs, wipe, table.sort, math.min

local WHITE    = "Interface\\Buttons\\WHITE8X8"
local TEX      = "Interface\\TargetingFrame\\UI-StatusBar"
local LOCK_ICON = "Interface\\PetBattles\\PetBattle-LockIcon"
local ROW_H, ROW_GAP, PAD = 16, 2, 3

-- Cast colours (EllesmereUI style). Order of priority:
--   not interruptible > important > interruptible (kick ready / kick on cooldown)
-- "targets you" is an extra border on top.
ns.CAST_COLORS = {
    important = { 1.00, 0.20, 0.20 },
    ready     = { 0.20, 0.85, 0.30 },
    notready  = { 1.00, 0.60, 0.10 },
    locked    = { 0.50, 0.50, 0.50 },
    target    = { 0.75, 0.35, 1.00 },
}
ns.CAST_COLOR_ORDER = { "important", "ready", "notready", "locked", "target" }

local function Col(key)
    local c = ns.db and ns.db.colors and ns.db.colors[key]
    if c then return c[1], c[2], c[3] end
    c = ns.CAST_COLORS[key]
    return c[1], c[2], c[3]
end

local DIR_ELAPSED   = Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.ElapsedTime or 0
local DIR_REMAINING = Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.RemainingTime or 1

---------------------------------------------------------------------------
-- Secret-safe helpers
---------------------------------------------------------------------------
local function Try(obj, method, ...)
    local fn = obj and obj[method]
    if fn then return pcall(fn, obj, ...) end
    return false
end

-- Region alpha from a boolean that may be secret.
-- aUnknown is used when the value can't be applied at all.
local function AlphaBool(region, v, aTrue, aFalse, aUnknown)
    if issecret(v) then
        if not Try(region, "SetAlphaFromBoolean", v, aTrue, aFalse) then region:SetAlpha(aUnknown) end
    elseif v == nil then
        region:SetAlpha(aUnknown)
    else
        region:SetAlpha(v and aTrue or aFalse)
    end
end

-- select x or y by a boolean that may be secret; result may be secret
local EvalBool = C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean
local function Pick(b, x, y)
    if issecret(b) or issecret(x) or issecret(y) then
        if not issecret(b) then b = b and true or false end
        return EvalBool(b, x, y)
    end
    if b then return x end
    return y
end

local function MyKickReadyRaw()
    local me = ns.members and ns.members.player
    return me and me.spellID and ns.IsReady(me) and true or false
end

-- colour a bar texture: grey if locked, else red if important, else ready/notready
local function PaintCast(tex, c, ready)
    local base = ready and "ready" or "notready"
    local br, bg, bb = Col(base)
    local ir, ig, ib = Col("important")
    local lr, lg, lb = Col("locked")
    local ok = pcall(function()
        local r = Pick(c.notInt, lr, Pick(c.important, ir, br))
        local g = Pick(c.notInt, lg, Pick(c.important, ig, bg))
        local b = Pick(c.notInt, lb, Pick(c.important, ib, bb))
        tex:SetVertexColor(r, g, b)
    end)
    if not ok then
        -- fallback: interruptible state only
        local col = CreateColor(br, bg, bb, 1)
        if issecret(c.notInt) then
            if not Try(tex, "SetVertexColorFromBoolean", c.notInt, CreateColor(lr, lg, lb, 1), col) then
                tex:SetVertexColor(br, bg, bb)
            end
        elseif c.notInt then
            tex:SetVertexColor(lr, lg, lb)
        else
            tex:SetVertexColor(br, bg, bb)
        end
    end
end

local function TargetsPlayer(unit)
    if not unit then return nil end
    local fn = PlayerIsSpellTarget
    if fn then
        local ok, v = pcall(fn, unit)
        if ok then return v end
    end
    if UnitIsSpellTarget then
        local ok, v = pcall(UnitIsSpellTarget, unit, "player")
        if ok then return v end
    end
end

local function IsImportant(spellID)
    if not (C_Spell and C_Spell.IsSpellImportant) then return nil end
    if not issecret(spellID) and not spellID then return nil end
    local ok, r = pcall(C_Spell.IsSpellImportant, spellID)
    if ok then return r end
end

local function IsEnemy(unit)
    local ok, v = pcall(UnitCanAttack, "player", unit)
    if not ok then return true end
    v = Safe(v)
    return v ~= false
end

-- Reads the current cast of a unit. Returns nil when the unit isn't casting.
local function ReadCast(unit, c)
    local name, _, tex, startMs, endMs, _, _, notInt, spellID = UnitCastingInfo(unit)
    local channel = false
    if not (issecret(name) or name) then
        name, _, tex, startMs, endMs, _, notInt, spellID = UnitChannelInfo(unit)
        channel = true
        if not (issecret(name) or name) then return nil end
    end
    c = c or {}
    c.unit, c.name, c.tex, c.notInt, c.spellID, c.channel = unit, name, tex, notInt, spellID, channel
    c.important = IsImportant(spellID)
    c.targetsYou = TargetsPlayer(unit)
    c.mob = UnitName(unit)
    c.duration = nil
    local durFn = channel and UnitChannelDuration or UnitCastingDuration
    if durFn then
        local ok, d = pcall(durFn, unit)
        if ok then c.duration = d end
    end
    startMs, endMs = Safe(startMs), Safe(endMs)
    if startMs and endMs and endMs > startMs then
        c.start, c.len = startMs / 1000, (endMs - startMs) / 1000
    else
        c.start, c.len = nil, nil
    end
    return c
end

---------------------------------------------------------------------------
-- Shared bar logic (real casts use the duration object, test casts numbers)
---------------------------------------------------------------------------
local function BarOnUpdate(bar)
    local c = bar.manual
    if not c then return end
    local p = (GetTime() - c.start) / c.len
    if p > 1 then p = 1 end
    bar:SetValue(c.channel and (1 - p) or p)
end

local function SetupBar(bar, c)
    bar.manual = nil
    if c.duration and Try(bar, "SetTimerDuration", c.duration, 0, c.channel and DIR_REMAINING or DIR_ELAPSED) then
        bar:SetScript("OnUpdate", nil)
        return
    end
    bar:SetMinMaxValues(0, 1)
    if c.start and c.len then
        bar.manual = c
        bar:SetScript("OnUpdate", BarOnUpdate)
        BarOnUpdate(bar)
    else
        bar:SetScript("OnUpdate", nil)
        bar:SetValue(1)
    end
end

---------------------------------------------------------------------------
-- Cast list
---------------------------------------------------------------------------
local Casts = CreateFrame("Frame", "KickCompassCasts", UIParent, "BackdropTemplate")
Casts:Hide()
ns.Casts = Casts

local active = {}   -- unit -> cast
local list = {}     -- sorted
local testCasts

local function CreateCastRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(ROW_H)

    -- important glow: a coloured frame behind the row
    row.glow = row:CreateTexture(nil, "BACKGROUND")
    row.glow:SetPoint("TOPLEFT", -2, 2)
    row.glow:SetPoint("BOTTOMRIGHT", 2, -2)
    row.glow:SetColorTexture(1, 1, 1, 1)
    row.glowAnim = row.glow:CreateAnimationGroup()
    row.glowAnim:SetLooping("BOUNCE")
    local a = row.glowAnim:CreateAnimation("Alpha")
    a:SetFromAlpha(1) a:SetToAlpha(0.35) a:SetDuration(0.45)

    -- The animation changes the alpha of a child texture, the boolean sets the
    -- alpha of the holder, so both work at the same time.
    row.glowHolder = CreateFrame("Frame", nil, row)
    row.glowHolder:SetAllPoints()
    row.glowHolder:SetFrameLevel(math.max(row:GetFrameLevel() - 1, 0))
    row.glow:SetParent(row.glowHolder)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(ROW_H, ROW_H)
    row.icon:SetPoint("LEFT")
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    -- "targets you": a coloured outline on top of the row
    row.tgt = CreateFrame("Frame", nil, row, "BackdropTemplate")
    row.tgt:SetPoint("TOPLEFT", -1, 1)
    row.tgt:SetPoint("BOTTOMRIGHT", 1, -1)
    row.tgt:SetBackdrop({ edgeFile = WHITE, edgeSize = 2 })
    row.tgt:SetFrameLevel(row:GetFrameLevel() + 5)

    row.bar = CreateFrame("StatusBar", nil, row)
    row.bar:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 1, 0)
    row.bar:SetPoint("BOTTOMRIGHT")
    row.bar:SetStatusBarTexture(TEX)
    row.bar:SetMinMaxValues(0, 1)
    row.barTex = row.bar:GetStatusBarTexture()

    local bg = row.bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.05, 0.05, 0.9)

    row.lock = row.bar:CreateTexture(nil, "OVERLAY")
    row.lock:SetSize(ROW_H - 2, ROW_H - 2)
    row.lock:SetPoint("RIGHT", -2, 0)
    row.lock:SetTexture(LOCK_ICON)

    row.mob = row.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.mob:SetPoint("RIGHT", row.lock, "LEFT", -2, 0)
    row.mob:SetJustifyH("RIGHT")
    row.mob:SetTextColor(0.75, 0.75, 0.75)
    row.mob:SetShadowOffset(1, -1)
    row.mob:SetWidth(70)
    row.mob:SetWordWrap(false)

    row.spell = row.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.spell:SetPoint("LEFT", 4, 0)
    row.spell:SetPoint("RIGHT", row.mob, "LEFT", -4, 0)
    row.spell:SetJustifyH("LEFT")
    row.spell:SetShadowOffset(1, -1)
    row.spell:SetWordWrap(false)

    return row
end

local function FillRow(row, c)
    if not Try(row.icon, "SetTexture", c.tex) then row.icon:SetTexture(134400) end
    if not Try(row.spell, "SetText", c.name) then row.spell:SetText("?") end
    if not Try(row.mob, "SetText", c.mob) then row.mob:SetText("") end
    SetupBar(row.bar, c)
    row.cast = c
    AlphaBool(row.lock, c.notInt, 1, 0, 0)
    AlphaBool(row.glowHolder, c.important, 1, 0, 0)
    row.glow:SetVertexColor(Col("important"))
    row.glowAnim:Play()
    row.tgt:SetBackdropBorderColor(Col("target"))
    AlphaBool(row.tgt, c.targetsYou, 1, 0, 0)
    PaintCast(row.barTex, c, MyKickReadyRaw())
end

-- recolour rows when my kick becomes ready / goes on cooldown
function Casts:Recolor()
    if not self.rows then return end
    local ready = MyKickReadyRaw()
    for _, row in ipairs(self.rows) do
        if row:IsShown() and row.cast then PaintCast(row.barTex, row.cast, ready) end
    end
end

function Casts:Layout()
    local db = ns.db
    if not db then return end
    self:ClearAllPoints()
    self:SetPoint("TOPLEFT", ns.UI, "BOTTOMLEFT", 0, -4)
    self:SetWidth(db.width)
    self:SetScale(db.scale)
end

function Casts:Refresh()
    local db = ns.db
    if not db or not self.rows then return end
    wipe(list)
    if db.showCasts then
        local src = testCasts or active
        for _, c in pairs(src) do list[#list + 1] = c end
        sort(list, function(a, b) return (a.t or 0) < (b.t or 0) end)
    end
    local n = min(#list, db.castRows)
    for i = 1, n do
        local row = self.rows[i]
        if not row then
            row = CreateCastRow(self)
            row:SetPoint("TOPLEFT", PAD, -PAD - (i - 1) * (ROW_H + ROW_GAP))
            row:SetPoint("RIGHT", self, "RIGHT", -PAD, 0)
            self.rows[i] = row
        end
        FillRow(row, list[i])
        row:Show()
    end
    for i = n + 1, #self.rows do
        self.rows[i]:Hide()
        self.rows[i].glowAnim:Stop()
        self.rows[i].bar:SetScript("OnUpdate", nil)
    end
    if n > 0 then
        self:SetHeight(PAD * 2 + n * (ROW_H + ROW_GAP) - ROW_GAP)
        self:Show()
    else
        self:Hide()
    end
end

local pendingRefresh
local function QueueRefresh()
    if pendingRefresh then return end
    pendingRefresh = true
    C_Timer.After(0, function()
        pendingRefresh = nil
        Casts:Refresh()
    end)
end

local function UpdateUnit(unit)
    if not unit:find("^nameplate%d") then return end
    if UnitExists(unit) and IsEnemy(unit) then
        local old = active[unit]
        local c = ReadCast(unit, old)
        if c then
            if not old then c.t = GetTime() end
            active[unit] = c
        else
            active[unit] = nil
        end
    else
        active[unit] = nil
    end
    QueueRefresh()
end

local function RemoveUnit(unit)
    if active[unit] then
        active[unit] = nil
        QueueRefresh()
    end
end

---------------------------------------------------------------------------
-- Kick alarm (focus, otherwise target)
---------------------------------------------------------------------------
local Alarm = CreateFrame("Frame", "KickCompassAlarm", UIParent)
Alarm:Hide()
ns.Alarm = Alarm
local alarmCast = {}
local alarmUnit, alarmActive

local function AlarmUnit()
    if UnitExists("focus") and IsEnemy("focus") then return "focus" end
    if UnitExists("target") and IsEnemy("target") then return "target" end
end

local function MyKickReady()
    local me = ns.members and ns.members.player
    if not me or not me.spellID then return false end
    if not ns.IsReady(me) then return false end
    local rot = ns.db.rotation
    if rot and #rot > 0 then
        return ns.GetNext() == me
    end
    return true
end

function Alarm:Build()
    self:SetSize(220, 64)
    self:SetFrameStrata("HIGH")
    self:SetClampedToScreen(true)
    self:SetMovable(true)

    -- layers: important filter > interruptible filter > range dimming > content
    self.impLayer = CreateFrame("Frame", nil, self)
    self.impLayer:SetAllPoints()
    self.intLayer = CreateFrame("Frame", nil, self.impLayer)
    self.intLayer:SetAllPoints()
    self.rangeLayer = CreateFrame("Frame", nil, self.intLayer)
    self.rangeLayer:SetAllPoints()
    local p = self.rangeLayer

    self.icon = p:CreateTexture(nil, "ARTWORK")
    self.icon:SetSize(44, 44)
    self.icon:SetPoint("TOPLEFT")
    self.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local border = p:CreateTexture(nil, "BACKGROUND")
    border:SetPoint("TOPLEFT", self.icon, -2, 2)
    border:SetPoint("BOTTOMRIGHT", self.icon, 2, -2)
    border:SetColorTexture(0, 0, 0, 1)

    self.kick = p:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    self.kick:SetPoint("TOPLEFT", self.icon, "TOPRIGHT", 8, 2)
    self.kick:SetText(L.KICK_NOW)
    self.kick:SetTextColor(1, 0.25, 0.1)
    self.kick:SetShadowOffset(2, -2)

    self.spell = p:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    self.spell:SetPoint("TOPLEFT", self.kick, "BOTTOMLEFT", 0, -2)
    self.spell:SetPoint("RIGHT", self, "RIGHT", 0, 0)
    self.spell:SetJustifyH("LEFT")
    self.spell:SetWordWrap(false)
    self.spell:SetShadowOffset(1, -1)

    self.bar = CreateFrame("StatusBar", nil, p)
    self.bar:SetPoint("BOTTOMLEFT", self.icon, "BOTTOMRIGHT", 8, 0)
    self.bar:SetPoint("RIGHT", self, "RIGHT")
    self.bar:SetHeight(8)
    self.bar:SetStatusBarTexture(TEX)
    self.barTex = self.bar:GetStatusBarTexture()
    self.bar:SetMinMaxValues(0, 1)
    local bg = self.bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.7)

    self.pulse = self:CreateAnimationGroup()
    self.pulse:SetLooping("BOUNCE")
    local sc = self.pulse:CreateAnimation("Scale")
    sc:SetScaleFrom(1, 1) sc:SetScaleTo(1.08, 1.08) sc:SetDuration(0.3)

    -- drag handle (only while unlocked)
    self.handle = CreateFrame("Frame", nil, self, "BackdropTemplate")
    self.handle:SetPoint("TOPLEFT", -4, 4)
    self.handle:SetPoint("BOTTOMRIGHT", 4, -4)
    self.handle:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    self.handle:SetBackdropColor(0.1, 0.45, 0.6, 0.35)
    self.handle:SetBackdropBorderColor(0.1, 0.45, 0.6, 1)
    self.handle:EnableMouse(true)
    self.handle:RegisterForDrag("LeftButton")
    self.handle:SetScript("OnDragStart", function() Alarm:StartMoving() end)
    self.handle:SetScript("OnDragStop", function()
        Alarm:StopMovingOrSizing()
        local pt, _, rp, x, y = Alarm:GetPoint()
        ns.db.alarmPoint = { pt, rp, x, y }
    end)
    self.handle:Hide()
end

function Alarm:RestorePosition()
    local pt = ns.db.alarmPoint
    self:ClearAllPoints()
    self:SetPoint(pt[1] or "CENTER", UIParent, pt[2] or "CENTER", pt[3] or 0, pt[4] or 150)
end

function Alarm:ResetPosition()
    ns.db.alarmPoint = { "CENTER", "CENTER", 0, 150 }
    self:RestorePosition()
end

function Alarm:Fill(c)
    if not Try(self.icon, "SetTexture", c.tex) then self.icon:SetTexture(134400) end
    if not Try(self.spell, "SetText", c.name) then self.spell:SetText("") end
    SetupBar(self.bar, c)
    PaintCast(self.barTex, c, true)
    if ns.db.alarmImportant then
        AlphaBool(self.impLayer, c.important, 1, 0, 1)
    else
        self.impLayer:SetAlpha(1)
    end
    AlphaBool(self.intLayer, c.notInt, 0, 1, 1)
end

function Alarm:UpdateRange()
    if not alarmUnit then self.rangeLayer:SetAlpha(1) return end
    local me = ns.members.player
    local r
    if me and me.spellID and C_Spell.IsSpellInRange then
        local ok, v = pcall(C_Spell.IsSpellInRange, me.spellID, alarmUnit)
        if ok then r = v end
    end
    AlphaBool(self.rangeLayer, r, 1, 0.35, 1)
end

-- decide visibility (non-secret facts only)
function Alarm:Evaluate()
    if ns.testMode then return end
    local show = ns.db.alarm and alarmActive and MyKickReady()
    if show and not self:IsShown() then
        self:Show()
        self.pulse:Play()
    elseif not show and self:IsShown() then
        self.pulse:Stop()
        self:Hide()
    end
end

local function RefreshAlarm(startedNow)
    if ns.testMode then return end
    alarmUnit = AlarmUnit()
    alarmActive = false
    if alarmUnit and ReadCast(alarmUnit, alarmCast) then
        alarmActive = true
        Alarm:Fill(alarmCast)
        Alarm:UpdateRange()
    end
    Alarm:Evaluate()
    if startedNow and alarmActive and Alarm:IsShown() and ns.db.alarmSound then
        -- skip the sound only when we KNOW the cast doesn't matter
        local imp, notInt = Safe(alarmCast.important), Safe(alarmCast.notInt)
        if notInt ~= true and not (ns.db.alarmImportant and imp == false) then
            PlaySound(SOUNDKIT.RAID_WARNING or 8959, "Master")
        end
    end
end

-- The alarm can be moved while the frame is unlocked and test mode runs
-- (test mode keeps it on screen). Never shown as a permanent placeholder.
function ns.ApplyAlarmLock()
    if not Alarm.handle then return end
    Alarm.handle:SetShown(ns.testMode and not ns.db.locked)
end

---------------------------------------------------------------------------
-- Test mode
---------------------------------------------------------------------------
local FAKE_CASTS = {
    { spell = 116,    mob = "DEMO_MOB_1", len = 2.5, important = false, notInt = false, targetsYou = true },
    { spell = 8092,   mob = "DEMO_MOB_2", len = 3.0, important = true,  notInt = false },
    { spell = 133,    mob = "DEMO_MOB_3", len = 2.0, important = false, notInt = true  },
}

local testTicker
function ns.CastsTest(on)
    if testTicker then testTicker:Cancel() testTicker = nil end
    if not on then
        testCasts = nil
        Alarm.pulse:Stop()
        Alarm:Hide()
        ns.ApplyAlarmLock()
        Casts:Refresh()
        RefreshAlarm()
        return
    end
    testCasts = {}
    local function Cycle()
        local now = GetTime()
        wipe(testCasts)
        for i, f in ipairs(FAKE_CASTS) do
            testCasts[i] = {
                t = now + i * 0.01, start = now, len = f.len,
                name = C_Spell.GetSpellName(f.spell), tex = C_Spell.GetSpellTexture(f.spell),
                mob = L[f.mob], important = f.important, notInt = f.notInt, targetsYou = f.targetsYou,
            }
        end
        Casts:Refresh()
        if ns.db.alarm then
            Alarm:Fill(testCasts[2])
            Alarm.rangeLayer:SetAlpha(1)
            Alarm:Show()
            Alarm.pulse:Play()
            if ns.db.alarmSound then PlaySound(SOUNDKIT.RAID_WARNING or 8959, "Master") end
        else
            Alarm.pulse:Stop()
            Alarm:Hide()
        end
    end
    ns.ApplyAlarmLock()
    Cycle()
    testTicker = C_Timer.NewTicker(3.5, Cycle)
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local START = {
    UNIT_SPELLCAST_START = true, UNIT_SPELLCAST_CHANNEL_START = true,
    UNIT_SPELLCAST_EMPOWER_START = true,
}
local STOP = {
    UNIT_SPELLCAST_STOP = true, UNIT_SPELLCAST_CHANNEL_STOP = true,
    UNIT_SPELLCAST_EMPOWER_STOP = true, UNIT_SPELLCAST_FAILED = true,
    UNIT_SPELLCAST_INTERRUPTED = true,
}
local CHANGE = {
    UNIT_SPELLCAST_INTERRUPTIBLE = true, UNIT_SPELLCAST_NOT_INTERRUPTIBLE = true,
    UNIT_SPELLCAST_DELAYED = true, UNIT_SPELLCAST_CHANNEL_UPDATE = true,
}

local ev = CreateFrame("Frame")

local function OnEvent(_, event, unit)
    if issecret(unit) then return end
    if START[event] or STOP[event] or CHANGE[event] then
        if not unit then return end
        if unit:find("^nameplate%d") then
            if STOP[event] then RemoveUnit(unit) else UpdateUnit(unit) end
        end
        if unit == "focus" or unit == "target" then
            if STOP[event] then
                if unit == alarmUnit then alarmActive = false Alarm:Evaluate() end
            else
                RefreshAlarm(START[event] and unit == AlarmUnit())
            end
        end
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        UpdateUnit(unit)
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        RemoveUnit(unit)
    elseif event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED" then
        RefreshAlarm()
    elseif event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_ENTERING_WORLD" then
        -- clean up anything we may have missed
        for u in pairs(active) do
            if not UnitExists(u) or not ReadCast(u) then active[u] = nil end
        end
        QueueRefresh()
        RefreshAlarm()
    end
end

function ns.InitCasts()
    Casts.rows = {}
    Casts:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    Casts:SetBackdropColor(0, 0, 0, 0.35)
    Casts:SetBackdropBorderColor(0, 0, 0, 0.9)
    Casts:SetFrameStrata("MEDIUM")
    Casts:Layout()

    Alarm:Build()
    Alarm:RestorePosition()
    Alarm:SetScale(ns.db.alarmScale or 1)

    for e in pairs(START) do pcall(ev.RegisterEvent, ev, e) end
    for e in pairs(STOP) do pcall(ev.RegisterEvent, ev, e) end
    for e in pairs(CHANGE) do pcall(ev.RegisterEvent, ev, e) end
    for _, e in ipairs({ "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_TARGET_CHANGED",
                         "PLAYER_FOCUS_CHANGED", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", OnEvent)

    -- the alarm must appear when the kick comes off cooldown mid-cast,
    -- and vanish when someone else kicks first
    local acc, lastReady = 0, nil
    ev:SetScript("OnUpdate", function(_, elapsed)
        acc = acc + elapsed
        if acc < 0.1 then return end
        acc = 0
        local ready = MyKickReadyRaw()
        if ready ~= lastReady then
            lastReady = ready
            Casts:Recolor()
        end
        if alarmActive and not ns.testMode then
            Alarm:Evaluate()
            if Alarm:IsShown() then Alarm:UpdateRange() end
        end
    end)

    ns.ApplyAlarmLock()
end

function ns.RefreshCasts()
    if not Casts.rows then return end
    Casts:Layout()
    Casts:Refresh()
    Alarm:SetScale(ns.db.alarmScale or 1)
    ns.ApplyAlarmLock()
end
