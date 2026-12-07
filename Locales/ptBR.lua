-- ptBR
local ADDON, ns = ...
if GetLocale() ~= "ptBR" then return end
local L = ns.L

L.READY               = "Pronto"
L.NO_KICK             = "sem interrupção"
L.MISSED              = "errou"
L.UNKNOWN             = "Desconhecido"
L.CAST                = "feitiço"
L.LOCKED              = "Quadro travado."
L.UNLOCKED            = "Quadro destravado – arraste a barra de título."
L.TEST_ON             = "Modo de teste ativado. /kcomp test para sair."
L.TEST_OFF            = "Modo de teste desativado."
L.STATS_HEAD          = "Interrupções nesta masmorra:"
L.STATS_NONE          = "Nenhuma interrupção registrada ainda."
L.STATS_RESET         = "Estatísticas zeradas."
L.ROT_SET             = "Rotação definida: %s"
L.ROT_CLEAR           = "Rotação apagada – o próximo é escolhido automaticamente."
L.SCALE_SET           = "Escala: %.2f"
L.POS_RESET           = "Posição redefinida."
L.KEY_DONE            = "Chave concluída – interrupções:"
L.OPT_LOCK            = "Travar quadro"
L.OPT_FEED            = "Mostrar registro de interrupções"
L.OPT_NOKICK          = "Ocultar jogadores sem interrupção"
L.OPT_SOLO            = "Mostrar quando sozinho"
L.OPT_NEXT            = "Destacar o próximo"
L.OPT_SCALE           = "Escala"
L.OPT_TEST            = "Modo de teste"
L.OPT_RESETPOS        = "Redefinir posição"
L.KICK_NOW            = "INTERROMPA!"
L.ALARM_ON            = "Alerta de interrupção ativado."
L.ALARM_OFF           = "Alerta de interrupção desativado."
L.OPT_CASTS           = "Mostrar lançamentos inimigos"
L.OPT_ALARM           = "Mostrar alerta de interrupção"
L.OPT_ALARM_IMP       = "Só para feitiços importantes"
L.OPT_ALARM_SOUND     = "Tocar um som"
L.OPT_H_ALARM         = "Alerta de interrupção"
L.OPT_H_DISPLAY       = "Exibição"
L.OPT_SUB             = "Rastreador de interrupções do seu grupo. Passe o mouse numa opção para ver detalhes."
L.TIP_TEST            = "Mostra membros de teste, lançamentos inimigos e o alerta. Destrave o quadro para mover o alerta."
L.TIP_LOCK            = "Destravado, arraste o rastreador pela barra de título. O alerta é movido no modo de teste."
L.TIP_FEED            = "Quem interrompeu o quê, abaixo das barras. ~ significa que o autor foi estimado."
L.TIP_NEXT            = "Moldura dourada em volta de quem deve interromper em seguida. Ordem fixa: /kcomp rotation Nome1 Nome2"
L.TIP_CASTS           = "Lançamentos inimigos abaixo do rastreador. Brilho vermelho = feitiço importante (marcação da Blizzard). Cinza com cadeado = não pode ser interrompido. As placas de nome inimigas precisam estar ativas."
L.TIP_ALARM           = "Um grande INTERROMPA! no meio da tela quando seu foco (senão seu alvo) lança algo interrompível e sua interrupção está pronta. Com rotação fixa, só quando for sua vez."
L.TIP_ALARM_IMP       = "Só para feitiços que a Blizzard marca como importantes (os que brilham nas placas de nome)."
L.OPT_LIST            = "Lista de interrupções"
L.TIP_LIST            = "A lista de interrupções das masmorras da temporada. As setas trocam de masmorra. Também: /kcomp list"
L.OPT_LIST_AUTO       = "Mostrar a lista em masmorras"
L.TIP_LIST_AUTO       = "Abre a lista automaticamente ao entrar numa masmorra da temporada."
L.OPT_LIST_COMBAT     = "Ocultar a lista em combate"
L.OPT_H_COLORS        = "Cores dos lançamentos"
L.OPT_COLORS_RESET    = "Padrão"
L.COLOR_important     = "Importante"
L.COLOR_ready         = "Interrupção pronta"
L.COLOR_notready      = "Interrupção em recarga"
L.COLOR_locked        = "Não interrompível"
L.COLOR_target        = "Mira em você"
L.TIP_COLOR_important = "Feitiços que a Blizzard marca como importantes (letais se não forem interrompidos)."
L.TIP_COLOR_ready     = "Interrompível e sua interrupção está pronta."
L.TIP_COLOR_notready  = "Interrompível, mas sua interrupção está em recarga."
L.TIP_COLOR_locked    = "Não pode ser interrompido. Use atordoamento ou controle."
L.TIP_COLOR_target    = "Borda: o feitiço é dirigido a você."
L.LIST_TITLE          = "Lista de interrupções"
L.LIST_NODATA         = "Ainda não há dados para esta temporada. Eles chegam com as atualizações do KickCompass."
L.LIST_EMPTY          = "Ainda não há entradas para esta masmorra."
L.LIST_FOOTER         = "Dados: %s"
L.LIST_BLIZZ          = "Estrela: a Blizzard marca este feitiço como importante, ele brilha em vermelho automaticamente."
L.LIST_NOBLIZZ        = "Não marcado pela Blizzard: na chave ele não brilha automaticamente. Fique de olho no ícone."
L.PRIO_1              = "Precisa interromper"
L.PRIO_2              = "Deve interromper"
L.PRIO_3              = "Parar com atordoamento / controle"
L.HELP = {
    "|cff33ccffKickCompass|r comandos:",
    "/kcomp – abrir opções",
    "/kcomp lock | unlock – travar / mover o quadro",
    "/kcomp test – ligar/desligar o modo de teste",
    "/kcomp stats – interrupções nesta masmorra",
    "/kcomp reset – zerar estatísticas",
    "/kcomp scale 0.8 – definir a escala",
    "/kcomp rotation Nome1 Nome2 ... – ordem fixa de interrupções (apagar: /kcomp rotation clear)",
    "/kcomp resetpos – redefinir a posição",
    "/kcomp alarm – alerta de interrupção liga/desliga",
    "/kcomp list – lista de interrupções da masmorra",
}
L.DEMO_DUNGEON        = "Masmorra de exemplo"
L.DEMO_MOB_1          = "Guardião Noturno"
L.DEMO_MOB_2          = "Invocador do Caos"
L.DEMO_MOB_3          = "Tecelão de Espinhos"
L.DEMO_NOTE_1         = "Entrada de exemplo (modo de teste)"
L.DEMO_NOTE_3         = "Não interrompível: atordoar"
