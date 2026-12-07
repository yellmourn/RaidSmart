-- RaidSmart localization: Français.

local _, ns = ...
if GetLocale() ~= "frFR" then return end

local L = ns.L

L.LABEL_WEAPON = "ARME"
L.LABEL_FLASK = "FLACON"
L.LABEL_ELIXIR = "ÉLIXIR"
L.LABEL_FOOD = "NOURRITURE"
L.LABEL_REPAIR = "RÉPARER"
L.LABEL_BUFFS = "AMÉLIOS"
L.NAME_WEAPON = "Amélioration d'arme"
L.NAME_FLASK = "Flacon"
L.NAME_ELIXIR = "Élixir"
L.NAME_FOOD = "Bien nourri"
L.NAME_REPAIR = "Durabilité"
L.NAME_BUFFS = "Améliorations de raid"
L.MISSING = "Manquant"
L.ACTIVE = "Actif"
L.NO_WEAPON = "Aucune arme équipée"
L.NO_GROUP_BUFFS = "Votre groupe ne peut vous donner aucune amélioration."
L.TOOLTIP_OPEN_OPTIONS = "Cliquez pour ouvrir ou fermer les options."
L.TOOLTIP_DRAG = "Faites glisser pour déplacer (déverrouillez dans les options)."
L.MSG_LOCKED = "icônes verrouillées."
L.MSG_UNLOCKED = "icônes déverrouillées, faites-les glisser pour les déplacer."
L.MSG_RESET = "position réinitialisée."
L.MSG_BUFF_LIST = "vos améliorations actuelles (nom - ID du sort) :"
L.MSG_HELP = "commandes : /raidsmart ou /rs (options), /raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "Options de RaidSmart"
L.FOOTER = "Version %s"
L.TAB_GENERAL = "Général"
L.TAB_TRACKING = "Suivi"
L.TAB_RAIDBUFFS = "Améliorations"
L.OPT_LOCK = "Verrouiller la position des icônes"
L.OPT_LABELS = "Afficher les noms au-dessus des icônes"
L.OPT_MINIMAP = "Afficher le bouton de la minicarte"
L.OPT_SHOW_WHEN = "Afficher les icônes :"
L.OPT_SHOW_ALWAYS = "Tout le temps"
L.OPT_SHOW_INSTANCE = "En donjon et en raid"
L.OPT_SHOW_RAID = "En raid uniquement"
L.OPT_SHOW_DUNGEON = "En donjon uniquement"
L.OPT_ICON_SIZE = "Taille des icônes"
L.OPT_SPACING = "Espacement des icônes"
L.OPT_MOVE_MODE = "Déplacement des icônes :"
L.OPT_MOVE_GROUP = "Toutes ensemble"
L.OPT_MOVE_INDEPENDENT = "Chaque icône séparément"
L.OPT_ALIGN = "Alignement du groupe :"
L.OPT_ALIGN_LEFT = "Gauche"
L.OPT_ALIGN_CENTER = "Centre"
L.OPT_ALIGN_RIGHT = "Droite"
L.OPT_RESET_POS = "Réinitialiser la position"
L.OPT_CURRENT = "Actuel : %d"
L.OPT_TIP = "Tant que cette fenêtre est ouverte, toutes les icônes suivies sont affichées pour que vous puissiez les placer. Déverrouillez les icônes pour les faire glisser. Ensemble, la rangée se resserre quand des icônes sont masquées ; séparément, chaque icône reste où vous l'avez mise."
L.OPT_TRACK_WEAPON = "Suivre l'amélioration d'arme"
L.OPT_TRACK_FLASK = "Suivre le flacon"
L.OPT_TRACK_ELIXIR = "Suivre l'élixir"
L.OPT_TRACK_FOOD = "Suivre Bien nourri"
L.OPT_TRACK_REPAIR = "Suivre la durabilité"
L.OPT_LOW_TIME = "Afficher quand le temps restant est sous"
L.OPT_LOW_TIME_VALUE = "%d min"
L.OPT_LOW_TIME_OFF = "Seulement si absent"
L.OPT_DURABILITY = "Afficher la durabilité à ou sous"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "Utiliser la durabilité moyenne (au lieu de l'objet le plus bas)"
L.OPT_CHECK_OFFHAND = "Vérifier aussi l'arme en main gauche"
L.OPT_FLASK_COVERS_ELIXIR = "Un flacon compte aussi comme un élixir"
L.OPT_TRACK_RAIDBUFFS = "Suivre les améliorations de raid manquantes"
L.OPT_RAIDBUFFS_ALWAYS = "Toujours afficher l'icône Améliorations (même si rien ne manque)"
L.OPT_RAIDBUFFS_LIST = "Améliorations à vérifier :"
L.OPT_RAIDBUFFS_HINT = "Une amélioration n'est attendue que si quelqu'un de la classe qui la donne est dans votre groupe. En solo, seules les améliorations que vous connaissez sont listées. Bénédictions de paladin : une bénédiction est attendue par paladin du groupe, jusqu'aux bénédictions cochées ci-dessus. Survolez l'icône Améliorations pour voir ce que vous avez et ce qui manque."

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "Marque du fauve",
    [21849] = "Don du fauve",
    [19506] = "Aura de précision",
    [1459] = "Intelligence des arcanes",
    [23028] = "Illumination des arcanes",
    [19740] = "Bénédiction de puissance",
    [25782] = "Bénédiction de puissance supérieure",
    [19742] = "Bénédiction de sagesse",
    [25894] = "Bénédiction de sagesse supérieure",
    [20217] = "Bénédiction des rois",
    [25898] = "Bénédiction des rois supérieure",
    [1243] = "Mot de pouvoir : Robustesse",
    [21562] = "Prière de robustesse",
    [6673] = "Cri de guerre",
    [19705] = "Bien nourri",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "Flacon" }
L.MATCH_ELIXIR = { "Elixir", "Élixir", "élixir" }
