local ADDON, ns = ...
local L = ns.L

---------------------------------------------------------------------------
-- Secret-value safety
-- Midnight wraps combat data in "secret values". Addons may display them but
-- must never compare or branch on them. Every value from the game that could
-- be secret goes through Safe(): secret -> nil, otherwise unchanged.
---------------------------------------------------------------------------
local issecret = issecretvalue or function() return false end
local function Safe(v)
    if issecret(v) then return nil end
    return v
end
ns.Safe = Safe

local GetTime, pairs, ipairs, tonumber, type, pcall = GetTime, pairs, ipairs, tonumber, type, pcall
local tinsert, tremove, wipe, sort, abs = table.insert, table.remove, wipe, table.sort, math.abs

local PREFIX  = "KICKCOMPASS"
local VERSION = 1

-- timing windows (seconds)
local BATCH_DELAY   = 0.15  -- collect interrupt events before attributing them
local CAST_BEFORE   = 0.40  -- party cast may come this long before the interrupt
local CAST_AFTER    = 0.20  -- ... or this long after it
local MISS_CHECK    = 0.60  -- own kick without an interrupt after this = missed

ns.members = {}   -- unit -> member
ns.order   = {}   -- ordered unit list
ns.feed    = {}
ns.stats   = { kicks = {}, missed = {}, class = {} }

local DEFAULTS = {
    point      = { "CENTER", "CENTER", 320, -40 },
    scale      = 1,
    width      = 210,
    locked     = false,
    showFeed   = true,
    feedLines  = 5,
    hideNoKick = true,
    showSolo   = false,
    showNext   = true,
    rotation   = {},
    learned    = {},
    -- 1.1: enemy casts, alarm
    showCasts      = true,
    castRows       = 4,
    alarm          = true,
    alarmImportant = false,
    alarmSound     = false,
    alarmScale     = 1,
    alarmPoint     = { "CENTER", "CENTER", 0, 150 },
    -- 1.2: colours, dungeon kick list
    colors         = {},
    listAuto       = true,
    listHideCombat = true,
    listPoint      = { "LEFT", "LEFT", 40, 60 },
}

local function CopyDefaults(src, dst)
    for k, v in pairs(src) do
        if dst[k] == nil then
            if type(v) == "table" then dst[k] = CopyDefaults(v, {}) else dst[k] = v end
        end
    end
    return dst
end

local function Print(msg)
    print("|cff33ccffKickCompass|r: " .. msg)
end
ns.Print = Print

---------------------------------------------------------------------------
-- Spec helpers
---------------------------------------------------------------------------
local GetSpecIndex = (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization) or GetSpecialization
local GetSpecInfo  = (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo) or GetSpecializationInfo

local function PlayerSpecID()
    local idx = GetSpecIndex and GetSpecIndex()
    if idx and GetSpecInfo then
        local id = GetSpecInfo(idx)
        if id and id > 0 then return id end
    end
end

local function PlayerFullName()
    local name, realm = UnitFullName("player")
    return (name or "?") .. "-" .. (realm or GetNormalizedRealmName() or "")
end

local function LearnKey(spellID)
    return PlayerFullName() .. ":" .. spellID
end

---------------------------------------------------------------------------
-- Members
---------------------------------------------------------------------------
function ns.ResolveKick(m)
    local spell, cd
    if m.syncSpell and m.syncSpell > 0 then
        spell, cd = m.syncSpell, m.syncCD
    else
        local entry = ns.LookupKick(m.class, m.specID, m.role)
        if entry then spell, cd = entry[1], entry[2] end
    end
    if m.unit == "player" and spell then
        local learned = ns.db.learned[LearnKey(spell)]
        if learned then cd = learned end
    end
    m.spellID, m.cd = spell, cd
end

local UNITS = { "player", "party1", "party2", "party3", "party4" }
local OWNER = { player = "player", pet = "player" }
for i = 1, 4 do
    OWNER["party" .. i]    = "party" .. i
    OWNER["partypet" .. i] = "party" .. i
