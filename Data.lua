local ADDON, ns = ...

-- Interrupt per class / spec.
-- [specID] = { spellID, cooldown }   |   false = spec has no interrupt
-- default  = used when the spec is unknown (not inspected yet)
-- healer   = used when the spec is unknown but the role is HEALER
-- Cooldowns are base values. Talent reductions are learned from the player's own
-- client and shared via sync by party members who also run KickCompass.
ns.KICKS = {
    WARRIOR     = { default = { 6552, 15 } },                       -- Pummel
    PALADIN     = { default = { 96231, 15 } },                      -- Rebuke
    HUNTER      = { default = { 147362, 24 },                       -- Counter Shot
                    [255]   = { 187707, 15 } },                     -- Muzzle (Survival)
    ROGUE       = { default = { 1766, 15 } },                       -- Kick
    PRIEST      = { default = { 15487, 45 },                        -- Silence (Shadow)
                    [256] = false, [257] = false, healer = false },
    DEATHKNIGHT = { default = { 47528, 15 } },                      -- Mind Freeze
    SHAMAN      = { default = { 57994, 12 },                        -- Wind Shear
                    [264] = { 57994, 30 }, healer = { 57994, 30 } },
    MAGE        = { default = { 2139, 24 } },                       -- Counterspell
    WARLOCK     = { default = { 19647, 24 },                        -- Spell Lock (Felhunter)
                    [266] = { 89766, 30 } },                        -- Axe Toss (Felguard)
    MONK        = { default = { 116705, 15 } },                     -- Spear Hand Strike
    DRUID       = { default = { 106839, 15 },                       -- Skull Bash
                    [102] = { 78675, 60 },                          -- Solar Beam
                    [105] = false, healer = false },
    DEMONHUNTER = { default = { 183752, 15 } },                     -- Disrupt
    EVOKER      = { default = { 351338, 40 } },                     -- Quell
}

-- Spells that are cast under a different ID (pet commands etc.) -> canonical kick
ns.SPELL_ALIAS = {
    [119910] = 19647,  -- Command Demon: Spell Lock
    [132409] = 19647,  -- Spell Lock (Grimoire of Sacrifice)
    [119914] = 89766,  -- Command Demon: Axe Toss
}

ns.KICK_SPELLS = {}  -- canonical spellID -> default cooldown
for _, t in pairs(ns.KICKS) do
    for _, v in pairs(t) do
        if v and not ns.KICK_SPELLS[v[1]] then ns.KICK_SPELLS[v[1]] = v[2] end
    end
end

function ns.CanonicalKick(spellID)
    if not spellID then return nil end
    local id = ns.SPELL_ALIAS[spellID] or spellID
    if ns.KICK_SPELLS[id] then return id end
end

function ns.LookupKick(class, specID, role)
    local t = class and ns.KICKS[class]
    if not t then return nil end
    if specID and t[specID] ~= nil then return t[specID] or nil end
    if role == "HEALER" and t.healer ~= nil then return t.healer or nil end
    return t.default
end
