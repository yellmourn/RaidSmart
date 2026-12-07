-- RaidSmart localization: 한국어.

local _, ns = ...
if GetLocale() ~= "koKR" then return end

local L = ns.L

L.LABEL_WEAPON = "무기"
L.LABEL_FLASK = "영약"
L.LABEL_ELIXIR = "비약"
L.LABEL_FOOD = "음식"
L.LABEL_REPAIR = "수리"
L.LABEL_BUFFS = "강화"
L.NAME_WEAPON = "무기 강화"
L.NAME_FLASK = "영약"
L.NAME_ELIXIR = "비약"
L.NAME_FOOD = "포만감"
L.NAME_REPAIR = "내구도"
L.NAME_BUFFS = "공격대 강화 효과"
L.MISSING = "없음"
L.ACTIVE = "활성"
L.NO_WEAPON = "장착한 무기 없음"
L.NO_GROUP_BUFFS = "파티에서 받을 수 있는 강화 효과가 없습니다."
L.TOOLTIP_OPEN_OPTIONS = "클릭하여 설정을 열거나 닫습니다."
L.TOOLTIP_DRAG = "드래그하여 이동 (설정에서 잠금 해제)."
L.MSG_LOCKED = "아이콘이 잠겼습니다."
L.MSG_UNLOCKED = "아이콘 잠금 해제, 드래그하여 위치를 옮기세요."
L.MSG_RESET = "위치가 초기화되었습니다."
L.MSG_BUFF_LIST = "현재 강화 효과 (이름 - 주문 ID):"
L.MSG_HELP = "명령어: /raidsmart 또는 /rs (설정), /raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "RaidSmart 설정"
L.FOOTER = "버전 %s"
L.TAB_GENERAL = "일반"
L.TAB_TRACKING = "추적"
L.TAB_RAIDBUFFS = "공격대 강화"
L.OPT_LOCK = "아이콘 위치 잠금"
L.OPT_LABELS = "아이콘 위에 이름 표시"
L.OPT_MINIMAP = "미니맵 버튼 표시"
L.OPT_SHOW_WHEN = "아이콘 표시:"
L.OPT_SHOW_ALWAYS = "항상"
L.OPT_SHOW_INSTANCE = "던전과 공격대에서"
L.OPT_SHOW_RAID = "공격대에서만"
L.OPT_SHOW_DUNGEON = "던전에서만"
L.OPT_ICON_SIZE = "아이콘 크기"
L.OPT_SPACING = "아이콘 간격"
L.OPT_MOVE_MODE = "아이콘 이동:"
L.OPT_MOVE_GROUP = "한 줄로 함께 이동"
L.OPT_MOVE_INDEPENDENT = "아이콘마다 따로 이동"
L.OPT_ALIGN = "그룹 정렬:"
L.OPT_ALIGN_LEFT = "왼쪽"
L.OPT_ALIGN_CENTER = "가운데"
L.OPT_ALIGN_RIGHT = "오른쪽"
L.OPT_RESET_POS = "위치 초기화"
L.OPT_CURRENT = "현재: %d"
L.OPT_TIP = "이 창이 열려 있는 동안에는 위치를 잡을 수 있도록 추적 중인 모든 아이콘이 표시됩니다. 아이콘을 드래그하려면 잠금을 해제하세요. 함께 이동하면 숨겨진 아이콘 자리가 메워지고, 따로 이동하면 각 아이콘이 놓은 자리에 그대로 있습니다."
L.OPT_TRACK_WEAPON = "무기 강화 추적"
L.OPT_TRACK_FLASK = "영약 추적"
L.OPT_TRACK_ELIXIR = "비약 추적"
L.OPT_TRACK_FOOD = "포만감 추적"
L.OPT_TRACK_REPAIR = "내구도 추적"
L.OPT_LOW_TIME = "남은 시간이 다음보다 적으면 표시"
L.OPT_LOW_TIME_VALUE = "%d분"
L.OPT_LOW_TIME_OFF = "없을 때만"
L.OPT_DURABILITY = "내구도가 다음 이하일 때 표시"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "평균 내구도 사용 (가장 낮은 아이템 대신)"
L.OPT_CHECK_OFFHAND = "보조 장비 무기도 확인"
L.OPT_FLASK_COVERS_ELIXIR = "영약도 비약으로 인정"
L.OPT_TRACK_RAIDBUFFS = "빠진 공격대 강화 효과 추적"
L.OPT_RAIDBUFFS_ALWAYS = "강화 아이콘 항상 표시 (빠진 것이 없어도)"
L.OPT_RAIDBUFFS_LIST = "확인할 강화 효과:"
L.OPT_RAIDBUFFS_HINT = "강화 효과는 그 효과를 주는 직업이 파티에 있을 때만 필요한 것으로 봅니다. 혼자일 때는 자신이 배운 강화 효과만 표시됩니다. 성기사 축복: 파티의 성기사 한 명당 축복 하나를 기대하며, 위에서 선택한 축복까지만 셉니다. 강화 아이콘에 마우스를 올리면 있는 것과 빠진 것을 볼 수 있습니다."

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "야생의 징표",
    [21849] = "야생의 선물",
    [19506] = "정조준 오라",
    [1459] = "신비한 지능",
    [23028] = "신비한 총명함",
    [19740] = "힘의 축복",
    [25782] = "상급 힘의 축복",
    [19742] = "지혜의 축복",
    [25894] = "상급 지혜의 축복",
    [20217] = "왕의 축복",
    [25898] = "상급 왕의 축복",
    [1243] = "신의 권능: 인내",
    [21562] = "인내의 기원",
    [6673] = "전투의 외침",
    [19705] = "포만감",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "영약" }
L.MATCH_ELIXIR = { "비약" }
