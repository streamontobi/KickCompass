-- itIT
local ADDON, ns = ...
if GetLocale() ~= "itIT" then return end
local L = ns.L

L.READY               = "Pronto"
L.NO_KICK             = "nessuna interruzione"
L.MISSED              = "mancato"
L.UNKNOWN             = "Sconosciuto"
L.CAST                = "incantesimo"
L.LOCKED              = "Riquadro bloccato."
L.UNLOCKED            = "Riquadro sbloccato – trascina la barra del titolo."
L.TEST_ON             = "Modalità test attiva. /kcomp test per uscire."
L.TEST_OFF            = "Modalità test disattivata."
L.STATS_HEAD          = "Interruzioni in questa spedizione:"
L.STATS_NONE          = "Nessuna interruzione registrata."
L.STATS_RESET         = "Statistiche azzerate."
L.ROT_SET             = "Rotazione impostata: %s"
L.ROT_CLEAR           = "Rotazione cancellata – il prossimo viene scelto automaticamente."
L.SCALE_SET           = "Scala: %.2f"
L.POS_RESET           = "Posizione ripristinata."
L.KEY_DONE            = "Chiave completata – interruzioni:"
L.OPT_LOCK            = "Blocca riquadro"
L.OPT_FEED            = "Mostra registro interruzioni"
L.OPT_NOKICK          = "Nascondi giocatori senza interruzione"
L.OPT_SOLO            = "Mostra anche da solo"
L.OPT_NEXT            = "Evidenzia il prossimo"
L.OPT_SCALE           = "Scala"
L.OPT_TEST            = "Modalità test"
L.OPT_RESETPOS        = "Ripristina posizione"
L.KICK_NOW            = "INTERROMPI!"
L.ALARM_ON            = "Avviso di interruzione attivo."
L.ALARM_OFF           = "Avviso di interruzione disattivato."
L.OPT_CASTS           = "Mostra lanci nemici"
L.OPT_ALARM           = "Mostra avviso di interruzione"
L.OPT_ALARM_IMP       = "Solo per incantesimi importanti"
L.OPT_ALARM_SOUND     = "Riproduci un suono"
L.OPT_H_ALARM         = "Avviso di interruzione"
L.OPT_H_DISPLAY       = "Visualizzazione"
L.OPT_SUB             = "Tracciamento delle interruzioni del gruppo. Passa il mouse su un'opzione per i dettagli."
L.TIP_TEST            = "Mostra membri di prova, lanci nemici e l'avviso. Sblocca il riquadro per spostare l'avviso."
L.TIP_LOCK            = "Da sbloccato, trascina il tracciamento dalla barra del titolo. L'avviso si sposta in modalità test."
L.TIP_FEED            = "Chi ha interrotto cosa, sotto le barre. ~ significa che l'autore è stato stimato."
L.TIP_NEXT            = "Bordo dorato attorno al giocatore che deve interrompere dopo. Ordine fisso: /kcomp rotation Nome1 Nome2"
L.TIP_CASTS           = "Lanci nemici sotto il tracciamento. Bagliore rosso = incantesimo importante (segnalato da Blizzard). Grigio con lucchetto = non interrompibile. Servono le barre dei nomi nemiche."
L.TIP_ALARM           = "Grande INTERROMPI! al centro dello schermo quando il tuo focus (altrimenti il bersaglio) lancia qualcosa di interrompibile e la tua interruzione è pronta. Con rotazione fissa, solo quando tocca a te."
L.TIP_ALARM_IMP       = "Solo per incantesimi che Blizzard segnala come importanti (quelli che brillano sulle barre dei nomi)."
L.OPT_LIST            = "Lista interruzioni"
L.TIP_LIST            = "La lista interruzioni per le spedizioni della stagione. Le frecce cambiano spedizione. Anche: /kcomp list"
L.OPT_LIST_AUTO       = "Mostra la lista nelle spedizioni"
L.TIP_LIST_AUTO       = "Apre la lista automaticamente quando entri in una spedizione della stagione."
L.OPT_LIST_COMBAT     = "Nascondi la lista in combattimento"
L.OPT_H_COLORS        = "Colori dei lanci"
L.OPT_COLORS_RESET    = "Predefinito"
L.COLOR_important     = "Importante"
L.COLOR_ready         = "Interruzione pronta"
L.COLOR_notready      = "Interruzione in ricarica"
L.COLOR_locked        = "Non interrompibile"
L.COLOR_target        = "Mira a te"
L.TIP_COLOR_important = "Incantesimi che Blizzard segnala come importanti (letali se non interrotti)."
L.TIP_COLOR_ready     = "Interrompibile e la tua interruzione è pronta."
L.TIP_COLOR_notready  = "Interrompibile, ma la tua interruzione è in ricarica."
L.TIP_COLOR_locked    = "Non può essere interrotto. Usa stordimento o controllo."
L.TIP_COLOR_target    = "Bordo: l'incantesimo è diretto a te."
L.LIST_TITLE          = "Lista interruzioni"
L.LIST_NODATA         = "Ancora nessun dato per questa stagione. Arrivano con gli aggiornamenti di KickCompass."
L.LIST_EMPTY          = "Ancora nessuna voce per questa spedizione."
L.LIST_FOOTER         = "Dati: %s"
L.LIST_BLIZZ          = "Stella: Blizzard segnala questo incantesimo come importante, brilla in rosso automaticamente."
L.LIST_NOBLIZZ        = "Non segnalato da Blizzard: in chiave non brilla automaticamente. Tieni d'occhio l'icona."
L.PRIO_1              = "Da interrompere sempre"
L.PRIO_2              = "Da interrompere se possibile"
L.PRIO_3              = "Fermare con stordimento / controllo"
L.HELP = {
    "|cff33ccffKickCompass|r comandi:",
    "/kcomp – apri le opzioni",
    "/kcomp lock | unlock – blocca / sposta il riquadro",
    "/kcomp test – attiva/disattiva la modalità test",
    "/kcomp stats – interruzioni in questa spedizione",
    "/kcomp reset – azzera le statistiche",
    "/kcomp scale 0.8 – imposta la scala",
    "/kcomp rotation Nome1 Nome2 ... – ordine fisso delle interruzioni (cancella: /kcomp rotation clear)",
    "/kcomp resetpos – ripristina la posizione",
    "/kcomp alarm – avviso di interruzione sì/no",
    "/kcomp list – lista interruzioni della spedizione",
}
L.DEMO_DUNGEON        = "Spedizione di esempio"
L.DEMO_MOB_1          = "Guardiano notturno"
L.DEMO_MOB_2          = "Evocatore del Vuoto"
L.DEMO_MOB_3          = "Tessirovi"
L.DEMO_NOTE_1         = "Voce di esempio (modalità test)"
L.DEMO_NOTE_3         = "Non interrompibile: stordire"
