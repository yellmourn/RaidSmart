-- RaidSmart localization: 繁體中文.

local _, ns = ...
if GetLocale() ~= "zhTW" then return end

local L = ns.L

L.LABEL_WEAPON = "武器"
L.LABEL_FLASK = "精煉藥水"
L.LABEL_ELIXIR = "藥劑"
L.LABEL_FOOD = "食物"
L.LABEL_REPAIR = "修理"
L.LABEL_BUFFS = "增益"
L.NAME_WEAPON = "武器強化"
L.NAME_FLASK = "精煉藥水"
L.NAME_ELIXIR = "藥劑"
L.NAME_FOOD = "進食充分"
L.NAME_REPAIR = "耐久度"
L.NAME_BUFFS = "團隊增益"
L.MISSING = "缺少"
L.ACTIVE = "生效中"
L.NO_WEAPON = "未裝備武器"
L.NO_GROUP_BUFFS = "你的隊伍無法提供任何增益。"
L.TOOLTIP_OPEN_OPTIONS = "點擊開啟或關閉設定。"
L.TOOLTIP_DRAG = "拖曳以移動（在設定中解鎖）。"
L.MSG_LOCKED = "圖示已鎖定。"
L.MSG_UNLOCKED = "圖示已解鎖，拖曳以調整位置。"
L.MSG_RESET = "位置已重設。"
L.MSG_BUFF_LIST = "你目前的增益（名稱 - 法術ID）："
L.MSG_HELP = "指令：/raidsmart 或 /rs（設定），/raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "RaidSmart 設定"
L.FOOTER = "版本 %s"
L.TAB_GENERAL = "一般"
L.TAB_TRACKING = "監控"
L.TAB_RAIDBUFFS = "團隊增益"
L.OPT_LOCK = "鎖定圖示位置"
L.OPT_LABELS = "在圖示上方顯示名稱"
L.OPT_MINIMAP = "顯示小地圖按鈕"
L.OPT_SHOW_WHEN = "顯示圖示："
L.OPT_SHOW_ALWAYS = "總是"
L.OPT_SHOW_INSTANCE = "在地城和團隊副本中"
L.OPT_SHOW_RAID = "僅在團隊副本中"
L.OPT_SHOW_DUNGEON = "僅在地城中"
L.OPT_ICON_SIZE = "圖示大小"
L.OPT_SPACING = "圖示間距"
L.OPT_MOVE_MODE = "圖示移動："
L.OPT_MOVE_GROUP = "整組移動"
L.OPT_MOVE_INDEPENDENT = "每個圖示單獨移動"
L.OPT_ALIGN = "整組對齊："
L.OPT_ALIGN_LEFT = "左"
L.OPT_ALIGN_CENTER = "中"
L.OPT_ALIGN_RIGHT = "右"
L.OPT_RESET_POS = "重設位置"
L.OPT_CURRENT = "目前：%d"
L.OPT_TIP = "此視窗開啟時會顯示所有監控的圖示，方便你調整位置。解鎖後即可拖曳圖示。整組移動時，隱藏的圖示會被收攏；單獨移動時，每個圖示都留在你放置的位置。"
L.OPT_TRACK_WEAPON = "監控武器強化"
L.OPT_TRACK_FLASK = "監控精煉藥水"
L.OPT_TRACK_ELIXIR = "監控藥劑"
L.OPT_TRACK_FOOD = "監控進食充分"
L.OPT_TRACK_REPAIR = "監控耐久度"
L.OPT_LOW_TIME = "剩餘時間低於此值時顯示"
L.OPT_LOW_TIME_VALUE = "%d 分鐘"
L.OPT_LOW_TIME_OFF = "僅在缺少時"
L.OPT_DURABILITY = "耐久度不高於此值時顯示"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "使用平均耐久度（而非最低的物品）"
L.OPT_CHECK_OFFHAND = "同時檢查副手武器"
L.OPT_FLASK_COVERS_ELIXIR = "精煉藥水也算作藥劑"
L.OPT_TRACK_RAIDBUFFS = "監控缺少的團隊增益"
L.OPT_RAIDBUFFS_ALWAYS = "總是顯示增益圖示（即使沒有缺少）"
L.OPT_RAIDBUFFS_LIST = "要檢查的增益："
L.OPT_RAIDBUFFS_HINT = "只有隊伍中有能提供該增益的職業時才會檢查該增益。單人時只列出你自己會的增益。聖騎士祝福：隊伍中每有一名聖騎士就應有一個祝福，最多為上面勾選的祝福數。將滑鼠停在增益圖示上，可查看已有和缺少的增益。"

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "野性印記",
    [21849] = "野性賜福",
    [19506] = "強擊光環",
    [1459] = "秘法智慧",
    [23028] = "秘法光輝",
    [19740] = "力量祝福",
    [25782] = "強效力量祝福",
    [19742] = "智慧祝福",
    [25894] = "強效智慧祝福",
    [20217] = "王者祝福",
    [25898] = "強效王者祝福",
    [1243] = "真言術：韌",
    [21562] = "堅韌禱言",
    [6673] = "戰鬥怒吼",
    [19705] = "進食充分",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "精煉藥水", "精煉藥劑" }
L.MATCH_ELIXIR = { "藥劑" }