end

local inspectQueue, pendingInspect, pendingSince = {}, nil, 0
function ns.QueueInspect(unit) inspectQueue[unit] = true end

function ns.UpdateRoster()
    if ns.testMode then return end
    local byKey = {}
    for _, m in pairs(ns.members) do
        if m.key then byKey[m.key] = m end
    end

    local members, order = {}, {}
    for _, unit in ipairs(UNITS) do
        if UnitExists(unit) then
            local guid = Safe(UnitGUID(unit))
            local name = Safe(UnitName(unit)) or unit
            local full = Safe(GetUnitName(unit, true)) or name
            local key  = guid or full
            local m = byKey[key] or { cdEnd = 0, lastCast = 0 }
            m.unit, m.guid, m.name, m.fullName, m.key = unit, guid, name, full, key
            local _, class = UnitClass(unit)
            m.class = Safe(class) or m.class
            m.role  = Safe(UnitGroupRolesAssigned(unit))
            if unit == "player" then m.specID = PlayerSpecID() end
            ns.ResolveKick(m)
            members[unit] = m
            order[#order + 1] = unit
            if unit ~= "player" and not m.specID and not m.syncSpell then
                ns.QueueInspect(unit)
            end
        end
    end
    ns.members, ns.order = members, order
    if ns.UI and ns.UI.Rebuild then ns.UI:Rebuild() end
end

local function MemberByGUID(guid)
    if not guid then return nil end
    for _, m in pairs(ns.members) do
        if m.guid == guid then return m end
    end
end

local function MemberByName(sender)
    if not sender then return nil end
    local short = Ambiguate(sender, "none")
    for _, m in pairs(ns.members) do
        if m.fullName and Ambiguate(m.fullName, "none") == short then return m end
    end
end

---------------------------------------------------------------------------
-- Inspect (spec detection of party members, out of combat only)
---------------------------------------------------------------------------
local function ProcessInspect()
    if pendingInspect and GetTime() - pendingSince < 4 then return end
    pendingInspect = nil
    if ns.testMode or InCombatLockdown() then return end
    if InspectFrame and InspectFrame:IsShown() then return end
    for unit in pairs(inspectQueue) do
        inspectQueue[unit] = nil
        local m = ns.members[unit]
        if m and m.guid and not m.specID and UnitIsConnected(unit) and CanInspect(unit) then
            pendingInspect, pendingSince = m.guid, GetTime()
            NotifyInspect(unit)
            return
        end
    end
end

local function OnInspectReady(guid)
    guid = Safe(guid)
    if not guid or guid ~= pendingInspect then return end
    pendingInspect = nil
    local m = MemberByGUID(guid)
    if m and UnitExists(m.unit) then
        local spec = Safe(GetInspectSpecialization(m.unit))
        if spec and spec > 0 then
            m.specID = spec
            if not m.syncSpell then ns.ResolveKick(m) end
            if ns.UI then ns.UI:Rebuild() end
        end
    end
    if not (InspectFrame and InspectFrame:IsShown()) then ClearInspectPlayer() end
end

---------------------------------------------------------------------------
-- Cooldowns, feed, stats
---------------------------------------------------------------------------
function ns.StartCooldown(m, t, estimated, cd)
    if cd and cd > 0 then m.cd = cd end
    if not m.cd then return end
    m.cdEnd = t + m.cd
    m.estimated = estimated and true or false
end

function ns.IsReady(m, now)
    return m.spellID and (m.cdEnd or 0) <= (now or GetTime())
end

function ns.AddFeed(e)
    e.t = GetTime()
    tinsert(ns.feed, 1, e)
    while #ns.feed > 10 do tremove(ns.feed) end
    if ns.UI and ns.UI.UpdateFeed then ns.UI:UpdateFeed() end
end

local function CountKick(m)
    local n = m.name or "?"
    ns.stats.kicks[n] = (ns.stats.kicks[n] or 0) + 1
    ns.stats.class[n] = m.class
end

local function CountMiss(m)
    local n = m.name or "?"
    ns.stats.missed[n] = (ns.stats.missed[n] or 0) + 1
    ns.stats.class[n] = m.class
end

-- Next kicker: fixed rotation if set, otherwise the ready player with the shortest cooldown
function ns.GetNext(now)
    now = now or GetTime()
    local rot = ns.db and ns.db.rotation
    if rot and #rot > 0 then
        for _, wanted in ipairs(rot) do
            for _, unit in ipairs(ns.order) do
                local m = ns.members[unit]
                if m and m.name and m.name:lower() == wanted:lower() and ns.IsReady(m, now) then
                    return m
                end
            end
        end
        return nil
    end
    local best
    for _, unit in ipairs(ns.order) do
        local m = ns.members[unit]
        if m and ns.IsReady(m, now) and (not best or (m.cd or 99) < (best.cd or 99)) then
            best = m
        end
    end
    return best
end

---------------------------------------------------------------------------
-- Sync (only where Blizzard allows addon messages: not during M+ runs / encounters)
---------------------------------------------------------------------------
local function CanSync()
    if not IsInGroup() then return false end
    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then return false end
    if IsEncounterInProgress and IsEncounterInProgress() then return false end
    if C_ChatInfo.InChatMessagingLockdown then
        local locked = Safe(C_ChatInfo.InChatMessagingLockdown())
        if locked then return false end
    end
    return true
end

local function SyncChannel()
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
    if IsInRaid() then return "RAID" end
    return "PARTY"
end

local function Send(msg)
    if not CanSync() then return end
    pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, SyncChannel())
