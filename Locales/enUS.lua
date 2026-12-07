-- RaidSmart localization: English (default, also used for enGB).
-- Every key is defined here; the other files replace these values when
-- the game client uses their language.

local _, ns = ...
ns.L = ns.L or {}
local L = ns.L

L.LABEL_WEAPON = "WEAPON"
L.LABEL_FLASK = "FLASK"
L.LABEL_ELIXIR = "ELIXIR"
L.LABEL_FOOD = "FOOD"
L.LABEL_REPAIR = "REPAIR"
L.LABEL_BUFFS = "BUFFS"
L.NAME_WEAPON = "Weapon Enhancement"
L.NAME_FLASK = "Flask"
L.NAME_ELIXIR = "Elixir"
L.NAME_FOOD = "Well Fed"
L.NAME_REPAIR = "Durability"
L.NAME_BUFFS = "Raid Buffs"
L.MISSING = "Missing"
L.ACTIVE = "Active"
L.NO_WEAPON = "No weapon equipped"
L.NO_GROUP_BUFFS = "No group buffs available from your group."
L.TOOLTIP_OPEN_OPTIONS = "Click to open or close the options."
L.TOOLTIP_DRAG = "Drag to move (unlock in the options)."
L.MSG_LOCKED = "icons locked."
L.MSG_UNLOCKED = "icons unlocked, drag them to reposition."
L.MSG_RESET = "position reset."
L.MSG_BUFF_LIST = "your current buffs (name - spell ID):"
L.MSG_HELP = "commands: /raidsmart or /rs (options), /raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "RaidSmart Options"
L.FOOTER = "Version %s"
L.TAB_GENERAL = "General"
L.TAB_TRACKING = "Tracking"
L.TAB_RAIDBUFFS = "Raid Buffs"
L.OPT_LOCK = "Lock icon position"
L.OPT_LABELS = "Show labels above icons"
L.OPT_MINIMAP = "Show minimap button"
L.OPT_SHOW_WHEN = "Show icons:"
L.OPT_SHOW_ALWAYS = "At all times"
L.OPT_SHOW_INSTANCE = "In dungeons and raids"
L.OPT_SHOW_RAID = "In raids only"
L.OPT_SHOW_DUNGEON = "In dungeons only"
L.OPT_ICON_SIZE = "Icon Size"
L.OPT_SPACING = "Icon Spacing"
L.OPT_MOVE_MODE = "Icon movement:"
L.OPT_MOVE_GROUP = "Move as a group"
L.OPT_MOVE_INDEPENDENT = "Move each icon on its own"
L.OPT_ALIGN = "Group alignment:"
L.OPT_ALIGN_LEFT = "Left"
L.OPT_ALIGN_CENTER = "Center"
L.OPT_ALIGN_RIGHT = "Right"
L.OPT_RESET_POS = "Reset Position"
L.OPT_CURRENT = "Current: %d"
L.OPT_TIP = "While this window is open, every tracked icon is shown so you can position it. Unlock the icons to drag them. As a group, the row closes the gaps when icons are hidden; on their own, each icon stays where you put it."
L.OPT_TRACK_WEAPON = "Track weapon enhancement"
L.OPT_TRACK_FLASK = "Track flask"
L.OPT_TRACK_ELIXIR = "Track elixir"
L.OPT_TRACK_FOOD = "Track Well Fed"
L.OPT_TRACK_REPAIR = "Track durability"
L.OPT_LOW_TIME = "Show when time left is below"
L.OPT_LOW_TIME_VALUE = "%d min"
L.OPT_LOW_TIME_OFF = "Only when missing"
L.OPT_DURABILITY = "Show durability at or below"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "Use average durability (instead of lowest item)"
L.OPT_CHECK_OFFHAND = "Also check off-hand weapon"
L.OPT_FLASK_COVERS_ELIXIR = "A flask also counts as an elixir"
L.OPT_TRACK_RAIDBUFFS = "Track missing raid buffs"
L.OPT_RAIDBUFFS_ALWAYS = "Always show the Buffs icon (even when nothing is missing)"
L.OPT_RAIDBUFFS_LIST = "Buffs to check for:"
L.OPT_RAIDBUFFS_HINT = "A buff is only expected when someone of the class that gives it is in your group. When you're solo, only buffs you know yourself are listed. Paladin blessings: you're expected to have one blessing per Paladin in the group, up to the blessings ticked above. Hover over the Buffs icon to see what you have and what's missing."
L.MSG_NONE_FLASK = "you have no flasks in your bags."
L.MSG_NONE_ELIXIR = "you have no elixirs in your bags."
L.MSG_NONE_FOOD = "you have no Well Fed food in your bags."
L.MSG_NONE_WEAPON = "you have no weapon enhancements in your bags."
L.MSG_NONE_BUFFS = "you don't know any of these buffs."
L.MSG_IN_COMBAT = "can't do that in combat."
L.TOOLTIP_CLICK_USE = "Left-click to use one from your bags."
L.TOOLTIP_CLICK_CAST = "Left-click to cast one of your buffs."
L.PICKER_WEAPON_HINT = "Left-click: main hand. Right-click: off-hand."
L.TAB_REPAIR = "Repair"
L.OPT_REPAIR_ENABLE = "Automatically repair all items at a vendor"
L.OPT_REPAIR_ASK = "Ask before repairing"
L.OPT_REPAIR_LIMIT = "Only repair if it costs at most"
L.OPT_REPAIR_LIMIT_VALUE = "%d gold"
L.OPT_REPAIR_LIMIT_OFF = "No limit"
L.OPT_REPAIR_HINT = "When a vendor that can repair is opened, RaidSmart repairs all your items. If the cost is over your limit, nothing is repaired and you get a message instead. If SimpleAmmoCount is also asking to repair your thrown weapon, RaidSmart's question appears below it."
L.REPAIR_ALL_QUESTION = "Repair all your items?"
L.REPAIR_ALL_DURABILITY = "Durability: %d%%"
L.REPAIR_ALL_COST = "Repair cost: %s"
L.MSG_REPAIRED = "repaired all items for %s."
L.MSG_REPAIR_OVER_LIMIT = "repairs cost %s, which is over your limit of %s. Nothing was repaired."
L.MSG_REPAIR_NO_MONEY = "you don't have enough money to repair (%s)."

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

-- Fallback raid buff labels (normally built from the game's spell names).
L.BUFF_MOTW = "Mark of the Wild / Gift of the Wild"
L.BUFF_TRUESHOT = "Trueshot Aura"
L.BUFF_INT = "Arcane Intellect / Arcane Brilliance"
L.BUFF_MIGHT = "Blessing of Might"
L.BUFF_WISDOM = "Blessing of Wisdom"
L.BUFF_KINGS = "Blessing of Kings"
L.BUFF_FORT = "Power Word: Fortitude / Prayer of Fortitude"
L.BUFF_SHOUT = "Battle Shout"
