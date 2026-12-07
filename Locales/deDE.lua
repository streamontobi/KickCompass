-- deDE
local ADDON, ns = ...
if GetLocale() ~= "deDE" then return end
local L = ns.L

L.READY               = "Bereit"
L.NO_KICK             = "kein Kick"
L.MISSED              = "verfehlt"
L.UNKNOWN             = "Unbekannt"
L.CAST                = "Zauber"
L.LOCKED              = "Fenster gesperrt."
L.UNLOCKED            = "Fenster entsperrt – an der Titelleiste ziehen."
L.TEST_ON             = "Testmodus an. Nochmal /kcomp test zum Beenden."
L.TEST_OFF            = "Testmodus aus."
L.STATS_HEAD          = "Kicks in diesem Run:"
L.STATS_NONE          = "Noch keine Kicks erfasst."
L.STATS_RESET         = "Statistik zurückgesetzt."
L.ROT_SET             = "Rotation gesetzt: %s"
L.ROT_CLEAR           = "Rotation gelöscht – nächster Kicker wird automatisch gewählt."
L.SCALE_SET           = "Skalierung: %.2f"
L.POS_RESET           = "Position zurückgesetzt."
L.KEY_DONE            = "Key beendet – Kicks:"
L.OPT_LOCK            = "Fenster sperren"
L.OPT_FEED            = "Kick-Feed anzeigen"
L.OPT_NOKICK          = "Spieler ohne Kick ausblenden"
L.OPT_SOLO            = "Auch solo anzeigen"
L.OPT_NEXT            = "Nächsten Kicker hervorheben"
L.OPT_SCALE           = "Skalierung"
L.OPT_TEST            = "Testmodus"
L.OPT_RESETPOS        = "Position zurücksetzen"
L.KICK_NOW            = "KICK!"
L.ALARM_ON            = "Kick-Alarm an."
L.ALARM_OFF           = "Kick-Alarm aus."
L.OPT_CASTS           = "Gegner-Casts anzeigen"
L.OPT_ALARM           = "Kick-Alarm anzeigen"
L.OPT_ALARM_IMP       = "Nur bei wichtigen Casts"
L.OPT_ALARM_SOUND     = "Ton abspielen"
L.OPT_H_ALARM         = "Kick-Alarm"
L.OPT_H_DISPLAY       = "Anzeige"
L.OPT_SUB             = "Kick-Tracker für deine Gruppe. Maus über eine Option zeigt Details."
L.TIP_TEST            = "Zeigt Beispiel-Mitspieler, Gegner-Casts und den Kick-Alarm. Fenster entsperren, um den Alarm zu verschieben."
L.TIP_LOCK            = "Entsperrt kannst du den Tracker an der Titelleiste verschieben. Den Alarm verschiebst du im Testmodus."
L.TIP_FEED            = "Wer was unterbrochen hat, unter den Balken. ~ heißt: Kicker wurde geschätzt."
L.TIP_NEXT            = "Goldener Rahmen um den Spieler, der als Nächstes kicken sollte. Feste Reihenfolge: /kcomp rotation Name1 Name2"
L.TIP_CASTS           = "Gegner-Casts unter dem Tracker. Rotes Leuchten = wichtiger Cast (Blizzards eigene Markierung). Grau mit Schloss = nicht unterbrechbar. Gegner-Namensplaketten müssen an sein."
L.TIP_ALARM           = "Großes KICK! in der Bildschirmmitte, wenn dein Fokus (sonst dein Ziel) etwas Kickbares castet und dein Kick bereit ist. Mit fester Rotation nur, wenn du dran bist."
L.TIP_ALARM_IMP       = "Nur bei Casts, die Blizzard als wichtig markiert (die auf den Namensplaketten leuchten)."
L.OPT_LIST            = "Kick-Liste"
L.TIP_LIST            = "Die Kick-Liste für die Dungeons der aktuellen Season. Mit den Pfeilen wechselst du den Dungeon. Auch: /kcomp list"
L.OPT_LIST_AUTO       = "Kick-Liste in Dungeons zeigen"
L.TIP_LIST_AUTO       = "Öffnet die Kick-Liste automatisch, wenn du einen Dungeon der aktuellen Season betrittst."
L.OPT_LIST_COMBAT     = "Kick-Liste im Kampf ausblenden"
L.OPT_H_COLORS        = "Cast-Farben"
L.OPT_COLORS_RESET    = "Standard"
L.COLOR_important     = "Wichtig"
L.COLOR_ready         = "Kick bereit"
L.COLOR_notready      = "Kick auf CD"
L.COLOR_locked        = "Nicht kickbar"
L.COLOR_target        = "Zielt auf dich"
L.TIP_COLOR_important = "Casts, die Blizzard als wichtig markiert (tödlich, wenn nicht unterbrochen)."
L.TIP_COLOR_ready     = "Unterbrechbar und dein Kick ist bereit."
L.TIP_COLOR_notready  = "Unterbrechbar, aber dein Kick ist auf Cooldown."
L.TIP_COLOR_locked    = "Nicht unterbrechbar. Stattdessen stunnen oder CC."
L.TIP_COLOR_target    = "Rahmen: der Cast geht auf dich."
L.LIST_TITLE          = "Kick-Liste"
L.LIST_NODATA         = "Noch keine Daten für diese Season. Updates kommen mit neuen KickCompass-Versionen."
L.LIST_EMPTY          = "Für diesen Dungeon gibt es noch keine Einträge."
L.LIST_FOOTER         = "Daten: %s"
L.LIST_BLIZZ          = "Stern: Blizzard markiert diesen Zauber als wichtig, er leuchtet in der Cast-Liste automatisch rot."
L.LIST_NOBLIZZ        = "Nicht von Blizzard markiert: im Key leuchtet er nicht automatisch. Aufs Icon achten."
L.PRIO_1              = "Muss gekickt werden"
L.PRIO_2              = "Sollte gekickt werden"
L.PRIO_3              = "Mit Stun / CC stoppen"
L.HELP = {
    "|cff33ccffKickCompass|r Befehle:",
    "/kcomp – Optionen öffnen",
    "/kcomp lock | unlock – Fenster sperren / verschieben",
    "/kcomp test – Testmodus an/aus",
    "/kcomp stats – Kicks in diesem Run",
    "/kcomp reset – Statistik zurücksetzen",
    "/kcomp scale 0.8 – Skalierung setzen",
    "/kcomp rotation Name1 Name2 ... – feste Kick-Reihenfolge (löschen: /kcomp rotation clear)",
    "/kcomp resetpos – Position zurücksetzen",
    "/kcomp alarm – Kick-Alarm an/aus",
    "/kcomp list – Kick-Liste des Dungeons",
}
L.DEMO_DUNGEON        = "Beispiel-Dungeon"
L.DEMO_MOB_1          = "Nachtwächter"
L.DEMO_MOB_2          = "Leerenrufer"
L.DEMO_MOB_3          = "Dornenwirker"
L.DEMO_NOTE_1         = "Beispieleintrag (Testmodus)"
L.DEMO_NOTE_3         = "Nicht kickbar: stunnen"