end

local lastHello = 0
function ns.SendHello(force)
    local now = GetTime()
    if not force and now - lastHello < 5 then return end
    lastHello = now
    local me = ns.members.player
    if not me then return end
    Send(("H:%d:%d:%d:%d"):format(VERSION, me.specID or 0, me.spellID or 0, me.cd or 0))
end

local function OnAddonMessage(prefix, text, _, sender)
    prefix, text, sender = Safe(prefix), Safe(text), Safe(sender)
    if prefix ~= PREFIX or not text or ns.testMode then return end
    local m = MemberByName(sender)
    if not m or m.unit == "player" then return end
    m.hasAddon = true
    local cmd, a, b, c, d = strsplit(":", text)
    if cmd == "H" then
        local spec, spell, cd = tonumber(b), tonumber(c), tonumber(d)
        if spec and spec > 0 then m.specID = spec end
        if spell and spell > 0 and cd and cd > 0 then
            m.syncSpell, m.syncCD = spell, cd
        else
            m.syncSpell, m.syncCD = nil, nil
        end
        ns.ResolveKick(m)
        if ns.UI then ns.UI:Rebuild() end
    elseif cmd == "K" then
        local spell, cd = tonumber(a), tonumber(b)
        if spell and spell > 0 then m.spellID = spell end
        local now = GetTime()
        m.lastKnownKick = now
        ns.StartCooldown(m, now, false, cd)
    elseif cmd == "Q" then
        ns.SendHello()
    end
end

---------------------------------------------------------------------------
-- Own kick
---------------------------------------------------------------------------
local function LearnOwnCooldown(spellID)
    C_Timer.After(0.2, function()
        local info = C_Spell.GetSpellCooldown(spellID)
        if not info then return end
        local dur = Safe(info.duration)
        if dur and dur > 2 then
            dur = math.floor(dur + 0.5)
            local key = LearnKey(spellID)
            local me = ns.members.player
            if ns.db.learned[key] ~= dur then
                ns.db.learned[key] = dur
                if me and me.spellID == spellID then me.cd = dur end
                ns.SendHello(true)
            end
        end
    end)
end

