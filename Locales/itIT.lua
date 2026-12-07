-- RaidSmart localization: Italiano.

local _, ns = ...
if GetLocale() ~= "itIT" then return end

local L = ns.L

L.LABEL_WEAPON = "ARMA"
L.LABEL_FLASK = "TONICO"
L.LABEL_ELIXIR = "ELISIR"
L.LABEL_FOOD = "CIBO"
L.LABEL_REPAIR = "RIPARA"
L.LABEL_BUFFS = "BENEFICI"
L.NAME_WEAPON = "Potenziamento dell'arma"
L.NAME_FLASK = "Tonico"
L.NAME_ELIXIR = "Elisir"
L.NAME_FOOD = "Well Fed"
L.NAME_REPAIR = "Integrità"
L.NAME_BUFFS = "Benefici d'incursione"
L.MISSING = "Mancante"
L.ACTIVE = "Attivo"
L.NO_WEAPON = "Nessuna arma equipaggiata"
L.NO_GROUP_BUFFS = "Il tuo gruppo non può darti alcun beneficio."
L.TOOLTIP_OPEN_OPTIONS = "Clic per aprire o chiudere le opzioni."
L.TOOLTIP_DRAG = "Trascina per spostare (sblocca nelle opzioni)."
L.MSG_LOCKED = "icone bloccate."
L.MSG_UNLOCKED = "icone sbloccate, trascinale per spostarle."
L.MSG_RESET = "posizione reimpostata."
L.MSG_BUFF_LIST = "i tuoi benefici attuali (nome - ID dell'incantesimo):"
L.MSG_HELP = "comandi: /raidsmart o /rs (opzioni), /raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "Opzioni di RaidSmart"
L.FOOTER = "Versione %s"
L.TAB_GENERAL = "Generale"
L.TAB_TRACKING = "Monitoraggio"
L.TAB_RAIDBUFFS = "Benefici"
L.OPT_LOCK = "Blocca la posizione delle icone"
L.OPT_LABELS = "Mostra i nomi sopra le icone"
L.OPT_MINIMAP = "Mostra il pulsante della minimappa"
L.OPT_SHOW_WHEN = "Mostra le icone:"
L.OPT_SHOW_ALWAYS = "Sempre"
L.OPT_SHOW_INSTANCE = "In spedizioni e incursioni"
L.OPT_SHOW_RAID = "Solo in incursione"
L.OPT_SHOW_DUNGEON = "Solo in spedizione"
L.OPT_ICON_SIZE = "Dimensione icone"
L.OPT_SPACING = "Spaziatura icone"
L.OPT_MOVE_MODE = "Spostamento icone:"
L.OPT_MOVE_GROUP = "Sposta in gruppo"
L.OPT_MOVE_INDEPENDENT = "Sposta ogni icona da sola"
L.OPT_ALIGN = "Allineamento del gruppo:"
L.OPT_ALIGN_LEFT = "Sinistra"
L.OPT_ALIGN_CENTER = "Centro"
L.OPT_ALIGN_RIGHT = "Destra"
L.OPT_RESET_POS = "Reimposta posizione"
L.OPT_CURRENT = "Attuale: %d"
L.OPT_TIP = "Mentre questa finestra è aperta, tutte le icone monitorate vengono mostrate per poterle posizionare. Sblocca le icone per trascinarle. In gruppo, la fila si chiude quando le icone sono nascoste; da sole, ogni icona resta dove la metti."
L.OPT_TRACK_WEAPON = "Monitora potenziamento dell'arma"
L.OPT_TRACK_FLASK = "Monitora tonico"
L.OPT_TRACK_ELIXIR = "Monitora elisir"
L.OPT_TRACK_FOOD = "Monitora Well Fed"
L.OPT_TRACK_REPAIR = "Monitora integrità"
L.OPT_LOW_TIME = "Mostra quando il tempo rimasto è sotto"
L.OPT_LOW_TIME_VALUE = "%d min"
L.OPT_LOW_TIME_OFF = "Solo se manca"
L.OPT_DURABILITY = "Mostra l'integrità pari o sotto"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "Usa l'integrità media (invece dell'oggetto più basso)"
L.OPT_CHECK_OFFHAND = "Controlla anche l'arma secondaria"
L.OPT_FLASK_COVERS_ELIXIR = "Un tonico conta anche come elisir"
L.OPT_TRACK_RAIDBUFFS = "Monitora i benefici d'incursione mancanti"
L.OPT_RAIDBUFFS_ALWAYS = "Mostra sempre l'icona dei benefici (anche se non manca nulla)"
L.OPT_RAIDBUFFS_LIST = "Benefici da controllare:"
L.OPT_RAIDBUFFS_HINT = "Un beneficio è previsto solo se nel tuo gruppo c'è qualcuno della classe che lo fornisce. Da solo, vengono elencati solo i benefici che conosci. Benedizioni del paladino: è prevista una benedizione per ogni paladino nel gruppo, fino alle benedizioni spuntate sopra. Passa il mouse sull'icona dei benefici per vedere cosa hai e cosa manca."

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "Mark of the Wild",
    [21849] = "Gift of the Wild",
    [19506] = "Trueshot Aura",
    [1459] = "Arcane Intellect",
    [23028] = "Arcane Brilliance",
    [19740] = "Blessing of Might",
    [25782] = "Greater Blessing of Might",
    [19742] = "Blessing of Wisdom",
    [25894] = "Greater Blessing of Wisdom",
    [20217] = "Blessing of Kings",
    [25898] = "Greater Blessing of Kings",
    [1243] = "Power Word: Fortitude",
    [21562] = "Prayer of Fortitude",
    [6673] = "Battle Shout",
    [19705] = "Well Fed",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "Flask" }
L.MATCH_ELIXIR = { "Elixir" }
