-- RaidSmart localization: 简体中文.

local _, ns = ...
if GetLocale() ~= "zhCN" then return end

local L = ns.L

L.LABEL_WEAPON = "武器"
L.LABEL_FLASK = "合剂"
L.LABEL_ELIXIR = "药剂"
L.LABEL_FOOD = "食物"
L.LABEL_REPAIR = "修理"
L.LABEL_BUFFS = "增益"
L.NAME_WEAPON = "武器强化"
L.NAME_FLASK = "合剂"
L.NAME_ELIXIR = "药剂"
L.NAME_FOOD = "进食充分"
L.NAME_REPAIR = "耐久度"
L.NAME_BUFFS = "团队增益"
L.MISSING = "缺少"
L.ACTIVE = "生效中"
L.NO_WEAPON = "未装备武器"
L.NO_GROUP_BUFFS = "你的队伍无法提供任何增益。"
L.TOOLTIP_OPEN_OPTIONS = "点击打开或关闭设置。"
L.TOOLTIP_DRAG = "拖动以移动（在设置中解锁）。"
L.MSG_LOCKED = "图标已锁定。"
L.MSG_UNLOCKED = "图标已解锁，拖动以调整位置。"
L.MSG_RESET = "位置已重置。"
L.MSG_BUFF_LIST = "你当前的增益（名称 - 法术ID）："
L.MSG_HELP = "命令：/raidsmart 或 /rs（设置），/raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "RaidSmart 设置"
L.FOOTER = "版本 %s"
L.TAB_GENERAL = "常规"
L.TAB_TRACKING = "监控"
L.TAB_RAIDBUFFS = "团队增益"
L.OPT_LOCK = "锁定图标位置"
L.OPT_LABELS = "在图标上方显示名称"
L.OPT_MINIMAP = "显示小地图按钮"
L.OPT_SHOW_WHEN = "显示图标："
L.OPT_SHOW_ALWAYS = "始终"
L.OPT_SHOW_INSTANCE = "在地下城和团队副本中"
L.OPT_SHOW_RAID = "仅在团队副本中"
L.OPT_SHOW_DUNGEON = "仅在地下城中"
L.OPT_ICON_SIZE = "图标大小"
L.OPT_SPACING = "图标间距"
L.OPT_MOVE_MODE = "图标移动："
L.OPT_MOVE_GROUP = "整组移动"
L.OPT_MOVE_INDEPENDENT = "每个图标单独移动"
L.OPT_ALIGN = "整组对齐："
L.OPT_ALIGN_LEFT = "左"
L.OPT_ALIGN_CENTER = "中"
L.OPT_ALIGN_RIGHT = "右"
L.OPT_RESET_POS = "重置位置"
L.OPT_CURRENT = "当前：%d"
L.OPT_TIP = "此窗口打开时会显示所有监控的图标，方便你调整位置。解锁后即可拖动图标。整组移动时，隐藏的图标会被收拢；单独移动时，每个图标都留在你放置的位置。"
L.OPT_TRACK_WEAPON = "监控武器强化"
L.OPT_TRACK_FLASK = "监控合剂"
L.OPT_TRACK_ELIXIR = "监控药剂"
L.OPT_TRACK_FOOD = "监控进食充分"
L.OPT_TRACK_REPAIR = "监控耐久度"
L.OPT_LOW_TIME = "剩余时间低于此值时显示"
L.OPT_LOW_TIME_VALUE = "%d 分钟"
L.OPT_LOW_TIME_OFF = "仅在缺少时"
L.OPT_DURABILITY = "耐久度不高于此值时显示"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "使用平均耐久度（而非最低的物品）"
L.OPT_CHECK_OFFHAND = "同时检查副手武器"
L.OPT_FLASK_COVERS_ELIXIR = "合剂也算作药剂"
L.OPT_TRACK_RAIDBUFFS = "监控缺少的团队增益"
L.OPT_RAIDBUFFS_ALWAYS = "始终显示增益图标（即使没有缺少）"
L.OPT_RAIDBUFFS_LIST = "要检查的增益："
L.OPT_RAIDBUFFS_HINT = "只有队伍中有能提供该增益的职业时才会检查该增益。单人时只列出你自己会的增益。圣骑士祝福：队伍中每有一名圣骑士就应有一个祝福，最多为上面勾选的祝福数。将鼠标悬停在增益图标上，可查看已有和缺少的增益。"

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "野性印记",
    [21849] = "野性赐福",
    [19506] = "强击光环",
    [1459] = "奥术智慧",
    [23028] = "奥术光辉",
    [19740] = "力量祝福",
    [25782] = "强效力量祝福",
    [19742] = "智慧祝福",
    [25894] = "强效智慧祝福",
    [20217] = "王者祝福",
    [25898] = "强效王者祝福",
    [1243] = "真言术：韧",
    [21562] = "坚韧祷言",
    [6673] = "战斗怒吼",
    [19705] = "进食充分",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "合剂" }
L.MATCH_ELIXIR = { "药剂" }