local function OnOwnKick(m, spellID, now)
    if spellID ~= m.spellID then
        m.spellID = spellID
        m.cd = ns.db.learned[LearnKey(spellID)] or ns.KICK_SPELLS[spellID] or m.cd
    end
    ns.StartCooldown(m, now, false)
    m.lastKnownKick = now
    LearnOwnCooldown(spellID)
    Send(("K:%d:%d"):format(spellID, m.cd or 0))
    C_Timer.After(MISS_CHECK, function()
        if (m.lastAttributed or 0) < now - 0.25 then
            CountMiss(m)
            ns.AddFeed({ name = m.name, class = m.class, missed = true })
        end
    end)
end

---------------------------------------------------------------------------
-- Casts of the group
---------------------------------------------------------------------------
local function OnSucceeded(unit, _, spellID)
    if issecret(unit) or ns.testMode then return end
    local owner = OWNER[unit]
    if not owner then return end
    local m = ns.members[owner]
    if not m then return end
    local now = GetTime()
    local kick = ns.CanonicalKick(Safe(spellID))

    if owner == "player" then
        if kick then OnOwnKick(m, kick, now) end
        return
    end

    -- party member (or their pet) cast something. The spell ID is usually secret in
    -- keys, but the timing alone is enough for correlation with interrupts.
    m.lastCast = now
    if kick then
        -- visible kick (open world / outside restricted content): exact
        if kick ~= m.spellID then
            m.spellID = kick
            m.cd = m.syncCD or ns.KICK_SPELLS[kick]
        end
        m.lastKnownKick = now
        ns.StartCooldown(m, now, false)
        C_Timer.After(MISS_CHECK, function()
            if (m.lastAttributed or 0) < now - 0.25 then
                CountMiss(m)
                ns.AddFeed({ name = m.name, class = m.class, missed = true })
            end
        end)
    end
end

---------------------------------------------------------------------------
-- Interrupts on enemies
---------------------------------------------------------------------------
local function IsEnemyToken(unit)
    if not (unit == "target" or unit == "focus" or unit == "softenemy"
        or unit:find("^nameplate%d") or unit:find("^boss%d")) then
        return false
    end
    local ok, attackable = pcall(UnitCanAttack, "player", unit)
    if ok then
        attackable = Safe(attackable)
        if attackable == false then return false end
    end
    return true
end

local function SameUnit(a, b, dt)
    if a == b then return true end
    local ok, same = pcall(UnitIsUnit, a, b)
    if ok then
        same = Safe(same)
        if same ~= nil then return same end
    end
    return dt < 0.03
end

local function Attribute(ev, m, estimated, t0)
    local entry = { spell = ev.spell, est = estimated }
    if m then
        entry.name, entry.class = m.name, m.class
        m.lastAttributed = t0
        if m.unit ~= "player" and not (m.lastKnownKick and abs(t0 - m.lastKnownKick) < 0.6) then
            local start = (m.lastCast and abs(t0 - m.lastCast) <= CAST_BEFORE) and m.lastCast or t0
            ns.StartCooldown(m, start, estimated)
        end
        CountKick(m)
    end
    ns.AddFeed(entry)
end

local batch

