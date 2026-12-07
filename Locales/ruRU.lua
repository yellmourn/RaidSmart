-- RaidSmart localization: Русский.

local _, ns = ...
if GetLocale() ~= "ruRU" then return end

local L = ns.L

L.LABEL_WEAPON = "ОРУЖИЕ"
L.LABEL_FLASK = "НАСТОЙ"
L.LABEL_ELIXIR = "ЭЛИКСИР"
L.LABEL_FOOD = "ЕДА"
L.LABEL_REPAIR = "РЕМОНТ"
L.LABEL_BUFFS = "БАФФЫ"
L.NAME_WEAPON = "Улучшение оружия"
L.NAME_FLASK = "Настой"
L.NAME_ELIXIR = "Эликсир"
L.NAME_FOOD = "Сытость"
L.NAME_REPAIR = "Прочность"
L.NAME_BUFFS = "Рейдовые баффы"
L.MISSING = "Нет"
L.ACTIVE = "Активно"
L.NO_WEAPON = "Оружие не надето"
L.NO_GROUP_BUFFS = "Ваша группа не может дать вам баффы."
L.TOOLTIP_OPEN_OPTIONS = "Щелкните, чтобы открыть или закрыть настройки."
L.TOOLTIP_DRAG = "Перетащите для перемещения (разблокируйте в настройках)."
L.MSG_LOCKED = "значки закреплены."
L.MSG_UNLOCKED = "значки откреплены, перетащите их на новое место."
L.MSG_RESET = "позиция сброшена."
L.MSG_BUFF_LIST = "ваши текущие баффы (название - ID заклинания):"
L.MSG_HELP = "команды: /raidsmart или /rs (настройки), /raidsmart lock, /raidsmart unlock, /raidsmart reset, /raidsmart buffs"
L.OPTIONS_TITLE = "Настройки RaidSmart"
L.FOOTER = "Версия %s"
L.TAB_GENERAL = "Общие"
L.TAB_TRACKING = "Отслеживание"
L.TAB_RAIDBUFFS = "Рейдовые баффы"
L.OPT_LOCK = "Закрепить значки"
L.OPT_LABELS = "Подписи над значками"
L.OPT_MINIMAP = "Кнопка у мини-карты"
L.OPT_SHOW_WHEN = "Показывать значки:"
L.OPT_SHOW_ALWAYS = "Всегда"
L.OPT_SHOW_INSTANCE = "В подземельях и рейдах"
L.OPT_SHOW_RAID = "Только в рейдах"
L.OPT_SHOW_DUNGEON = "Только в подземельях"
L.OPT_ICON_SIZE = "Размер значков"
L.OPT_SPACING = "Расстояние между значками"
L.OPT_MOVE_MODE = "Перемещение значков:"
L.OPT_MOVE_GROUP = "Все вместе"
L.OPT_MOVE_INDEPENDENT = "Каждый отдельно"
L.OPT_ALIGN = "Выравнивание группы:"
L.OPT_ALIGN_LEFT = "Слева"
L.OPT_ALIGN_CENTER = "По центру"
L.OPT_ALIGN_RIGHT = "Справа"
L.OPT_RESET_POS = "Сбросить позицию"
L.OPT_CURRENT = "Сейчас: %d"
L.OPT_TIP = "Пока это окно открыто, показываются все отслеживаемые значки, чтобы их можно было расставить. Открепите значки, чтобы перетаскивать их. Вместе ряд смыкается, когда значки скрыты; по отдельности каждый значок остается там, где вы его поставили."
L.OPT_TRACK_WEAPON = "Отслеживать улучшение оружия"
L.OPT_TRACK_FLASK = "Отслеживать настой"
L.OPT_TRACK_ELIXIR = "Отслеживать эликсир"
L.OPT_TRACK_FOOD = "Отслеживать сытость"
L.OPT_TRACK_REPAIR = "Отслеживать прочность"
L.OPT_LOW_TIME = "Показывать, когда осталось меньше"
L.OPT_LOW_TIME_VALUE = "%d мин."
L.OPT_LOW_TIME_OFF = "Только если нет"
L.OPT_DURABILITY = "Показывать прочность не выше"
L.OPT_DURABILITY_VALUE = "%d%%"
L.OPT_DURABILITY_AVG = "Средняя прочность (вместо самого изношенного предмета)"
L.OPT_CHECK_OFFHAND = "Проверять и оружие в левой руке"
L.OPT_FLASK_COVERS_ELIXIR = "Настой также считается эликсиром"
L.OPT_TRACK_RAIDBUFFS = "Отслеживать недостающие рейдовые баффы"
L.OPT_RAIDBUFFS_ALWAYS = "Всегда показывать значок баффов (даже если всё есть)"
L.OPT_RAIDBUFFS_LIST = "Проверяемые баффы:"
L.OPT_RAIDBUFFS_HINT = "Бафф ожидается, только если в группе есть персонаж класса, который его накладывает. В одиночку показываются только баффы, которые знаете вы сами. Благословения паладина: ожидается одно благословение на каждого паладина в группе, в пределах отмеченных выше. Наведите курсор на значок баффов, чтобы увидеть, что есть и чего не хватает."

-- Spell names from wowhead.com/forever, used when the game can't supply one.
L.SPELL = {
    [1126] = "Знак дикой природы",
    [21849] = "Дар леса",
    [19506] = "Аура меткого выстрела",
    [1459] = "Чародейский интеллект",
    [23028] = "Чародейская гениальность",
    [19740] = "Благословение могущества",
    [25782] = "Великое благословение могущества",
    [19742] = "Благословение мудрости",
    [25894] = "Великое благословение мудрости",
    [20217] = "Благословение королей",
    [25898] = "Великое благословение королей",
    [1243] = "Слово силы: Стойкость",
    [21562] = "Молитва стойкости",
    [6673] = "Боевой крик",
    [19705] = "Сытость",
}

-- Words that mark a buff as a flask / elixir in this language.
L.MATCH_FLASK = { "Склянка", "склянка", "Настой", "настой" }
L.MATCH_ELIXIR = { "Эликсир", "эликсир" }
