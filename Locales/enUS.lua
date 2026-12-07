-- English is the base: every other language only overrides what it translates,
-- anything missing falls back to English automatically.
local ADDON, ns = ...

local L = setmetatable({}, { __index = function(_, k) return k end })
ns.L = L

L.READY               = "Ready"
L.NO_KICK             = "no kick"
L.MISSED              = "missed"
L.UNKNOWN             = "Unknown"
L.CAST                = "cast"
L.LOCKED              = "Frame locked."
L.UNLOCKED            = "Frame unlocked – drag the title bar."
L.TEST_ON             = "Test mode on. /kcomp test again to stop."
L.TEST_OFF            = "Test mode off."
L.STATS_HEAD          = "Interrupts this run:"
L.STATS_NONE          = "No interrupts recorded yet."
L.STATS_RESET         = "Statistics reset."
L.ROT_SET             = "Rotation set: %s"
L.ROT_CLEAR           = "Rotation cleared – next kicker is picked automatically."
L.SCALE_SET           = "Scale: %.2f"
L.POS_RESET           = "Position reset."
L.KEY_DONE            = "Key finished – interrupts:"
L.OPT_LOCK            = "Lock frame"
L.OPT_FEED            = "Show kick feed"
L.OPT_NOKICK          = "Hide players without an interrupt"
L.OPT_SOLO            = "Show when solo"
L.OPT_NEXT            = "Highlight next kicker"
L.OPT_SCALE           = "Scale"
L.OPT_TEST            = "Test mode"
L.OPT_RESETPOS        = "Reset position"
L.KICK_NOW            = "KICK!"
L.ALARM_ON            = "Kick alarm on."
L.ALARM_OFF           = "Kick alarm off."
L.OPT_CASTS           = "Show enemy casts"
L.OPT_ALARM           = "Show kick alarm"
L.OPT_ALARM_IMP       = "Only for important casts"
L.OPT_ALARM_SOUND     = "Play a sound"
L.OPT_H_ALARM         = "Kick alarm"
L.OPT_H_DISPLAY       = "Display"
L.OPT_SUB             = "Interrupt tracker for your group. Hover any option for details."
L.TIP_TEST            = "Shows fake group members, enemy casts and the kick alarm. Unlock the frame to drag the alarm."
L.TIP_LOCK            = "While unlocked, drag the tracker by its title bar. The alarm can be dragged in test mode."
L.TIP_FEED            = "Who interrupted what, below the bars. ~ means the kicker was estimated."
L.TIP_NEXT            = "Gold frame around the player who should kick next. Use /kcomp rotation Name1 Name2 for a fixed order."
L.TIP_CASTS           = "Enemy casts below the tracker. Red glow = important cast (Blizzard's own flag). Grey with a lock = can't be interrupted. Needs enemy nameplates."
L.TIP_ALARM           = "Big KICK! in the middle of the screen when your focus (else your target) casts something kickable and your kick is ready. With a fixed rotation only when it's your turn."
L.TIP_ALARM_IMP       = "Only for casts Blizzard marks as important (the ones that glow on the nameplates)."
L.OPT_LIST            = "Kick list"
L.TIP_LIST            = "The kick list for the dungeons of the current season. Arrows switch between dungeons. Also: /kcomp list"
L.OPT_LIST_AUTO       = "Show kick list in dungeons"
L.TIP_LIST_AUTO       = "Opens the kick list automatically when you enter a dungeon of the current season."
L.OPT_LIST_COMBAT     = "Hide kick list in combat"
L.OPT_H_COLORS        = "Cast colours"
L.OPT_COLORS_RESET    = "Default"
L.COLOR_important     = "Important"
L.COLOR_ready         = "Kick ready"
L.COLOR_notready      = "Kick on CD"
L.COLOR_locked        = "Not kickable"
L.COLOR_target        = "Targets you"
L.TIP_COLOR_important = "Casts Blizzard flags as important (lethal if not interrupted)."
L.TIP_COLOR_ready     = "Interruptible and your kick is ready."
L.TIP_COLOR_notready  = "Interruptible, but your kick is on cooldown."
L.TIP_COLOR_locked    = "Can't be interrupted. Stun or CC instead."
L.TIP_COLOR_target    = "Border: the cast is aimed at you."
L.LIST_TITLE          = "Kick list"
L.LIST_NODATA         = "No data for this season yet. Updates come with new KickCompass versions."
L.LIST_EMPTY          = "No entries for this dungeon yet."
L.LIST_FOOTER         = "Data: %s"
L.LIST_BLIZZ          = "Star: Blizzard flags this spell as important, so it glows red in the cast list automatically."
L.LIST_NOBLIZZ        = "Not flagged by Blizzard: in a key it does not glow automatically. Watch for the icon."
L.PRIO_1              = "Must kick"
L.PRIO_2              = "Should kick"
L.PRIO_3              = "Stop with stun / CC"
L.HELP = {
    "|cff33ccffKickCompass|r commands:",
    "/kcomp – open options",
    "/kcomp lock | unlock – lock / move the frame",
    "/kcomp test – toggle test mode",
    "/kcomp stats – interrupts this run",
    "/kcomp reset – reset statistics",
    "/kcomp scale 0.8 – set scale",
    "/kcomp rotation Name1 Name2 ... – fixed kick order (clear: /kcomp rotation clear)",
    "/kcomp resetpos – reset position",
    "/kcomp alarm – kick alarm on/off",
    "/kcomp list – dungeon kick list",
}
L.DEMO_DUNGEON        = "Example dungeon"
L.DEMO_MOB_1          = "Nightwarden"
L.DEMO_MOB_2          = "Void Caller"
L.DEMO_MOB_3          = "Thornweaver"
L.DEMO_NOTE_1         = "Example entry (test mode)"
L.DEMO_NOTE_3         = "Can't be kicked: stun it"