local function FlushBatch()
    local b = batch
    batch = nil
    if not b then return end
    local t0, used = b.t, {}

    local function NextOpen()
        for _, ev in ipairs(b.events) do
            if not ev.done then return ev end
        end
    end

    -- 1) interruptedBy GUID readable -> exact
    for _, ev in ipairs(b.events) do
        local m = MemberByGUID(ev.by)
        if m and not used[m] then
            ev.done, used[m] = true, true
            Attribute(ev, m, false, t0)
        end
    end

    -- 2) exact kicks we saw directly (own kick, visible party kick, sync message)
    for _, unit in ipairs(ns.order) do
        local m = ns.members[unit]
        if m and not used[m] and m.lastKnownKick and abs(t0 - m.lastKnownKick) < 0.6 then
            local ev = NextOpen()
            if not ev then break end
            ev.done, used[m] = true, true
            Attribute(ev, m, false, t0)
        end
    end

    -- 3) correlation: party member cast something at the same moment
    local ev = NextOpen()
    while ev do
        local best, bestScore
        for _, unit in ipairs(ns.order) do
            local m = ns.members[unit]
            if m and unit ~= "player" and m.spellID and not used[m] and m.lastCast then
                local dt = t0 - m.lastCast
                if dt <= CAST_BEFORE and dt >= -CAST_AFTER then
                    local onCD = (m.cdEnd or 0) > t0 + 0.5
                    if not onCD or m.estimated then
                        local score = abs(dt) + (onCD and 0.3 or 0)
                        if not bestScore or score < bestScore then best, bestScore = m, score end
                    end
                end
            end
        end
        if not best then
            -- no cast signal: if exactly one party member could have kicked, take them
            local count, only = 0, nil
            for _, unit in ipairs(ns.order) do
                local m = ns.members[unit]
                if m and unit ~= "player" and not used[m] and ns.IsReady(m, t0 + 0.5) then
                    count, only = count + 1, m
                end
            end
            if count == 1 then best = only end
        end
        ev.done = true
        if best then used[best] = true end
        Attribute(ev, best, true, t0)
        ev = NextOpen()
    end
end

local function OnInterrupted(unit, _, spellID, interruptedBy)
    if issecret(unit) or ns.testMode then return end
    if not IsEnemyToken(unit) then return end
    local now = GetTime()
    local ev = { unit = unit, t = now, spell = Safe(spellID), by = Safe(interruptedBy) }
    if batch then
        for _, e in ipairs(batch.events) do
            if SameUnit(e.unit, unit, now - e.t) then
                e.spell = e.spell or ev.spell
                e.by = e.by or ev.by
                return
            end
        end
        tinsert(batch.events, ev)
    else
        batch = { t = now, events = { ev } }
        C_Timer.After(BATCH_DELAY, FlushBatch)
    end
end

