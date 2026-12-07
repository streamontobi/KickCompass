-- esES / esMX
local ADDON, ns = ...
local loc = GetLocale()
if loc ~= "esES" and loc ~= "esMX" then return end
local L = ns.L

L.READY               = "Listo"
L.NO_KICK             = "sin interrupción"
L.MISSED              = "fallado"
L.UNKNOWN             = "Desconocido"
L.CAST                = "hechizo"
L.LOCKED              = "Marco bloqueado."
L.UNLOCKED            = "Marco desbloqueado – arrastra la barra de título."
L.TEST_ON             = "Modo de prueba activado. /kcomp test para salir."
L.TEST_OFF            = "Modo de prueba desactivado."
L.STATS_HEAD          = "Interrupciones en esta mazmorra:"
L.STATS_NONE          = "Aún no hay interrupciones registradas."
L.STATS_RESET         = "Estadísticas reiniciadas."
L.ROT_SET             = "Rotación fijada: %s"
L.ROT_CLEAR           = "Rotación borrada – el siguiente se elige automáticamente."
L.SCALE_SET           = "Escala: %.2f"
L.POS_RESET           = "Posición reiniciada."
L.KEY_DONE            = "Piedra terminada – interrupciones:"
L.OPT_LOCK            = "Bloquear marco"
L.OPT_FEED            = "Mostrar registro de interrupciones"
L.OPT_NOKICK          = "Ocultar jugadores sin interrupción"
L.OPT_SOLO            = "Mostrar en solitario"
L.OPT_NEXT            = "Resaltar al siguiente"
L.OPT_SCALE           = "Escala"
L.OPT_TEST            = "Modo de prueba"
L.OPT_RESETPOS        = "Reiniciar posición"
L.KICK_NOW            = "¡INTERRUMPE!"
L.ALARM_ON            = "Alerta de interrupción activada."
L.ALARM_OFF           = "Alerta de interrupción desactivada."
L.OPT_CASTS           = "Mostrar lanzamientos enemigos"
L.OPT_ALARM           = "Mostrar alerta de interrupción"
L.OPT_ALARM_IMP       = "Solo para hechizos importantes"
L.OPT_ALARM_SOUND     = "Reproducir sonido"
L.OPT_H_ALARM         = "Alerta de interrupción"
L.OPT_H_DISPLAY       = "Visualización"
L.OPT_SUB             = "Seguimiento de interrupciones de tu grupo. Pasa el ratón por una opción para ver detalles."
L.TIP_TEST            = "Muestra miembros de prueba, lanzamientos enemigos y la alerta. Desbloquea el marco para mover la alerta."
L.TIP_LOCK            = "Desbloqueado, arrastra el seguimiento por su barra de título. La alerta se mueve en modo de prueba."
L.TIP_FEED            = "Quién interrumpió qué, bajo las barras. ~ significa que el autor se ha estimado."
L.TIP_NEXT            = "Marco dorado alrededor del jugador que debe interrumpir a continuación. Orden fijo: /kcomp rotation Nombre1 Nombre2"
L.TIP_CASTS           = "Lanzamientos enemigos bajo el seguimiento. Brillo rojo = hechizo importante (marca de Blizzard). Gris con candado = no interrumpible. Las placas de nombre enemigas deben estar activadas."
L.TIP_ALARM           = "Un gran ¡INTERRUMPE! en el centro de la pantalla cuando tu foco (si no, tu objetivo) lanza algo interrumpible y tu interrupción está lista. Con rotación fija, solo cuando te toca."
L.TIP_ALARM_IMP       = "Solo para hechizos que Blizzard marca como importantes (los que brillan en las placas de nombre)."
L.OPT_LIST            = "Lista de interrupciones"
L.TIP_LIST            = "La lista de interrupciones de las mazmorras de la temporada. Las flechas cambian de mazmorra. También: /kcomp list"
L.OPT_LIST_AUTO       = "Mostrar la lista en mazmorras"
L.TIP_LIST_AUTO       = "Abre la lista automáticamente al entrar en una mazmorra de la temporada."
L.OPT_LIST_COMBAT     = "Ocultar la lista en combate"
L.OPT_H_COLORS        = "Colores de lanzamientos"
L.OPT_COLORS_RESET    = "Predeterminado"
L.COLOR_important     = "Importante"
L.COLOR_ready         = "Interrupción lista"
L.COLOR_notready      = "Interrupción en reutilización"
L.COLOR_locked        = "No interrumpible"
L.COLOR_target        = "Te apunta a ti"
L.TIP_COLOR_important = "Hechizos que Blizzard marca como importantes (letales si no se interrumpen)."
L.TIP_COLOR_ready     = "Interrumpible y tu interrupción está lista."
L.TIP_COLOR_notready  = "Interrumpible, pero tu interrupción está en reutilización."
L.TIP_COLOR_locked    = "No se puede interrumpir. Usa aturdimiento o control."
L.TIP_COLOR_target    = "Borde: el hechizo va dirigido a ti."
L.LIST_TITLE          = "Lista de interrupciones"
L.LIST_NODATA         = "Aún no hay datos para esta temporada. Llegan con las actualizaciones de KickCompass."
L.LIST_EMPTY          = "Aún no hay entradas para esta mazmorra."
L.LIST_FOOTER         = "Datos: %s"
L.LIST_BLIZZ          = "Estrella: Blizzard marca este hechizo como importante, brilla en rojo automáticamente."
L.LIST_NOBLIZZ        = "No marcado por Blizzard: en piedra no brilla automáticamente. Vigila el icono."
L.PRIO_1              = "Hay que interrumpir"
L.PRIO_2              = "Conviene interrumpir"
L.PRIO_3              = "Detener con aturdimiento / control"
L.HELP = {
    "|cff33ccffKickCompass|r comandos:",
    "/kcomp – abrir opciones",
    "/kcomp lock | unlock – bloquear / mover el marco",
    "/kcomp test – activar/desactivar el modo de prueba",
    "/kcomp stats – interrupciones en esta mazmorra",
    "/kcomp reset – reiniciar estadísticas",
    "/kcomp scale 0.8 – fijar la escala",
    "/kcomp rotation Nombre1 Nombre2 ... – orden fijo de interrupciones (borrar: /kcomp rotation clear)",
    "/kcomp resetpos – reiniciar la posición",
    "/kcomp alarm – alerta de interrupción sí/no",
    "/kcomp list – lista de interrupciones de la mazmorra",
}
L.DEMO_DUNGEON        = "Mazmorra de ejemplo"
L.DEMO_MOB_1          = "Guardián nocturno"
L.DEMO_MOB_2          = "Invocador del Vacío"
L.DEMO_MOB_3          = "Tejespinas"
L.DEMO_NOTE_1         = "Entrada de ejemplo (modo de prueba)"
L.DEMO_NOTE_3         = "No interrumpible: aturdir"
