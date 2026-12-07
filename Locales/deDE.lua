-- RaidSmart localization: Deutsch.

local _, ns = ...
if GetLocale() ~= "deDE" then return end

local L = ns.L

L.LABEL_WEAPON = "WAFFE"
L.LABEL_FLASK = "FLÄSCHCHEN"
L.LABEL_ELIXIR = "ELIXIER"
L.LABEL_FOOD = "ESSEN"
L.LABEL_REPAIR = "REPARATUR"
L.LABEL_BUFFS = "BUFFS"
L.NAME_WEAPON = "Waffenverbesserung"
L.NAME_FLASK = "Fläschchen"
L.NAME_ELIXIR = "Elixier"
L.NAME_FOOD = "Satt"
L.NAME_REPAIR = "Haltbarkeit"
L.NAME_BUFFS = "Schlachtzugsbuffs"
L.MISSING = "Fehlt"
L.ACTIVE = "Aktiv"
L.NO_WEAPON = "Keine Waffe angelegt"
L.NO_GROUP_BUFFS = "Deine Gruppe kann dir keine Buffs geben."
L.TOOLTIP_OPEN_OPTIONS = "Klicken, um die Optionen zu öffnen oder zu schließen."
L.TOOLTIP_DRAG = "Ziehen zum Verschieben (in den Optionen entsperren)."
L.MSG_LOCKED = "Symbole gesperrt."
L.MSG_UNLOCKED = "Symbole entsperrt, zum Verschieben ziehen."
L.MSG_RESET = "Position zurückgesetzt."
L.MSG_BUFF_LIST = "deine aktuellen Buffs (Name - Zauber-ID):"
L.MSG_HELP = "Befehle: /raidsmart oder /rs (Optionen), /raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "RaidSmart-Optionen"
L.FOOTER = "Version %s"
L.TAB_GENERAL = "Allgemein"
L.TAB_TRACKING = "Überwachung"
L.TAB_RAIDBUFFS = "Schlachtzugsbuffs"
L.OPT_LOCK = "Symbolposition sperren"
L.OPT_LABELS = "Beschriftung über den Symbolen"
L.OPT_MINIMAP = "Minikartenknopf anzeigen"
L.OPT_SHOW_WHEN = "Symbole anzeigen:"
L.OPT_SHOW_ALWAYS = "Immer"
L.OPT_SHOW_INSTANCE = "In Dungeons und Schlachtzügen"
L.OPT_SHOW_RAID = "Nur in Schlachtzügen"
L.OPT_SHOW_DUNGEON = "Nur in Dungeons"
L.OPT_ICON_SIZE = "Symbolgröße"
L.OPT_SPACING = "Symbolabstand"
L.OPT_MOVE_MODE = "Symbole verschieben:"
L.OPT_MOVE_GROUP = "Als Gruppe"
L.OPT_MOVE_INDEPENDENT = "Jedes Symbol einzeln"
L.OPT_ALIGN = "Ausrichtung der Gruppe:"
L.OPT_ALIGN_LEFT = "Links"
L.OPT_ALIGN_CENTER = "Mitte"
L.OPT_ALIGN_RIGHT = "Rechts"
L.OPT_RESET_POS = "Position zurücksetzen"
L.OPT_CURRENT = "Aktuell: %d"
L.OPT_TIP = "Solange dieses Fenster offen ist, werden alle überwachten Symbole angezeigt, damit du sie platzieren kannst. Entsperre die Symbole, um sie zu ziehen. Als Gruppe schließt die Reihe Lücken, wenn Symbole ausgeblendet sind; einzeln bleibt jedes Symbol, wo du es hinsetzt."
L.OPT_TRACK_WEAPON = "Waffenverbesserung überwachen"
L.OPT_TRACK_FLASK = "Fläschchen überwachen"
L.OPT_TRACK_ELIXIR = "Elixier überwachen"
L.OPT_TRACK_FOOD = "Satt überwachen"
L.OPT_TRACK_REPAIR = "Haltbarkeit überwachen"
L.OPT_LOW_TIME = "Anzeigen, wenn Restzeit unter"
L.OPT_LOW_TIME_VALUE = "%d Min."
L.OPT_LOW_TIME_OFF = "Nur wenn es fehlt"
L.OPT_DURABILITY = "Haltbarkeit anzeigen bei höchstens"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "Durchschnittliche Haltbarkeit verwenden (statt des niedrigsten Gegenstands)"
L.OPT_CHECK_OFFHAND = "Auch Schildhandwaffe prüfen"
L.OPT_FLASK_COVERS_ELIXIR = "Ein Fläschchen zählt auch als Elixier"
L.OPT_TRACK_RAIDBUFFS = "Fehlende Schlachtzugsbuffs überwachen"
L.OPT_RAIDBUFFS_ALWAYS = "Buffs-Symbol immer anzeigen (auch wenn nichts fehlt)"
L.OPT_RAIDBUFFS_LIST = "Zu prüfende Buffs:"
L.OPT_RAIDBUFFS_HINT = "Ein Buff wird nur erwartet, wenn jemand mit der passenden Klasse in deiner Gruppe ist. Alleine werden nur Buffs angezeigt, die du selbst kennst. Paladinsegen: pro Paladin in der Gruppe wird ein Segen erwartet, bis zu den oben angehakten Segen. Fahre mit der Maus über das Buffs-Symbol, um zu sehen, was du hast und was fehlt."

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "Mal der Wildnis",
    [21849] = "Gabe der Wildnis",
    [19506] = "Aura des Volltreffers",
    [1459] = "Arkane Intelligenz",
    [23028] = "Arkane Brillanz",
    [19740] = "Segen der Macht",
    [25782] = "Großer Segen der Macht",
    [19742] = "Segen der Weisheit",
    [25894] = "Großer Segen der Weisheit",
    [20217] = "Segen der Könige",
    [25898] = "Großer Segen der Könige",
    [1243] = "Machtwort: Seelenstärke",
    [21562] = "Gebet der Seelenstärke",
    [6673] = "Schlachtruf",
    [19705] = "Satt",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "Fläschchen" }
L.MATCH_ELIXIR = { "Elixier" }
