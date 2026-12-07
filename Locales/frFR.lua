-- frFR
local ADDON, ns = ...
if GetLocale() ~= "frFR" then return end
local L = ns.L

L.READY               = "Prêt"
L.NO_KICK             = "pas d'interruption"
L.MISSED              = "raté"
L.UNKNOWN             = "Inconnu"
L.CAST                = "sort"
L.LOCKED              = "Cadre verrouillé."
L.UNLOCKED            = "Cadre déverrouillé – faites glisser la barre de titre."
L.TEST_ON             = "Mode test activé. /kcomp test pour l'arrêter."
L.TEST_OFF            = "Mode test désactivé."
L.STATS_HEAD          = "Interruptions de ce donjon :"
L.STATS_NONE          = "Aucune interruption enregistrée."
L.STATS_RESET         = "Statistiques réinitialisées."
L.ROT_SET             = "Rotation définie : %s"
L.ROT_CLEAR           = "Rotation supprimée – le prochain joueur est choisi automatiquement."
L.SCALE_SET           = "Échelle : %.2f"
L.POS_RESET           = "Position réinitialisée."
L.KEY_DONE            = "Clé terminée – interruptions :"
L.OPT_LOCK            = "Verrouiller le cadre"
L.OPT_FEED            = "Afficher le journal des interruptions"
L.OPT_NOKICK          = "Masquer les joueurs sans interruption"
L.OPT_SOLO            = "Afficher en solo"
L.OPT_NEXT            = "Mettre en avant le prochain"
L.OPT_SCALE           = "Échelle"
L.OPT_TEST            = "Mode test"
L.OPT_RESETPOS        = "Réinitialiser la position"
L.KICK_NOW            = "INTERROMPS !"
L.ALARM_ON            = "Alerte d'interruption activée."
L.ALARM_OFF           = "Alerte d'interruption désactivée."
L.OPT_CASTS           = "Afficher les incantations ennemies"
L.OPT_ALARM           = "Afficher l'alerte d'interruption"
L.OPT_ALARM_IMP       = "Seulement pour les sorts importants"
L.OPT_ALARM_SOUND     = "Jouer un son"
L.OPT_H_ALARM         = "Alerte d'interruption"
L.OPT_H_DISPLAY       = "Affichage"
L.OPT_SUB             = "Suivi des interruptions de votre groupe. Survolez une option pour les détails."
L.TIP_TEST            = "Affiche des membres fictifs, des incantations ennemies et l'alerte. Déverrouillez le cadre pour déplacer l'alerte."
L.TIP_LOCK            = "Déverrouillé, faites glisser le suivi par sa barre de titre. L'alerte se déplace en mode test."
L.TIP_FEED            = "Qui a interrompu quoi, sous les barres. ~ signifie que l'auteur a été estimé."
L.TIP_NEXT            = "Cadre doré autour du joueur qui doit interrompre ensuite. Ordre fixe : /kcomp rotation Nom1 Nom2"
L.TIP_CASTS           = "Incantations ennemies sous le suivi. Lueur rouge = sort important (marqueur de Blizzard). Gris avec cadenas = ininterruptible. Les barres de vie ennemies doivent être activées."
L.TIP_ALARM           = "Grand INTERROMPS ! au centre de l'écran quand votre focalisation (sinon votre cible) lance un sort interruptible et que votre interruption est prête. Avec une rotation fixe, seulement quand c'est votre tour."
L.TIP_ALARM_IMP       = "Seulement pour les sorts que Blizzard marque comme importants (ceux qui brillent sur les barres de vie)."
L.OPT_LIST            = "Liste des interruptions"
L.TIP_LIST            = "La liste des interruptions pour les donjons de la saison. Les flèches changent de donjon. Aussi : /kcomp list"
L.OPT_LIST_AUTO       = "Afficher la liste en donjon"
L.TIP_LIST_AUTO       = "Ouvre la liste automatiquement quand vous entrez dans un donjon de la saison."
L.OPT_LIST_COMBAT     = "Masquer la liste en combat"
L.OPT_H_COLORS        = "Couleurs des incantations"
L.OPT_COLORS_RESET    = "Défaut"
L.COLOR_important     = "Important"
L.COLOR_ready         = "Interruption prête"
L.COLOR_notready      = "Interruption en recharge"
L.COLOR_locked        = "Ininterruptible"
L.COLOR_target        = "Vous cible"
L.TIP_COLOR_important = "Sorts que Blizzard marque comme importants (mortels s'ils ne sont pas interrompus)."
L.TIP_COLOR_ready     = "Interruptible et votre interruption est prête."
L.TIP_COLOR_notready  = "Interruptible, mais votre interruption est en recharge."
L.TIP_COLOR_locked    = "Ne peut pas être interrompu. Étourdissez ou contrôlez à la place."
L.TIP_COLOR_target    = "Bordure : le sort vous vise."
L.LIST_TITLE          = "Liste des interruptions"
L.LIST_NODATA         = "Pas encore de données pour cette saison. Elles arrivent avec les mises à jour de KickCompass."
L.LIST_EMPTY          = "Aucune entrée pour ce donjon."
L.LIST_FOOTER         = "Données : %s"
L.LIST_BLIZZ          = "Étoile : Blizzard marque ce sort comme important, il brille en rouge automatiquement."
L.LIST_NOBLIZZ        = "Non marqué par Blizzard : en clé, il ne brille pas automatiquement. Surveillez l'icône."
L.PRIO_1              = "À interrompre absolument"
L.PRIO_2              = "À interrompre si possible"
L.PRIO_3              = "Arrêter avec étourdissement / contrôle"
L.HELP = {
    "|cff33ccffKickCompass|r commandes :",
    "/kcomp – ouvrir les options",
    "/kcomp lock | unlock – verrouiller / déplacer le cadre",
    "/kcomp test – activer/désactiver le mode test",
    "/kcomp stats – interruptions de ce donjon",
    "/kcomp reset – réinitialiser les statistiques",
    "/kcomp scale 0.8 – définir l'échelle",
    "/kcomp rotation Nom1 Nom2 ... – ordre d'interruption fixe (supprimer : /kcomp rotation clear)",
    "/kcomp resetpos – réinitialiser la position",
    "/kcomp alarm – alerte d'interruption on/off",
    "/kcomp list – liste des interruptions du donjon",
}
L.DEMO_DUNGEON        = "Donjon d'exemple"
L.DEMO_MOB_1          = "Gardien nocturne"
L.DEMO_MOB_2          = "Invocateur du Vide"
L.DEMO_MOB_3          = "Tisse-ronces"
L.DEMO_NOTE_1         = "Entrée d'exemple (mode test)"
L.DEMO_NOTE_3         = "Ininterruptible : étourdir"