---------------------------------------------------------------------------
-- Stats
---------------------------------------------------------------------------
function ns.PrintStats(header)
    local list = {}
    for name in pairs(ns.stats.class) do list[#list + 1] = name end
    if #list == 0 then Print(L.STATS_NONE) return end
    sort(list, function(a, b) return (ns.stats.kicks[a] or 0) > (ns.stats.kicks[b] or 0) end)
    Print(header or L.STATS_HEAD)
    for _, name in ipairs(list) do
        local c = RAID_CLASS_COLORS[ns.stats.class[name] or ""]
        local n = c and c:WrapTextInColorCode(name) or name
        local missed = ns.stats.missed[name] or 0
        print(("   %s: %d%s"):format(n, ns.stats.kicks[name] or 0,
            missed > 0 and (" |cffff5555(" .. missed .. " " .. L.MISSED .. ")|r") or ""))
    end
end

function ns.ResetStats()
    wipe(ns.stats.kicks); wipe(ns.stats.missed); wipe(ns.stats.class)
end

---------------------------------------------------------------------------
-- Test mode
---------------------------------------------------------------------------
local FAKE = {
    { "Kompassi",  "ROGUE",       1766,   15 },
    { "Bonkbrecher", "WARRIOR",   6552,   15 },
    { "Frostnase", "MAGE",        2139,   24 },
    { "Donnerbart", "SHAMAN",     57994,  30 },
    { "Hörnchen",  "DEMONHUNTER", 183752, 15 },
}
local FAKE_SPELLS = { 116, 133, 686, 8092, 2061 }
local testTicker

function ns.ToggleTest()
    if ns.testMode then
        ns.testMode = false
        if testTicker then testTicker:Cancel() testTicker = nil end
        ns.members, ns.order = {}, {}
        wipe(ns.feed)
        ns.UpdateRoster()
        if ns.CastsTest then ns.CastsTest(false) end
        if ns.ListTest then ns.ListTest(false) end
        Print(L.TEST_OFF)
        return
    end
    ns.testMode = true
    ns.members, ns.order = {}, {}
    local now = GetTime()
    for i, f in ipairs(FAKE) do
        local unit = i == 1 and "player" or ("party" .. (i - 1))
        ns.members[unit] = { unit = unit, name = f[1], class = f[2], spellID = f[3], cd = f[4],
                             cdEnd = now + math.random(0, f[4]), estimated = i > 2 }
        ns.order[#ns.order + 1] = unit
    end
    testTicker = C_Timer.NewTicker(2.5, function()
        local t = GetTime()
        local ready = {}
        for _, unit in ipairs(ns.order) do
            local m = ns.members[unit]
            if ns.IsReady(m, t) then ready[#ready + 1] = m end
        end
        if #ready == 0 then return end
        local m = ready[math.random(#ready)]
        ns.StartCooldown(m, t, m.unit ~= "player")
        if math.random() < 0.12 then
            ns.AddFeed({ name = m.name, class = m.class, missed = true })
        else
            ns.AddFeed({ name = m.name, class = m.class, spell = FAKE_SPELLS[math.random(#FAKE_SPELLS)], est = m.estimated })
        end
    end)
    if ns.UI then ns.UI:Rebuild() end
    if ns.CastsTest then ns.CastsTest(true) end
    if ns.ListTest then ns.ListTest(true) end
    Print(L.TEST_ON)
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local f = CreateFrame("Frame")
ns.eventFrame = f

f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        if ... ~= ADDON then return end
        self:UnregisterEvent("ADDON_LOADED")
        KickCompassDB = CopyDefaults(DEFAULTS, KickCompassDB or {})
        ns.db = KickCompassDB
        C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
        for _, e in ipairs({
            "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "PLAYER_SPECIALIZATION_CHANGED",
            "INSPECT_READY", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_INTERRUPTED",
            "CHAT_MSG_ADDON", "CHALLENGE_MODE_START", "CHALLENGE_MODE_COMPLETED",
            "PLAYER_ROLES_ASSIGNED",
        }) do
            pcall(self.RegisterEvent, self, e)
        end
        if ns.UI then ns.UI:Init() end
        if ns.InitCasts then ns.InitCasts() end
        if ns.InitList then ns.InitList() end
        if ns.InitOptions then ns.InitOptions() end
        C_Timer.NewTicker(2, ProcessInspect)

    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        OnSucceeded(...)

    elseif event == "UNIT_SPELLCAST_INTERRUPTED" then
        OnInterrupted(...)

    elseif event == "CHAT_MSG_ADDON" then
        OnAddonMessage(...)

    elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ROLES_ASSIGNED" then
        local before = #ns.order
        ns.UpdateRoster()
        if #ns.order > before then
            C_Timer.After(1, function() ns.SendHello(true) end)
        end

    elseif event == "PLAYER_ENTERING_WORLD" then
        ns.UpdateRoster()
        C_Timer.After(3, function()
            ns.SendHello(true)
            Send("Q")
        end)

    elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
        local unit = Safe(...)
        if unit == "player" then
            local me = ns.members.player
            if me then
                me.specID = PlayerSpecID()
                ns.ResolveKick(me)
                ns.SendHello(true)
            end
        elseif unit and ns.members[unit] then
            ns.members[unit].specID = nil
            ns.QueueInspect(unit)
        end
        if ns.UI then ns.UI:Rebuild() end

    elseif event == "INSPECT_READY" then
        OnInspectReady(...)

    elseif event == "CHALLENGE_MODE_START" then
        ns.ResetStats()
        wipe(ns.feed)
        for _, m in pairs(ns.members) do m.cdEnd = 0 end

    elseif event == "CHALLENGE_MODE_COMPLETED" then
        C_Timer.After(2, function() ns.PrintStats(L.KEY_DONE) end)
    end
end)
