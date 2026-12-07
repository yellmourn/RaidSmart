-- RaidSmart localization: Español (España).

local _, ns = ...
if GetLocale() ~= "esES" then return end

local L = ns.L

L.LABEL_WEAPON = "ARMA"
L.LABEL_FLASK = "FRASCO"
L.LABEL_ELIXIR = "ELIXIR"
L.LABEL_FOOD = "COMIDA"
L.LABEL_REPAIR = "REPARAR"
L.LABEL_BUFFS = "BENEFICIOS"
L.NAME_WEAPON = "Mejora de arma"
L.NAME_FLASK = "Frasco"
L.NAME_ELIXIR = "Elixir"
L.NAME_FOOD = "Bien alimentado"
L.NAME_REPAIR = "Durabilidad"
L.NAME_BUFFS = "Beneficios de banda"
L.MISSING = "Falta"
L.ACTIVE = "Activo"
L.NO_WEAPON = "Ningún arma equipada"
L.NO_GROUP_BUFFS = "Tu grupo no puede darte ningún beneficio."
L.TOOLTIP_OPEN_OPTIONS = "Haz clic para abrir o cerrar las opciones."
L.TOOLTIP_DRAG = "Arrastra para mover (desbloquea en las opciones)."
L.MSG_LOCKED = "iconos bloqueados."
L.MSG_UNLOCKED = "iconos desbloqueados, arrástralos para moverlos."
L.MSG_RESET = "posición restablecida."
L.MSG_BUFF_LIST = "tus beneficios actuales (nombre - ID de hechizo):"
L.MSG_HELP = "comandos: /raidsmart o /rs (opciones), /raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "Opciones de RaidSmart"
L.FOOTER = "Versión %s"
L.TAB_GENERAL = "General"
L.TAB_TRACKING = "Seguimiento"
L.TAB_RAIDBUFFS = "Beneficios"
L.OPT_LOCK = "Bloquear la posición de los iconos"
L.OPT_LABELS = "Mostrar nombres encima de los iconos"
L.OPT_MINIMAP = "Mostrar botón del minimapa"
L.OPT_SHOW_WHEN = "Mostrar iconos:"
L.OPT_SHOW_ALWAYS = "Siempre"
L.OPT_SHOW_INSTANCE = "En mazmorras y bandas"
L.OPT_SHOW_RAID = "Solo en bandas"
L.OPT_SHOW_DUNGEON = "Solo en mazmorras"
L.OPT_ICON_SIZE = "Tamaño de los iconos"
L.OPT_SPACING = "Separación de los iconos"
L.OPT_MOVE_MODE = "Movimiento de los iconos:"
L.OPT_MOVE_GROUP = "Mover en grupo"
L.OPT_MOVE_INDEPENDENT = "Mover cada icono por separado"
L.OPT_ALIGN = "Alineación del grupo:"
L.OPT_ALIGN_LEFT = "Izquierda"
L.OPT_ALIGN_CENTER = "Centro"
L.OPT_ALIGN_RIGHT = "Derecha"
L.OPT_RESET_POS = "Restablecer posición"
L.OPT_CURRENT = "Actual: %d"
L.OPT_TIP = "Mientras esta ventana está abierta se muestran todos los iconos seguidos para que puedas colocarlos. Desbloquea los iconos para arrastrarlos. En grupo, la fila se cierra cuando se ocultan iconos; por separado, cada icono se queda donde lo pongas."
L.OPT_TRACK_WEAPON = "Seguir mejora de arma"
L.OPT_TRACK_FLASK = "Seguir frasco"
L.OPT_TRACK_ELIXIR = "Seguir elixir"
L.OPT_TRACK_FOOD = "Seguir Bien alimentado"
L.OPT_TRACK_REPAIR = "Seguir durabilidad"
L.OPT_LOW_TIME = "Mostrar cuando quede menos de"
L.OPT_LOW_TIME_VALUE = "%d min"
L.OPT_LOW_TIME_OFF = "Solo cuando falte"
L.OPT_DURABILITY = "Mostrar durabilidad igual o inferior a"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "Usar durabilidad media (en vez del objeto más bajo)"
L.OPT_CHECK_OFFHAND = "Comprobar también el arma de la mano izquierda"
L.OPT_FLASK_COVERS_ELIXIR = "Un frasco también cuenta como elixir"
L.OPT_TRACK_RAIDBUFFS = "Seguir beneficios de banda que falten"
L.OPT_RAIDBUFFS_ALWAYS = "Mostrar siempre el icono de beneficios (aunque no falte nada)"
L.OPT_RAIDBUFFS_LIST = "Beneficios a comprobar:"
L.OPT_RAIDBUFFS_HINT = "Solo se espera un beneficio si alguien de la clase que lo da está en tu grupo. En solitario solo aparecen los beneficios que conoces. Bendiciones de paladín: se espera una bendición por cada paladín del grupo, hasta las bendiciones marcadas arriba. Pasa el ratón por el icono de beneficios para ver lo que tienes y lo que falta."

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "Marca de lo salvaje",
    [21849] = "Regalo de lo salvaje",
    [19506] = "Aura de disparo certero",
    [1459] = "Intelecto Arcano",
    [23028] = "Resplandor Arcano",
    [19740] = "Bendición del poderío",
    [25782] = "Bendición superior de poderío",
    [19742] = "Bendición de Sabiduría",
    [25894] = "Bendición superior de sabiduría",
    [20217] = "Bendición de los Reyes",
    [25898] = "Bendición superior de reyes",
    [1243] = "Palabra de poder: entereza",
    [21562] = "Rezo de entereza",
    [6673] = "Grito de guerra",
    [19705] = "Bien alimentado",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "Frasco" }
L.MATCH_ELIXIR = { "Elixir" }
