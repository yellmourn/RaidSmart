--[[
    RaidSmart
    Raid awareness icons for WoW: Forever. Shows an icon when you are
    missing (or running low on) a weapon enhancement, flask, elixir or
    Well Fed, when your durability is low, and when you are missing a
    raid buff that someone in your group could give you.

    Slash commands:
        /raidsmart, /rs, /rsm    - toggle the options window
        /raidsmart lock          - lock the icons in place
        /raidsmart unlock        - unlock the icons so they can be dragged
        /raidsmart reset         - move the icons back to the screen center
        /raidsmart buffs         - list your current buffs with spell IDs
]]

local ADDON_NAME, ns = ...
ns = ns or {}
local L = ns.L or {}
if not getmetatable(L) then
    setmetatable(L, { __index = function(_, key) return key end })
end

local function Chat(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ccffRaidSmart|r: " .. message)
end

-- ---------------------------------------------------------------------
-- Compatibility layer
-- WoW: Forever mixes Modern and Classic API, so every Blizzard call that
-- differs between the two goes through one of these helpers.
-- ---------------------------------------------------------------------

local SUPPORTS_BACKDROP_TEMPLATE = (BackdropTemplateMixin ~= nil)

local function CreateCompatFrame(frameType, name, parent, template)
    local wanted = template
    if SUPPORTS_BACKDROP_TEMPLATE then
        wanted = template and (template .. ",BackdropTemplate") or "BackdropTemplate"
    end
    local ok, f = pcall(CreateFrame, frameType, name, parent, wanted)
    if ok and f then return f end
    ok, f = pcall(CreateFrame, frameType, name, parent, template)
    if ok and f then return f end
    return CreateFrame(frameType, name, parent)
end

local function SetSolidColor(tex, r, g, b, a)
    if tex.SetColorTexture then
        tex:SetColorTexture(r, g, b, a or 1)
    else
        tex:SetTexture(r, g, b, a or 1)
    end
end

local function SafeCall(fn, ...)
    if not fn then return nil end
    local function OnResult(ok, ...)
        if not ok then return nil end
        return ...
    end
    return OnResult(pcall(fn, ...))
end

local function GetGlobal(name)
    return _G[name]
end

local function GetSpellNameAndIcon(spellID)
    if C_Spell and C_Spell.GetSpellInfo then
        local info = SafeCall(C_Spell.GetSpellInfo, spellID)
        if type(info) == "table" then
            return info.name, info.iconID or info.originalIconID
        end
    end
    if GetSpellInfo then
        local name, _, icon = SafeCall(GetSpellInfo, spellID)
        return name, icon
    end
    return nil, nil
end

local function GetItemClassID(itemID)
    if not itemID then return nil end
    local fn = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not fn then return nil end
    local _, _, _, _, _, classID = SafeCall(fn, itemID)
    return classID
end

local function GetAddonVersion()
    local fn = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    return (fn and SafeCall(fn, ADDON_NAME, "Version")) or "?"
end

-- Calls fn(name, icon, duration, expirationTime, spellId) for every
-- helpful aura on the player.
local function ForEachPlayerBuff(fn)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        for i = 1, 40 do
            local aura = SafeCall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
            if not aura then break end
            fn(aura.name, aura.icon, aura.duration, aura.expirationTime, aura.spellId)
        end
        return
    end
    local query = UnitBuff or function(unit, i) return UnitAura(unit, i, "HELPFUL") end
    for i = 1, 40 do
        local name, icon, _, _, duration, expirationTime, _, _, _, spellId = query("player", i)
        if not name then break end
        fn(name, icon, duration, expirationTime, spellId)
    end
end

-- ---------------------------------------------------------------------
-- Icons and buff data
-- ---------------------------------------------------------------------

local ICON_WEAPON = 135251   -- Solid Sharpening Stone
local ICON_FLASK = 134842    -- Flask of the Titans
local ICON_ELIXIR = 134731   -- Greater Arcane Elixir
local ICON_FOOD = 133943     -- inv_misc_food_01
local ICON_REPAIR = 132281   -- ability_repair
local ICON_BUFFS = 134156    -- Tiny Bronze Whelpling
local ICON_ADDON = "Interface\\AddOns\\RaidSmart\\Icon" -- RaidSmart emblem (addon list, minimap, broker)

local function ToSet(list)
    local set = {}
    for _, v in ipairs(list) do set[v] = true end
    return set
end

-- Flask buffs (spell IDs). Any buff whose name contains "Flask" also counts.
local FLASK_SPELLS = ToSet({
    17624, 17626, 17627, 17628, 17629,                 -- Classic flasks
    28518, 28519, 28520, 28521, 28540, 42735,           -- TBC flasks
    40567, 40568, 40572, 40573, 40575, 40576,           -- Unstable flasks
    41608, 41609, 41610, 41611, 46837, 46839,           -- Shattrath flasks
})

-- Elixir buffs (spell IDs). Any buff whose name contains "Elixir" also counts.
local ELIXIR_SPELLS = ToSet({
    673, 2367, 2374, 2378, 3160, 3164, 3166, 3220, 3593, 7844, 8212,
    11328, 11334, 11348, 11349, 11371, 11390, 11396, 11405, 11406, 11474,
    17535, 17537, 17538, 17539, 21920, 24361, 24363, 26276,
    24382, 24383, 24417,                                -- Zanza potions
    28104, 28490, 28491, 28493, 28497, 28501, 28502, 28503, 28509, 28514,
    33720, 33721, 33726, 38954, 39625, 39626, 39627, 39628,
})

-- Food buffs that aren't named "Well Fed".
local FOOD_SPELLS = ToSet({
    18125, 18141, 18192, 18194, 22730, 25661,
})

-- Spell name in the client's language: from the game first, otherwise
-- from the names in Locales/ (taken from wowhead.com/forever).
local SPELL_NAMES = L.SPELL or {}
local function SpellName(id)
    return (GetSpellNameAndIcon(id)) or SPELL_NAMES[id]
end

local WELL_FED_NAMES = { ["Well Fed"] = true }
do
    local name = SpellName(19705)
    if name then WELL_FED_NAMES[name] = true end
end

-- Words that mark a buff as a flask or an elixir, in the client's
-- language (Locales/). Lua's lower() only changes A-Z, so the locale
-- lists include each spelling that appears in the game.
local FLASK_WORDS = L.MATCH_FLASK or { "Flask" }
local ELIXIR_WORDS = L.MATCH_ELIXIR or { "Elixir" }
local function HasWord(name, words)
    local lowerName = string.lower(name)
    for _, word in ipairs(words) do
        if string.find(lowerName, string.lower(word), 1, true) then return true end
    end
    return false
end

-- Spell names for the lists above, used only when the client doesn't
-- report a spell ID for an aura.
local function NamesFromSpells(set)
    local names = {}
    for id in pairs(set) do
        local name = GetSpellNameAndIcon(id)
        if name then names[name] = true end
    end
    return names
end
local FLASK_NAMES, ELIXIR_NAMES, FOOD_NAMES

local function ClassifyAura(name, spellId)
    if not name then return nil end
    if spellId then
        if FLASK_SPELLS[spellId] then return "flask" end
        if ELIXIR_SPELLS[spellId] then return "elixir" end
        if FOOD_SPELLS[spellId] then return "food" end
    else
        FLASK_NAMES = FLASK_NAMES or NamesFromSpells(FLASK_SPELLS)
        ELIXIR_NAMES = ELIXIR_NAMES or NamesFromSpells(ELIXIR_SPELLS)
        FOOD_NAMES = FOOD_NAMES or NamesFromSpells(FOOD_SPELLS)
        if FLASK_NAMES[name] then return "flask" end
        if ELIXIR_NAMES[name] then return "elixir" end
        if FOOD_NAMES[name] then return "food" end
    end
    if WELL_FED_NAMES[name] then return "food" end
    if HasWord(name, FLASK_WORDS) then return "flask" end
    if HasWord(name, ELIXIR_WORDS) then return "elixir" end
    return nil
end

-- Raid buffs. Blessings are handled as a group: you're expected to have
-- one blessing per Paladin in the group (up to the blessings ticked).
local RAID_BUFFS = {
    { key = "motw",     class = "DRUID",   label = L.BUFF_MOTW,     icon = 136078, spells = { 1126, 21849 },  names = { "Mark of the Wild", "Gift of the Wild" } },
    { key = "trueshot", class = "HUNTER",  label = L.BUFF_TRUESHOT, icon = 132329, spells = { 19506 },        names = { "Trueshot Aura" } },
    { key = "int",      class = "MAGE",    label = L.BUFF_INT,      icon = 135932, spells = { 1459, 23028 },  names = { "Arcane Intellect", "Arcane Brilliance" } },
    { key = "might",    class = "PALADIN", label = L.BUFF_MIGHT,    icon = 135908, spells = { 19740, 25782 }, names = { "Blessing of Might", "Greater Blessing of Might" }, blessing = true },
    { key = "wisdom",   class = "PALADIN", label = L.BUFF_WISDOM,   icon = 135970, spells = { 19742, 25894 }, names = { "Blessing of Wisdom", "Greater Blessing of Wisdom" }, blessing = true },
    { key = "kings",    class = "PALADIN", label = L.BUFF_KINGS,    icon = 135993, spells = { 20217, 25898 }, names = { "Blessing of Kings", "Greater Blessing of Kings" }, blessing = true },
    { key = "fort",     class = "PRIEST",  label = L.BUFF_FORT,     icon = 135987, spells = { 1243, 21562 },  names = { "Power Word: Fortitude", "Prayer of Fortitude" } },
    { key = "shout",    class = "WARRIOR", label = L.BUFF_SHOUT,    icon = 132333, spells = { 6673 },         names = { "Battle Shout" } },
}
local RAID_BUFF_BY_NAME = {}
for _, buff in ipairs(RAID_BUFFS) do
    for _, n in ipairs(buff.names) do RAID_BUFF_BY_NAME[n] = buff end
    local labelParts = {}
    for _, id in ipairs(buff.spells) do
        local n, icon = GetSpellNameAndIcon(id)
        n = n or SPELL_NAMES[id]
        if n then
            RAID_BUFF_BY_NAME[n] = buff
            labelParts[#labelParts + 1] = n
        end
        if icon and id == buff.spells[1] then buff.icon = icon end
    end
    -- Label in the client's language, e.g. "Mark of the Wild / Gift of the Wild"
    -- (blessings show just the normal blessing's name).
    if buff.blessing then
        buff.label = labelParts[1] or buff.label
    elseif #labelParts > 0 then
        buff.label = table.concat(labelParts, " / ")
    end
end

-- ---------------------------------------------------------------------
-- Defaults / SavedVariables
-- ---------------------------------------------------------------------

local DEFAULTS = {
    locked = true,
    point = { "CENTER", "UIParent", "CENTER", 0, -120 },
    iconSize = 44,
    spacing = 4,
    align = "CENTER",          -- LEFT / CENTER / RIGHT (group mode)
    moveMode = "GROUP",        -- GROUP / INDEPENDENT
    iconPoints = {},           -- per-icon positions for INDEPENDENT
    showWhen = "ALWAYS",       -- ALWAYS / INSTANCE / RAID / DUNGEON
    showLabels = true,
    minimap = { hide = false, minimapPos = 200 },
    track = { weapon = true, flask = true, elixir = true, food = true, repair = true, buffs = true },
    lowTime = { weapon = 5, flask = 5, elixir = 5, food = 2 }, -- minutes, 0 = only when missing
    durabilityThreshold = 35,
    durabilityAverage = false,
    checkOffHand = false,
    flaskCoversElixir = false,
    raidBuffsAlways = false,
    repair = { enabled = false, ask = true, limit = 0 }, -- limit in gold, 0 = none
    raidBuffs = { motw = true, trueshot = true, int = true, might = true, wisdom = true, kings = true, fort = true, shout = true },
}

local function CopyDefaults(src, dst)
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

local db -- RaidSmartDB once loaded

-- ---------------------------------------------------------------------
-- Icon frames
-- ---------------------------------------------------------------------

-- Fixed left-to-right order. Hidden icons are skipped (collapsed) in
-- group mode; the order itself never changes.
local ORDER = { "repair", "food", "flask", "elixir", "weapon", "buffs" }
local ICON_INFO = {
    weapon = { texture = ICON_WEAPON, label = L.LABEL_WEAPON, name = L.NAME_WEAPON },
    flask  = { texture = ICON_FLASK,  label = L.LABEL_FLASK,  name = L.NAME_FLASK },
    elixir = { texture = ICON_ELIXIR, label = L.LABEL_ELIXIR, name = L.NAME_ELIXIR },
    food   = { texture = ICON_FOOD,   label = L.LABEL_FOOD,   name = L.NAME_FOOD },
    repair = { texture = ICON_REPAIR, label = L.LABEL_REPAIR, name = L.NAME_REPAIR },
    buffs  = { texture = ICON_BUFFS,  label = L.LABEL_BUFFS,  name = L.NAME_BUFFS },
}

local holder = CreateFrame("Frame", "RaidSmartFrame", UIParent)
holder:SetSize(300, 44)
holder:SetMovable(true)
holder:SetClampedToScreen(true)
holder:EnableMouse(false)
holder:RegisterForDrag("LeftButton")

local moverBg = holder:CreateTexture(nil, "BACKGROUND")
SetSolidColor(moverBg, 0.1, 0.6, 1, 0.25)
moverBg:Hide()

local moverText = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
moverText:SetPoint("TOP", holder, "BOTTOM", 0, -6)
moverText:SetText("RaidSmart - " .. L.TOOLTIP_DRAG)
moverText:Hide()

local DEFAULT_POINT = { "CENTER", "UIParent", "CENTER", 0, -120 }

local function IsIndependent()
    return db and db.moveMode == "INDEPENDENT"
end

-- Frames that were dragged get flagged as user-placed, which makes the
-- game restore them from its own layout cache. Our saved variables are
-- the only source of truth, so turn that off again after every drag.
local function ClearUserPlaced(f)
    if f.SetUserPlaced then pcall(f.SetUserPlaced, f, false) end
end

local function ReadPoint(f)
    local point, _, relPoint, x, y = f:GetPoint(1)
    return { point or "CENTER", "UIParent", relPoint or "CENTER", x or 0, y or 0 }
end

local function SavePosition()
    db.point = ReadPoint(holder)
end

holder:SetScript("OnDragStart", function(self)
    if db and not db.locked and not IsIndependent() then self:StartMoving() end
end)
holder:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    ClearUserPlaced(self)
    if db then SavePosition() end
end)

local icons = {}

local function CreateIcon(key)
    local info = ICON_INFO[key]
    local b = CreateFrame("Button", "RaidSmartIcon_" .. key, holder)
    b:SetSize(44, 44)
    b:EnableMouse(false)
    b:SetMovable(true)
    b:SetClampedToScreen(true)

    -- Highlight shown behind each icon (and its label) while unlocked in
    -- independent mode.
    local mover = b:CreateTexture(nil, "BACKGROUND", nil, -8)
    SetSolidColor(mover, 0.1, 0.6, 1, 0.35)
    mover:Hide()
    b.moverBg = mover

    local border = b:CreateTexture(nil, "BACKGROUND")
    border:SetAllPoints(b)
    SetSolidColor(border, 0, 0, 0, 1)

    local tex = b:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", 1, -1)
    tex:SetPoint("BOTTOMRIGHT", -1, 1)
    tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    tex:SetTexture(info.texture)
    b.icon = tex

    -- Label sits above the icon; the timer / percentage sits in the middle.
    local label = b:CreateFontString(nil, "OVERLAY")
    label:SetPoint("BOTTOM", b, "TOP", 0, 2)
    b.label = label

    local value = b:CreateFontString(nil, "OVERLAY")
    value:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.value = value

    b.key = key
    b:Hide()
    icons[key] = b
    return b
end

for _, key in ipairs(ORDER) do CreateIcon(key) end

-- Unlocked: in group mode a drag on any icon moves the whole row; in
-- independent mode it moves just that icon.
for _, key in ipairs(ORDER) do
    local b = icons[key]
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart", function(self)
        if not db or db.locked then return end
        self.dragging = true
        if IsIndependent() then self:StartMoving() else holder:StartMoving() end
    end)
    b:SetScript("OnDragStop", function(self)
        if not self.dragging then return end
        self.dragging = false
        if IsIndependent() then
            self:StopMovingOrSizing()
            ClearUserPlaced(self)
            db.iconPoints[key] = ReadPoint(self)
        else
            holder:StopMovingOrSizing()
            ClearUserPlaced(holder)
            SavePosition()
        end
    end)
end

local FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"

-- Space the labels take up above the icons.
local function LabelSpace()
    if not db.showLabels then return 0 end
    return math.max(8, math.floor(db.iconSize * 0.24 + 0.5)) + 4
end

local function ApplyIconFonts()
    local size = db.iconSize
    local labelSize = math.max(8, math.floor(size * 0.24 + 0.5))
    local valueSize = math.max(9, math.floor(size * 0.30 + 0.5))
    local labelSpace = LabelSpace()
    for _, key in ipairs(ORDER) do
        local b = icons[key]
        b:SetSize(size, size)
        b.label:SetFont(FONT, labelSize, "OUTLINE")
        b.value:SetFont(FONT, valueSize, "OUTLINE")
        b.label:SetText(ICON_INFO[key].label)
        b.label:SetShown(db.showLabels)
        b.moverBg:ClearAllPoints()
        b.moverBg:SetPoint("TOPLEFT", b, "TOPLEFT", -3, 3 + labelSpace)
        b.moverBg:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 3, -3)
    end
    moverBg:ClearAllPoints()
    moverBg:SetPoint("TOPLEFT", holder, "TOPLEFT", -4, 4 + labelSpace)
    moverBg:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", 4, -4)
end

-- Saves each icon's position as it would sit in the full (uncollapsed)
-- group row, so switching to independent mode starts from the line.
local function SetIconPointsFromRow()
    local size, sp = db.iconSize, db.spacing
    local width = #ORDER * size + (#ORDER - 1) * sp
    local left, top = holder:GetLeft(), holder:GetTop()
    local ux, uy = UIParent:GetCenter()
    if not (left and top and ux and uy) then
        -- Layout not resolved yet: work from the saved group position.
        ux, uy = 0, 0
        left = (db.point[4] or 0) - width / 2
        top = (db.point[5] or 0) + size / 2
    end
    for i, key in ipairs(ORDER) do
        local cx = left + (i - 1) * (size + sp) + size / 2
        local cy = top - size / 2
        db.iconPoints[key] = { "CENTER", "UIParent", "CENTER", cx - ux, cy - uy }
    end
end

local lastLayoutSig
local layoutPending = false
local function LayoutIcons(force)
    -- Safety net: if the game has locked the row in combat, wait until
    -- combat ends instead of erroring.
    if InCombatLockdown() and holder.IsProtected and holder:IsProtected() then
        layoutPending = true
        return
    end
    layoutPending = false
    local size, sp = db.iconSize, db.spacing
    local width = #ORDER * size + (#ORDER - 1) * sp
    holder:SetSize(width, size)

    local shown, sig = {}, db.moveMode
    for _, key in ipairs(ORDER) do
        if icons[key].wanted then
            shown[#shown + 1] = icons[key]
            sig = sig .. key
        end
    end
    sig = sig .. size .. ":" .. sp .. ":" .. db.align
    if sig == lastLayoutSig and not force then return end
    lastLayoutSig = sig

    if IsIndependent() then
        -- Each icon keeps its own spot; hidden icons leave their gap.
        for _, key in ipairs(ORDER) do
            local b = icons[key]
            if not b.dragging then
                local p = db.iconPoints[key]
                if not p then
                    SetIconPointsFromRow()
                    p = db.iconPoints[key]
                end
                b:ClearAllPoints()
                b:SetPoint(p[1] or "CENTER", UIParent, p[3] or "CENTER", p[4] or 0, p[5] or 0)
            end
            b:SetShown(b.wanted)
        end
        return
    end

    -- Group: shown icons are packed together, so the row grows and
    -- shrinks as icons appear and disappear.
    local total = #shown * size + math.max(0, #shown - 1) * sp
    local startX = (width - total) / 2
    if db.align == "LEFT" then
        startX = 0
    elseif db.align == "RIGHT" then
        startX = width - total
    end
    for _, key in ipairs(ORDER) do
        if not icons[key].wanted then icons[key]:Hide() end
    end
    for i, b in ipairs(shown) do
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", holder, "TOPLEFT", startX + (i - 1) * (size + sp), 0)
        b:Show()
    end
end

local function ApplyPosition()
    local p = db.point
    holder:ClearAllPoints()
    holder:SetPoint(p[1] or "CENTER", UIParent, p[3] or "CENTER", p[4] or 0, p[5] or 0)
end

local function ResetPositions()
    db.point = { DEFAULT_POINT[1], DEFAULT_POINT[2], DEFAULT_POINT[3], DEFAULT_POINT[4], DEFAULT_POINT[5] }
    ApplyPosition()
    db.iconPoints = {}
    if IsIndependent() then SetIconPointsFromRow() end
    LayoutIcons(true)
end

-- ---------------------------------------------------------------------
-- State gathering
-- ---------------------------------------------------------------------

local optionsOpen = false
local auraState = {}       -- flask/elixir/food -> { name, icon, expiration }
local raidBuffState = {}   -- buff key -> { name, icon, expiration }
local durabilityPct        -- nil when nothing has durability
local groupClasses = {}    -- CLASS -> count
local isSolo = true        -- not in a party or raid
local missingRaidBuffs = 0

local function FormatTime(seconds)
    seconds = math.max(0, math.floor(seconds + 0.5))
    if seconds >= 3600 then
        return string.format("%d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60)
    end
    return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

-- Remaining seconds, or nil for buffs with no duration.
local function Remaining(expiration)
    if not expiration or expiration == 0 then return nil end
    return math.max(0, expiration - GetTime())
end

local function KeepLonger(slot, name, icon, expiration)
    expiration = expiration or 0
    if not slot.name then
        slot.name, slot.icon, slot.expiration = name, icon, expiration
        return
    end
    -- 0 means it never expires, which beats any timed buff
    if slot.expiration ~= 0 and (expiration == 0 or expiration > slot.expiration) then
        slot.name, slot.icon, slot.expiration = name, icon, expiration
    end
end

local function ScanAuras()
    auraState = { flask = {}, elixir = {}, food = {} }
    raidBuffState = {}
    ForEachPlayerBuff(function(name, icon, _, expirationTime, spellId)
        local cat = ClassifyAura(name, spellId)
        if cat then KeepLonger(auraState[cat], name, icon, expirationTime) end
        local rb = name and RAID_BUFF_BY_NAME[name]
        if rb then
            raidBuffState[rb.key] = raidBuffState[rb.key] or {}
            KeepLonger(raidBuffState[rb.key], name, icon, expirationTime)
        end
    end)
end

local function ScanDurability()
    local lowest, cur, max = nil, 0, 0
    for slot = 1, 18 do
        local c, m = SafeCall(GetInventoryItemDurability, slot)
        if c and m and m > 0 then
            local pct = c / m * 100
            if not lowest or pct < lowest then lowest = pct end
            cur, max = cur + c, max + m
        end
    end
    if not lowest then
        durabilityPct = nil
    elseif db and db.durabilityAverage then
        durabilityPct = cur / max * 100
    else
        durabilityPct = lowest
    end
end

local function AddUnitClass(unit)
    if UnitExists(unit) and (not UnitIsConnected or UnitIsConnected(unit)) then
        local _, class = UnitClass(unit)
        if class then groupClasses[class] = (groupClasses[class] or 0) + 1 end
    end
end

local function ScanGroup()
    groupClasses = {}
    local inRaid = (IsInRaid and IsInRaid()) or ((GetNumRaidMembers and GetNumRaidMembers() or 0) > 0)
    if inRaid then
        local n = (GetNumGroupMembers and GetNumGroupMembers()) or (GetNumRaidMembers and GetNumRaidMembers()) or 0
        for i = 1, n do AddUnitClass("raid" .. i) end
    else
        AddUnitClass("player")
        for i = 1, 4 do AddUnitClass("party" .. i) end
    end
    local members = (GetNumGroupMembers and GetNumGroupMembers())
        or (GetNumPartyMembers and GetNumPartyMembers()) or 0
    isSolo = not inRaid and members == 0
end

-- True if the player knows any rank of the buff's spells. If the client
-- has no way to check, the buff is assumed known.
local function PlayerKnowsBuff(buff)
    local check = IsPlayerSpell or IsSpellKnown
    if not check then return true end
    for _, id in ipairs(buff.spells) do
        if SafeCall(check, id) then return true end
        if IsSpellKnown and SafeCall(IsSpellKnown, id) then return true end
    end
    return false
end

-- Builds the list shown in the hover window and counts what is missing.
local function GetRaidBuffRows()
    local rows, missing = {}, 0
    local paladins = groupClasses.PALADIN or 0
    local blessingsWanted, blessingsHave = 0, 0
    for _, buff in ipairs(RAID_BUFFS) do
        -- Solo, only your own buffs count, and only the ones you've
        -- learned (e.g. no Trueshot Aura on a hunter without the talent).
        -- In a party or raid every buff a class could give is listed.
        if db.raidBuffs[buff.key] and (groupClasses[buff.class] or 0) > 0
            and (not isSolo or PlayerKnowsBuff(buff)) then
            local have = raidBuffState[buff.key]
            rows[#rows + 1] = { buff = buff, have = have }
            if buff.blessing then
                blessingsWanted = blessingsWanted + 1
                if have then blessingsHave = blessingsHave + 1 end
            elseif not have then
                missing = missing + 1
            end
        end
    end
    local expected = math.min(paladins, blessingsWanted)
    missing = missing + math.max(0, expected - blessingsHave)
    return rows, missing
end

local function ZoneAllowsDisplay()
    if db.showWhen == "ALWAYS" then return true end
    local inInstance, instanceType = IsInInstance()
    if not inInstance then return false end
    if db.showWhen == "RAID" then return instanceType == "raid" end
    if db.showWhen == "DUNGEON" then return instanceType == "party" end
    return instanceType == "raid" or instanceType == "party"
end

local function IsWeaponItem(slot)
    local itemID = GetInventoryItemID("player", slot)
    if not itemID then return false end
    local classID = GetItemClassID(itemID)
    return classID == nil or classID == 2 -- 2 = Weapon (unknown counts as weapon)
end

-- Returns: status ("missing"/"low"/"ok"/"none"), seconds left, buff name
local function GetWeaponStatus()
    if not IsWeaponItem(16) then return "none" end
    local hasMH, mhExp, _, _, hasOH, ohExp = SafeCall(GetWeaponEnchantInfo)
    local checkOH = db.checkOffHand and IsWeaponItem(17)
    if not hasMH or (checkOH and not hasOH) then return "missing" end
    local left = (mhExp or 0) / 1000
    if checkOH then left = math.min(left, (ohExp or 0) / 1000) end
    if db.lowTime.weapon > 0 and left > 0 and left <= db.lowTime.weapon * 60 then
        return "low", left
    end
    return "ok", left
end

local function GetBuffStatus(cat)
    local slot = auraState[cat]
    if cat == "elixir" and db.flaskCoversElixir and not (slot and slot.name) then
        slot = auraState.flask
    end
    if not (slot and slot.name) then return "missing" end
    local left = Remaining(slot.expiration)
    if left and db.lowTime[cat] > 0 and left <= db.lowTime[cat] * 60 then
        return "low", left, slot.name
    end
    return "ok", left, slot.name
end

-- ---------------------------------------------------------------------
-- DataBroker / minimap
-- ---------------------------------------------------------------------

local ldb = LibStub and LibStub:GetLibrary("LibDataBroker-1.1", true)
local dbicon = LibStub and LibStub:GetLibrary("LibDBIcon-1.0", true)
local brokerObj
local ToggleOptions = function() end -- defined later

local function AddStatusLine(tooltip, name, status, left, extra)
    if status == "missing" then
        tooltip:AddDoubleLine(name, L.MISSING, 1, 0.82, 0, 1, 0.25, 0.25)
    elseif status == "none" then
        tooltip:AddDoubleLine(name, extra or "-", 1, 0.82, 0, 0.6, 0.6, 0.6)
    else
        local text = extra or L.ACTIVE
        if left then text = text .. " (" .. FormatTime(left) .. ")" end
        if status == "low" then
            tooltip:AddDoubleLine(name, text, 1, 0.82, 0, 1, 0.6, 0.1)
        else
            tooltip:AddDoubleLine(name, text, 1, 0.82, 0, 0.3, 1, 0.3)
        end
    end
end

if ldb then
    brokerObj = ldb:NewDataObject(ADDON_NAME, {
        type = "data source",
        text = "RaidSmart",
        label = "RaidSmart",
        icon = ICON_ADDON,
        OnClick = function() ToggleOptions() end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("RaidSmart")
            if db then
                if db.track.weapon then
                    local s, left = GetWeaponStatus()
                    AddStatusLine(tooltip, L.NAME_WEAPON, s, left, s == "none" and L.NO_WEAPON or nil)
                end
                for _, cat in ipairs({ "flask", "elixir", "food" }) do
                    if db.track[cat] then
                        local s, left, name = GetBuffStatus(cat)
                        AddStatusLine(tooltip, ICON_INFO[cat].name, s, left, name)
                    end
                end
                if db.track.repair and durabilityPct then
                    local low = durabilityPct <= db.durabilityThreshold
                    tooltip:AddDoubleLine(L.NAME_REPAIR, string.format("%d%%", math.floor(durabilityPct)),
                        1, 0.82, 0, low and 1 or 0.3, low and 0.25 or 1, low and 0.25 or 0.3)
                end
                if db.track.buffs then
                    local _, missing = GetRaidBuffRows()
                    if missing > 0 then
                        tooltip:AddDoubleLine(L.NAME_BUFFS, L.MISSING .. ": " .. missing, 1, 0.82, 0, 1, 0.25, 0.25)
                    else
                        tooltip:AddDoubleLine(L.NAME_BUFFS, "OK", 1, 0.82, 0, 0.3, 1, 0.3)
                    end
                end
            end
            tooltip:AddLine(" ")
            tooltip:AddLine(L.TOOLTIP_OPEN_OPTIONS, 1, 1, 1)
        end,
    })
end

local function CreateMinimapButton()
    if not (dbicon and brokerObj) then return end
    if not dbicon:IsRegistered(ADDON_NAME) then
        dbicon:Register(ADDON_NAME, brokerObj, db.minimap)
    end
end

local function ApplyMinimapVisibility()
    if not (dbicon and dbicon:IsRegistered(ADDON_NAME)) then return end
    if db.minimap.hide then dbicon:Hide(ADDON_NAME) else dbicon:Show(ADDON_NAME) end
end

-- ---------------------------------------------------------------------
-- Raid buff hover list (grows up from the top of the Buffs icon)
-- ---------------------------------------------------------------------

local buffList = CreateCompatFrame("Frame", "RaidSmartBuffList", UIParent)
buffList:SetFrameStrata("TOOLTIP")
buffList:Hide()
local buffListBg = buffList:CreateTexture(nil, "BACKGROUND")
buffListBg:SetAllPoints(buffList)
SetSolidColor(buffListBg, 0, 0, 0, 0.8)
if buffList.SetBackdrop then
    buffList:SetBackdrop({
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    buffList:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
end

local buffListTitle = buffList:CreateFontString(nil, "OVERLAY", "GameFontNormal")
buffListTitle:SetPoint("TOPLEFT", 8, -8)
buffListTitle:SetText(L.NAME_BUFFS)

local buffListRows = {}
local ROW_HEIGHT = 18

local buffListHint = buffList:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
buffListHint:SetPoint("BOTTOMLEFT", 8, 8)
buffListHint:SetJustifyH("LEFT")

local function GetBuffListRow(i)
    local row = buffListRows[i]
    if row then return row end
    row = CreateFrame("Frame", nil, buffList)
    row:SetHeight(ROW_HEIGHT)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(16, 16)
    row.icon:SetPoint("LEFT", 0, 0)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.text:SetJustifyH("LEFT")
    buffListRows[i] = row
    return row
end

local function RefreshBuffList()
    local rows = GetRaidBuffRows()
    local width = math.max(160, (buffListTitle:GetStringWidth() or 0) + 16)
    for i, data in ipairs(rows) do
        local row = GetBuffListRow(i)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", buffList, "TOPLEFT", 8, -28 - (i - 1) * ROW_HEIGHT)
        local have = data.have
        if have then
            row.icon:SetTexture(have.icon or data.buff.icon)
            row.icon:SetDesaturated(false)
            row.icon:SetVertexColor(1, 1, 1)
            local left = Remaining(have.expiration)
            local text = have.name
            if left then text = text .. " (" .. FormatTime(left) .. ")" end
            row.text:SetText(text)
            row.text:SetTextColor(1, 1, 1)
        else
            row.icon:SetTexture(data.buff.icon)
            row.icon:SetDesaturated(true)
            row.icon:SetVertexColor(0.6, 0.6, 0.6)
            row.text:SetText(data.buff.label)
            row.text:SetTextColor(0.5, 0.5, 0.5)
        end
        row:SetWidth(22 + (row.text:GetStringWidth() or 0))
        width = math.max(width, 16 + 22 + (row.text:GetStringWidth() or 0))
        row:Show()
    end
    for i = #rows + 1, #buffListRows do buffListRows[i]:Hide() end

    local count = #rows
    if count == 0 then
        local row = GetBuffListRow(1)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", buffList, "TOPLEFT", 8, -28)
        row.icon:SetTexture(nil)
        row.text:SetText(L.NO_GROUP_BUFFS)
        row.text:SetTextColor(0.6, 0.6, 0.6)
        width = math.max(width, 16 + 22 + (row.text:GetStringWidth() or 0))
        row:Show()
        count = 1
    end
    -- Footer: how to cast your own buffs (only if you have any).
    local _, class = UnitClass("player")
    local canCast = false
    for _, buff in ipairs(RAID_BUFFS) do
        if buff.class == class and PlayerKnowsBuff(buff) then canCast = true break end
    end
    local extra = 0
    if canCast then
        buffListHint:SetText(L.TOOLTIP_CLICK_CAST)
        buffListHint:Show()
        width = math.max(width, (buffListHint:GetStringWidth() or 0) + 16)
        extra = (buffListHint:GetStringHeight() or 12) + 4
    else
        buffListHint:Hide()
    end
    buffList:SetSize(width, 36 + count * ROW_HEIGHT + extra)
end

local buffListElapsed = 0
buffList:SetScript("OnUpdate", function(self, elapsed)
    buffListElapsed = buffListElapsed + elapsed
    if buffListElapsed >= 0.2 then
        buffListElapsed = 0
        RefreshBuffList()
    end
end)

local buffIcon = icons.buffs
buffIcon:EnableMouse(true)
buffIcon:SetScript("OnEnter", function(self)
    RefreshBuffList()
    buffList:ClearAllPoints()
    buffList:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, LabelSpace() + 4)
    buffList:Show()
end)
buffIcon:SetScript("OnLeave", function()
    buffList:Hide()
end)

-- ---------------------------------------------------------------------
-- Picker: left-click Flask / Elixir / Food / Weapon to use something
-- from your bags, or Buffs to cast one of your own class buffs.
-- Using items and casting spells needs Blizzard's secure buttons, which
-- can't be set up in combat, so the picker only opens out of combat.
-- ---------------------------------------------------------------------

-- Weapon enhancement items (sharpening stones, weightstones, oils, poisons).
local WEAPON_ITEMS = ToSet({
    2862, 2863, 2871, 7964, 12404, 18262, 23122,        -- sharpening stones
    3239, 3240, 3241, 7965, 12643,                      -- weightstones
    20744, 20746, 20750, 20749, 23123,                  -- wizard oils
    20745, 20747, 20748,                                -- mana oils
    3824, 3829,                                         -- shadow / frost oil
    6947, 6949, 6950, 8926, 8927, 8928,                 -- instant poison
    2892, 2893, 8984, 8985, 20844,                      -- deadly poison
    3775, 3776,                                         -- crippling poison
    5237, 6951, 9186,                                   -- mind-numbing poison
    10918, 10920, 10921, 10922,                         -- wound poison
    23528, 23529, 28420, 28421, 22521, 22522,           -- TBC stones / oils
})

-- Buff foods, used when the tooltip check can't tell (item not cached).
local FOOD_ITEMS = ToSet({
    13931, 13928, 18254, 21023, 20452, 13935, 13934, 12218, 12216, 13927,
    13929, 18045, 21217, 3728, 21072, 12210, 12215, 12213, 12214, 12212,
    13851, 6038, 4457, 3729, 3726, 3727, 5527, 3666, 3664, 1017, 3663,
    3665, 3662, 5479, 5480, 2683, 2684, 2687, 2680, 724, 5476, 3220,
    2888, 5525, 5474, 5477, 5472, 12209, 12224, 17222, 7228, 6888, 6890,
})

local GetContainerNumSlotsCompat = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
local function ContainerItem(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local info = SafeCall(C_Container.GetContainerItemInfo, bag, slot)
        if type(info) == "table" then
            return info.itemID, info.iconFileID, info.stackCount, info.hyperlink
        end
        return nil
    end
    if GetContainerItemInfo then
        local icon, count, _, _, _, _, link, _, _, itemID = SafeCall(GetContainerItemInfo, bag, slot)
        if not itemID and link then itemID = tonumber(link:match("item:(%d+)")) end
        return itemID, icon, count, link
    end
end

local function ItemSpellID(itemID)
    local fn = (C_Item and C_Item.GetItemSpell) or GetItemSpell
    if not fn then return nil end
    local spellName, spellID = SafeCall(fn, itemID)
    return spellID, spellName
end

-- Tooltip text of a bag item, lower-cased, for the Well Fed check.
local scanTip
local function BagItemTooltipText(bag, slot)
    if C_TooltipInfo and C_TooltipInfo.GetBagItem then
        local data = SafeCall(C_TooltipInfo.GetBagItem, bag, slot)
        if type(data) == "table" and data.lines then
            local parts = {}
            for _, line in ipairs(data.lines) do
                if line.leftText then parts[#parts + 1] = line.leftText end
            end
            return string.lower(table.concat(parts, "\n"))
        end
    end
    if not scanTip then
        scanTip = CreateFrame("GameTooltip", "RaidSmartScanTooltip", UIParent, "GameTooltipTemplate")
    end
    scanTip:SetOwner(UIParent, "ANCHOR_NONE")
    scanTip:ClearLines()
    SafeCall(scanTip.SetBagItem, scanTip, bag, slot)
    local parts = {}
    for i = 1, scanTip:NumLines() do
        local fs = GetGlobal("RaidSmartScanTooltipTextLeft" .. i)
        local text = fs and fs:GetText()
        if text then parts[#parts + 1] = text end
    end
    scanTip:Hide()
    return string.lower(table.concat(parts, "\n"))
end

local itemKindCache = {}
local function ItemKind(itemID, bag, slot)
    local cached = itemKindCache[itemID]
    if cached ~= nil then return cached or nil end
    local kind
    if WEAPON_ITEMS[itemID] then
        kind = "weapon"
    else
        local spellID, spellName = ItemSpellID(itemID)
        if spellID and FLASK_SPELLS[spellID] then
            kind = "flask"
        elseif spellID and ELIXIR_SPELLS[spellID] then
            kind = "elixir"
        elseif spellName and HasWord(spellName, FLASK_WORDS) then
            kind = "flask"
        elseif spellName and HasWord(spellName, ELIXIR_WORDS) then
            kind = "elixir"
        elseif FOOD_ITEMS[itemID] then
            kind = "food"
        elseif GetItemClassID(itemID) == 0 then
            -- Consumable: buff food says "well fed" in its tooltip.
            local text = BagItemTooltipText(bag, slot)
            if text ~= "" then
                for name in pairs(WELL_FED_NAMES) do
                    if string.find(text, string.lower(name), 1, true) then kind = "food" break end
                end
            else
                return nil -- tooltip not ready yet; don't cache
            end
        end
    end
    itemKindCache[itemID] = kind or false
    return kind
end

local function ItemDisplayName(itemID, link)
    local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local name = fn and SafeCall(fn, itemID)
    if name then return name end
    return link and link:match("%[(.-)%]") or ("item:" .. itemID)
end

-- Items of one kind in the bags: { itemID, icon, count, name }, by name.
local function FindBagItems(kind)
    local found, order = {}, {}
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        local slots = tonumber(SafeCall(GetContainerNumSlotsCompat, bag)) or 0
        for slot = 1, slots do
            local itemID, icon, count, link = ContainerItem(bag, slot)
            if itemID and ItemKind(itemID, bag, slot) == kind then
                local entry = found[itemID]
                if not entry then
                    entry = { itemID = itemID, icon = icon, count = 0, name = ItemDisplayName(itemID, link) }
                    found[itemID] = entry
                    order[#order + 1] = entry
                end
                entry.count = entry.count + (count or 1)
            end
        end
    end
    table.sort(order, function(a, b) return a.name < b.name end)
    return order
end

-- Your own class buffs that you know: { spellID, name, icon }.
local function FindCastableBuffs()
    local _, class = UnitClass("player")
    local list = {}
    for _, buff in ipairs(RAID_BUFFS) do
        if buff.class == class then
            for _, id in ipairs(buff.spells) do
                local known = (IsPlayerSpell and SafeCall(IsPlayerSpell, id))
                    or (IsSpellKnown and SafeCall(IsSpellKnown, id))
                if known then
                    local name, icon = GetSpellNameAndIcon(id)
                    name = name or SPELL_NAMES[id]
                    if name then list[#list + 1] = { spellID = id, name = name, icon = icon or buff.icon } end
                end
            end
        end
    end
    return list
end

local picker = CreateCompatFrame("Frame", "RaidSmartPicker", UIParent)
picker:SetFrameStrata("DIALOG")
picker:SetClampedToScreen(true)
picker:EnableMouse(true)
picker:Hide()
do
    local bg = picker:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(picker)
    SetSolidColor(bg, 0, 0, 0, 0.85)
    if picker.SetBackdrop then
        picker:SetBackdrop({
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        picker:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
    end
end
local pickerTitle = picker:CreateFontString(nil, "OVERLAY", "GameFontNormal")
pickerTitle:SetPoint("TOPLEFT", 8, -8)
local pickerHint = picker:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
pickerHint:SetJustifyH("LEFT")

local PICKER_ROW = 22
local pickerRows = {}

local function UseOnKeyDown()
    local v = GetCVar and SafeCall(GetCVar, "ActionButtonUseKeyDown")
    return v == "1"
end

local function GetPickerRow(i)
    local row = pickerRows[i]
    if row then return row end
    row = CreateFrame("Button", "RaidSmartPickerRow" .. i, picker, "SecureActionButtonTemplate")
    row:SetHeight(PICKER_ROW)
    row:RegisterForClicks("AnyUp", "AnyDown")
    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(row)
    SetSolidColor(hl, 1, 1, 1, 0.15)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(18, 18)
    row.icon:SetPoint("LEFT", 2, 0)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.text:SetJustifyH("LEFT")
    row.count = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.count:SetPoint("RIGHT", -4, 0)
    -- Close once the item / spell has gone off (on the press or release,
    -- whichever the game uses for actions).
    row:HookScript("PostClick", function(_, _, down)
        if (down and true or false) == UseOnKeyDown() and not InCombatLockdown() then
            picker:Hide()
        end
    end)
    pickerRows[i] = row
    return row
end

local function ClearRowAttributes(row)
    for _, attr in ipairs({ "type", "type1", "type2", "item", "spell", "unit", "macrotext", "macrotext1", "macrotext2" }) do
        row:SetAttribute(attr, nil)
    end
end

local pickerKind
local function ShowPicker(kind, anchor)
    if InCombatLockdown() then
        Chat(L.MSG_IN_COMBAT)
        return
    end
    if picker:IsShown() and pickerKind == kind then
        picker:Hide()
        return
    end

    local entries
    if kind == "buffs" then
        entries = FindCastableBuffs()
    else
        entries = FindBagItems(kind)
    end
    if #entries == 0 then
        picker:Hide()
        Chat(L["MSG_NONE_" .. string.upper(kind)])
        return
    end

    pickerKind = kind
    pickerTitle:SetText(ICON_INFO[kind].name)
    local offHand = kind == "weapon" and IsWeaponItem(17)
    local width = math.max(160, (pickerTitle:GetStringWidth() or 0) + 16)
    local top = -28
    for i, e in ipairs(entries) do
        local row = GetPickerRow(i)
        ClearRowAttributes(row)
        if kind == "buffs" then
            row:SetAttribute("type", "spell")
            row:SetAttribute("spell", e.name)
            row:SetAttribute("unit", "player")
            row.count:SetText("")
        elseif kind == "weapon" then
            -- Left-click: main hand. Right-click: off-hand (if it's a weapon).
            row:SetAttribute("type1", "macro")
            row:SetAttribute("macrotext1", "/use item:" .. e.itemID .. "\n/use 16")
            if offHand then
                row:SetAttribute("type2", "macro")
                row:SetAttribute("macrotext2", "/use item:" .. e.itemID .. "\n/use 17")
            end
            row.count:SetText(e.count)
        else
            row:SetAttribute("type", "item")
            row:SetAttribute("item", "item:" .. e.itemID)
            row.count:SetText(e.count)
        end
        row.icon:SetTexture(e.icon)
        row.text:SetText(e.name)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", picker, "TOPLEFT", 6, top - (i - 1) * PICKER_ROW)
        row:SetPoint("RIGHT", picker, "RIGHT", -6, 0)
        width = math.max(width, 18 + 6 + (row.text:GetStringWidth() or 0) + 40 + 12)
        row:Show()
    end
    for i = #entries + 1, #pickerRows do
        ClearRowAttributes(pickerRows[i])
        pickerRows[i]:Hide()
    end

    local height = 36 + #entries * PICKER_ROW
    if offHand then
        pickerHint:SetText(L.PICKER_WEAPON_HINT)
        pickerHint:ClearAllPoints()
        pickerHint:SetPoint("TOPLEFT", picker, "TOPLEFT", 8, top - #entries * PICKER_ROW - 4)
        pickerHint:SetWidth(width - 16)
        pickerHint:Show()
        height = height + (pickerHint:GetStringHeight() or 12) + 6
    else
        pickerHint:Hide()
    end
    picker:SetSize(width, height)
    -- Placed on the screen above the icon, NOT attached to the icon: the
    -- picker holds protected (secure) buttons, and anything they are
    -- attached to becomes locked in combat, which would stop the icon row
    -- from updating mid-fight.
    local scale = (anchor:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
    local cx, top = anchor:GetCenter(), anchor:GetTop()
    picker:ClearAllPoints()
    if cx and top then
        picker:SetPoint("BOTTOM", UIParent, "BOTTOMLEFT", cx * scale, (top + LabelSpace() + 4) * scale)
    else
        picker:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    picker:Show()
end

local function RefreshOpenPicker()
    if picker:IsShown() and not InCombatLockdown() and pickerKind then
        local kind, anchor = pickerKind, icons[pickerKind]
        pickerKind = nil
        ShowPicker(kind, anchor)
    end
end

if UISpecialFrames then table.insert(UISpecialFrames, "RaidSmartPicker") end

-- Clicks on the icons.
local CLICKABLE = { flask = true, elixir = true, food = true, weapon = true, buffs = true }
for key in pairs(CLICKABLE) do
    local b = icons[key]
    b:EnableMouse(true)
    b:RegisterForClicks("LeftButtonUp")
    b:SetScript("OnClick", function(self, button)
        if button ~= "LeftButton" or self.dragging then return end
        buffList:Hide()
        ShowPicker(key, self)
    end)
end

-- The Buffs hover list stays out of the way while the picker is open:
-- it closes as soon as the Buffs icon is pressed, and can't come back
-- until the picker is closed.
buffIcon:HookScript("OnMouseDown", function() buffList:Hide() end)
picker:HookScript("OnShow", function() buffList:Hide() end)
buffList:HookScript("OnShow", function(self)
    if picker:IsShown() then self:Hide() end
end)
buffList:HookScript("OnUpdate", function(self)
    if picker:IsShown() then self:Hide() end
end)
buffIcon:SetScript("OnEnter", function(self)
    if picker:IsShown() then return end
    RefreshBuffList()
    buffList:ClearAllPoints()
    buffList:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, LabelSpace() + 4)
    buffList:Show()
end)

-- ---------------------------------------------------------------------
-- Automatic repair at a vendor (repairs every item). Can ask first with
-- a popup that looks like the game's (and SimpleAmmoCount's) question
-- popups. It is RaidSmart's own window: Blizzard's popup system is never
-- written to, because addon writes there can taint the game's UI and
-- block things like using items from the bags. It always sits below any
-- game popup that is showing, such as SimpleAmmoCount's Thrown weapon
-- question.
-- ---------------------------------------------------------------------

-- Money with the g, s and c letters in the game's coin colors (same
-- format as SimpleAmmoCount).
local GOLD_LETTER = "|cffffd700g|r"
local SILVER_LETTER = "|cffc7c7cfs|r"
local COPPER_LETTER = "|cffeda55fc|r"
local function FormatMoney(copper)
    copper = math.max(0, math.floor(tonumber(copper) or 0))
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    if g > 0 then return g .. GOLD_LETTER .. " " .. s .. SILVER_LETTER .. " " .. c .. COPPER_LETTER end
    if s > 0 then return s .. SILVER_LETTER .. " " .. c .. COPPER_LETTER end
    return c .. COPPER_LETTER
end

local SAC_POPUP = "SIMPLEAMMOCOUNT_REPAIR_THROWN"

local function IsSimpleAmmoCountLoaded()
    local fn = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    return fn and SafeCall(fn, "SimpleAmmoCount") and true or false
end

-- Reads (never changes) the game's popups.
local function GamePopups()
    local list = {}
    for i = 1, (STATICPOPUP_NUMDIALOGS or 4) do
        local f = GetGlobal("StaticPopup" .. i)
        if f and f:IsShown() then list[#list + 1] = f end
    end
    return list
end

local function IsGamePopupShown(which)
    for _, f in ipairs(GamePopups()) do
        if f.which == which then return true end
    end
    return false
end

local merchantOpen = false

local function RepairCost()
    local cost, canRepair = SafeCall(GetRepairAllCost)
    cost = tonumber(cost) or 0
    return cost, (canRepair and cost > 0)
end

local function DoRepairAll()
    if not merchantOpen then return end
    local cost, canRepair = RepairCost()
    if not canRepair then return end
    if (tonumber(SafeCall(GetMoney)) or 0) < cost then
        Chat(string.format(L.MSG_REPAIR_NO_MONEY, FormatMoney(cost)))
        return
    end
    SafeCall(RepairAllItems)
    Chat(string.format(L.MSG_REPAIRED, FormatMoney(cost)))
end

local function PopupText(cost)
    local text = L.REPAIR_ALL_QUESTION .. "\n\n"
    if durabilityPct then
        text = text .. string.format(L.REPAIR_ALL_DURABILITY, math.floor(durabilityPct)) .. "\n"
    end
    return text .. string.format(L.REPAIR_ALL_COST, FormatMoney(cost))
end

-- The popup window
local POPUP_WIDTH = 320
local repairPopup = CreateCompatFrame("Frame", "RaidSmartRepairPopup", UIParent)
repairPopup:SetWidth(POPUP_WIDTH)
repairPopup:SetFrameStrata("DIALOG")
repairPopup:SetToplevel(true)
repairPopup:SetClampedToScreen(true)
repairPopup:EnableMouse(true)
repairPopup:Hide()
if repairPopup.SetBackdrop then
    repairPopup:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
else
    local bg = repairPopup:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(repairPopup)
    SetSolidColor(bg, 0, 0, 0, 0.85)
end

local repairPopupText = repairPopup:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
repairPopupText:SetPoint("TOP", 0, -16)
repairPopupText:SetWidth(POPUP_WIDTH - 40)
repairPopupText:SetJustifyH("CENTER")

local repairYes = CreateFrame("Button", nil, repairPopup, "UIPanelButtonTemplate")
repairYes:SetSize(120, 22)
repairYes:SetPoint("BOTTOMRIGHT", repairPopup, "BOTTOM", -6, 16)
repairYes:SetText(YES or "Yes")
local repairNo = CreateFrame("Button", nil, repairPopup, "UIPanelButtonTemplate")
repairNo:SetSize(120, 22)
repairNo:SetPoint("BOTTOMLEFT", repairPopup, "BOTTOM", 6, 16)
repairNo:SetText(NO or "No")

repairYes:SetScript("OnClick", function()
    repairPopup:Hide()
    DoRepairAll()
end)
repairNo:SetScript("OnClick", function() repairPopup:Hide() end)
if UISpecialFrames then table.insert(UISpecialFrames, "RaidSmartRepairPopup") end

local function SetPopupCost(cost)
    repairPopup.cost = cost
    repairPopupText:SetText(PopupText(cost))
    repairPopup:SetHeight((repairPopupText:GetStringHeight() or 40) + 16 + 16 + 22 + 16)
end

-- Below the lowest game popup that is showing, otherwise where the
-- game's first popup would be.
local function PlacePopup()
    local lowest, lowestBottom
    for _, f in ipairs(GamePopups()) do
        local bottom = f:GetBottom()
        if bottom and (not lowestBottom or bottom < lowestBottom) then
            lowest, lowestBottom = f, bottom
        end
    end
    if lowest == repairPopup.anchor and repairPopup.placed then return end
    repairPopup.anchor, repairPopup.placed = lowest, true
    repairPopup:ClearAllPoints()
    if lowest then
        repairPopup:SetPoint("TOP", lowest, "BOTTOM", 0, 0)
    else
        repairPopup:SetPoint("TOP", UIParent, "TOP", 0, -135)
    end
end

-- While the popup is up: stay below the game's popups, keep the cost
-- current (e.g. after SimpleAmmoCount repaired the Thrown weapon), and
-- close if there is nothing left to repair.
local popupElapsed = 0
repairPopup:SetScript("OnUpdate", function(self, elapsed)
    popupElapsed = popupElapsed + elapsed
    if popupElapsed < 0.1 then return end
    popupElapsed = 0
    if not merchantOpen then self:Hide() return end
    local cost, canRepair = RepairCost()
    if not canRepair then self:Hide() return end
    if cost ~= self.cost then SetPopupCost(cost) end
    PlacePopup()
end)

local function ShowRepairPopup(cost)
    SetPopupCost(cost)
    repairPopup.placed = false
    PlacePopup()
    repairPopup:Show()
end

-- Returns false to try again (repair cost not readable yet).
local function RunAutoRepair(lastTry)
    if not (db and db.repair.enabled) or not merchantOpen then return end
    if not SafeCall(CanMerchantRepair) then return end
    local cost, canRepair = RepairCost()
    if not canRepair then
        if lastTry then return end
        return false
    end
    local limit = (tonumber(db.repair.limit) or 0) * 10000
    if limit > 0 and cost > limit then
        Chat(string.format(L.MSG_REPAIR_OVER_LIMIT, FormatMoney(cost), FormatMoney(limit)))
        return
    end
    if (tonumber(SafeCall(GetMoney)) or 0) < cost then
        Chat(string.format(L.MSG_REPAIR_NO_MONEY, FormatMoney(cost)))
        return
    end
    if db.repair.ask then
        ShowRepairPopup(cost)
    else
        DoRepairAll()
    end
end

-- True when SimpleAmmoCount is about to ask its Thrown weapon question:
-- its option is on and an equipped Thrown weapon is damaged.
local function SimpleAmmoCountWillAsk()
    if not IsSimpleAmmoCountLoaded() then return false end
    local sacDB = GetGlobal("SimpleAmmoCountDB")
    if not (type(sacDB) == "table" and sacDB.thrownRepairEnabled) then return false end
    local itemID = GetInventoryItemID("player", 18)
    if not itemID then return false end
    local fn = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local _, _, _, _, _, classID, subclassID = SafeCall(fn, itemID)
    if classID ~= 2 or subclassID ~= 16 then return false end -- 16 = Thrown
    local current, maximum = SafeCall(GetInventoryItemDurability, 18)
    current, maximum = tonumber(current), tonumber(maximum)
    return current and maximum and maximum > 0 and current < maximum or false
end

-- After the vendor opens, ask right away. If SimpleAmmoCount is about to
-- ask about the Thrown weapon, wait for its question (it comes a moment
-- later) so ours appears below it; give up waiting after 1.7 seconds.
local SAC_WAIT = 1.7
local REPAIR_TRIES = 10
local repairDelay = CreateFrame("Frame")
repairDelay:Hide()
repairDelay:SetScript("OnUpdate", function(self, elapsed)
    self.elapsed = self.elapsed + elapsed
    if self.waitForSac then
        if self.elapsed < SAC_WAIT and not IsGamePopupShown(SAC_POPUP) then return end
        self.waitForSac = false
        self.next = self.elapsed
    end
    if self.elapsed < self.next then return end
    self.tries = self.tries + 1
    if RunAutoRepair(self.tries >= REPAIR_TRIES) == false then
        self.next = self.elapsed + 0.1
    else
        self:Hide()
    end
end)

local function OnMerchantShow()
    merchantOpen = true
    if not (db and db.repair.enabled) then return end
    repairDelay.elapsed, repairDelay.tries = 0, 0
    repairDelay.waitForSac = SimpleAmmoCountWillAsk()
    repairDelay.next = 0
    repairDelay:Show()
end

local function OnMerchantClosed()
    merchantOpen = false
    repairDelay:Hide()
    repairPopup:Hide()
end

-- ---------------------------------------------------------------------
-- Main update
-- ---------------------------------------------------------------------

local brokerIssues
local function SetIcon(key, wanted, text)
    local b = icons[key]
    b.wanted = wanted and true or false
    if wanted then b.value:SetText(text or "") end
end

local function UpdateDisplay()
    if not db then return end
    local preview = optionsOpen or not db.locked
    local allowed = preview or ZoneAllowsDisplay()
    local issues = 0

    -- Weapon enhancement
    do
        local show, text = false, nil
        if db.track.weapon then
            local status, left = GetWeaponStatus()
            if status == "missing" then
                show = true
            elseif status == "low" then
                show, text = true, FormatTime(left)
            end
            if show then issues = issues + 1 end
        end
        SetIcon("weapon", db.track.weapon and (preview or (allowed and show)), text)
    end

    -- Flask, elixir, food
    for _, cat in ipairs({ "flask", "elixir", "food" }) do
        local show, text = false, nil
        if db.track[cat] then
            local status, left = GetBuffStatus(cat)
            if status == "missing" then
                show = true
            elseif status == "low" then
                show, text = true, FormatTime(left)
            end
            if show then issues = issues + 1 end
        end
        if preview and db.track[cat] and not show and cat == "food" then text = "1:35" end
        SetIcon(cat, db.track[cat] and (preview or (allowed and show)), text)
    end

    -- Durability
    do
        local show, text = false, nil
        if db.track.repair and durabilityPct then
            text = string.format("%d%%", math.floor(durabilityPct))
            show = durabilityPct <= db.durabilityThreshold
            if show then issues = issues + 1 end
        end
        if preview and db.track.repair and not text then text = "36%" end
        SetIcon("repair", db.track.repair and (preview or (allowed and show)), text)
    end

    -- Raid buffs
    do
        local show, text = false, nil
        if db.track.buffs then
            local _, missing = GetRaidBuffRows()
            missingRaidBuffs = missing
            if missing > 0 then
                show, text = true, tostring(missing)
                issues = issues + 1
            elseif db.raidBuffsAlways then
                show = true
            end
        end
        SetIcon("buffs", db.track.buffs and (preview or (allowed and show)), text)
    end

    LayoutIcons()

    if brokerObj and brokerIssues ~= issues then
        brokerIssues = issues
        brokerObj.text = (issues > 0) and ("RaidSmart |cffff4040(" .. issues .. ")|r") or "RaidSmart"
    end
end

local tickElapsed = 0
holder:SetScript("OnUpdate", function(_, elapsed)
    tickElapsed = tickElapsed + elapsed
    if tickElapsed >= 0.1 then
        tickElapsed = 0
        UpdateDisplay()
    end
end)

local function ApplyLockState()
    local unlocked = not db.locked
    local independent = IsIndependent()
    holder:EnableMouse(unlocked and not independent)
    moverBg:SetShown(unlocked and not independent)
    moverText:SetShown(unlocked and not independent)
    for _, key in ipairs(ORDER) do
        local b = icons[key]
        if not CLICKABLE[key] then b:EnableMouse(unlocked) end
        b.moverBg:SetShown(unlocked and independent)
    end
    UpdateDisplay()
end

local function SetMoveMode(mode)
    if mode == db.moveMode then return end
    if mode == "INDEPENDENT" then
        -- Start each icon where it sits in the line right now.
        SetIconPointsFromRow()
    end
    db.moveMode = mode
    LayoutIcons(true)
    ApplyLockState()
end

local function SetLocked(state)
    db.locked = state and true or false
    ApplyLockState()
end

local function ApplyAppearance()
    ApplyIconFonts()
    LayoutIcons(true)
    UpdateDisplay()
end

-- ---------------------------------------------------------------------
-- Options window
-- ---------------------------------------------------------------------

local PANEL_WIDTH, PANEL_HEIGHT = 540, 520
local optionsPanel = CreateCompatFrame("Frame", "RaidSmartOptionsPanel", UIParent)
optionsPanel:SetSize(PANEL_WIDTH, PANEL_HEIGHT)
optionsPanel:Hide()
if UISpecialFrames then table.insert(UISpecialFrames, "RaidSmartOptionsPanel") end

local CONTENT_TOP_OFFSET = -82
local function CreateTabContentFrame()
    local f = CreateFrame("Frame", nil, optionsPanel)
    f:SetPoint("TOPLEFT", optionsPanel, "TOPLEFT", 0, CONTENT_TOP_OFFSET)
    f:SetPoint("BOTTOMRIGHT", optionsPanel, "BOTTOMRIGHT", 0, 30)
    f:Hide()
    return f
end

local generalTab = CreateTabContentFrame()
local trackingTab = CreateTabContentFrame()
local raidTab = CreateTabContentFrame()
local repairTab = CreateTabContentFrame()
local tabFrames = { generalTab, trackingTab, raidTab, repairTab }
local tabButtons = {}

local function SelectTab(index)
    for i, f in ipairs(tabFrames) do
        if i == index then
            f:Show()
            tabButtons[i]:Disable()
        else
            f:Hide()
            tabButtons[i]:Enable()
        end
    end
end

local widgetCount = 0
local function NextName(kind)
    widgetCount = widgetCount + 1
    return "RaidSmart" .. kind .. widgetCount
end

local function MakeCheck(parent, text, point, rel, relPoint, x, y, onClick)
    local cb = CreateFrame("CheckButton", NextName("Check"), parent, "UICheckButtonTemplate")
    cb:SetPoint(point, rel, relPoint, x, y)
    local label = cb.Text or cb.text or GetGlobal(cb:GetName() .. "Text")
    if label then label:SetText(text) end
    cb:SetScript("OnClick", function(self) onClick(self:GetChecked() and true or false) end)
    return cb
end

-- Radio group made of check buttons. values = { {value, text}, ... }
local function MakeRadioGroup(parent, title, values, point, rel, relPoint, x, y, getValue, setValue)
    local header = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header:SetPoint(point, rel, relPoint, x, y)
    header:SetText(title)
    local buttons = {}
    local prev = header
    local function Refresh()
        local current = getValue()
        for _, btn in ipairs(buttons) do btn:SetChecked(btn.value == current) end
    end
    for i, v in ipairs(values) do
        local cb = MakeCheck(parent, v[2], "TOPLEFT", prev, "BOTTOMLEFT", (i == 1) and -2 or 0, (i == 1) and -2 or 4, function()
            setValue(v[1])
            Refresh()
        end)
        cb.value = v[1]
        buttons[#buttons + 1] = cb
        prev = cb
    end
    return { Refresh = Refresh, last = prev }
end

local function MakeSlider(parent, title, minV, maxV, width, point, rel, relPoint, x, y, formatValue, getValue, setValue)
    local name = NextName("Slider")
    local s = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    s:SetPoint(point, rel, relPoint, x, y)
    s:SetWidth(width)
    s:SetMinMaxValues(minV, maxV)
    s:SetValueStep(1)
    if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
    local low = s.Low or GetGlobal(name .. "Low")
    local high = s.High or GetGlobal(name .. "High")
    local text = s.Text or GetGlobal(name .. "Text")
    if low then low:SetText(tostring(minV)) end
    if high then high:SetText(tostring(maxV)) end
    if text then text:SetText(title) end
    local valueText = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    valueText:SetPoint("TOP", s, "BOTTOM", 0, -4)
    s.valueText = valueText
    s:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)
        valueText:SetText(formatValue(value))
        if self.refreshing then return end
        setValue(value)
    end)
    s.Refresh = function()
        s.refreshing = true
        s:SetValue(getValue())
        valueText:SetText(formatValue(getValue()))
        s.refreshing = false
    end
    return s
end

local refreshers = {}
local function AddRefresher(fn) refreshers[#refreshers + 1] = fn end

local function BuildTabButtons()
    local labels = { L.TAB_GENERAL, L.TAB_TRACKING, L.TAB_RAIDBUFFS, L.TAB_REPAIR }
    local prev
    for i, label in ipairs(labels) do
        local btn = CreateFrame("Button", nil, optionsPanel, "UIPanelButtonTemplate")
        btn:SetHeight(22)
        btn:SetText(label)
        local fs = btn:GetFontString()
        btn:SetWidth(math.max(90, math.ceil((fs and fs:GetStringWidth() or 60) + 24)))
        if prev then
            btn:SetPoint("LEFT", prev, "RIGHT", 4, 0)
        else
            btn:SetPoint("TOPLEFT", 16, -48)
        end
        btn:SetScript("OnClick", function() SelectTab(i) end)
        tabButtons[i] = btn
        prev = btn
    end
end

local function BuildGeneralTab()
    local f = generalTab

    local lock = MakeCheck(f, L.OPT_LOCK, "TOPLEFT", f, "TOPLEFT", 16, -8, function(v) SetLocked(v) end)
    local labels = MakeCheck(f, L.OPT_LABELS, "TOPLEFT", lock, "BOTTOMLEFT", 0, 2, function(v)
        db.showLabels = v
        ApplyAppearance()
    end)
    local minimap = MakeCheck(f, L.OPT_MINIMAP, "TOPLEFT", labels, "BOTTOMLEFT", 0, 2, function(v)
        db.minimap.hide = not v
        ApplyMinimapVisibility()
    end)

    local showWhen = MakeRadioGroup(f, L.OPT_SHOW_WHEN, {
        { "ALWAYS", L.OPT_SHOW_ALWAYS },
        { "INSTANCE", L.OPT_SHOW_INSTANCE },
        { "RAID", L.OPT_SHOW_RAID },
        { "DUNGEON", L.OPT_SHOW_DUNGEON },
    }, "TOPLEFT", minimap, "BOTTOMLEFT", 4, -14,
        function() return db.showWhen end,
        function(v) db.showWhen = v; UpdateDisplay() end)

    local movement = MakeRadioGroup(f, L.OPT_MOVE_MODE, {
        { "GROUP", L.OPT_MOVE_GROUP },
        { "INDEPENDENT", L.OPT_MOVE_INDEPENDENT },
    }, "TOPLEFT", showWhen.last, "BOTTOMLEFT", 2, -14,
        function() return db.moveMode end,
        function(v) SetMoveMode(v) end)

    local size = MakeSlider(f, L.OPT_ICON_SIZE, 24, 80, 200, "TOPLEFT", f, "TOPLEFT", 300, -24,
        function(v) return string.format(L.OPT_CURRENT, v) end,
        function() return db.iconSize end,
        function(v) db.iconSize = v; ApplyAppearance() end)

    local spacing = MakeSlider(f, L.OPT_SPACING, 0, 30, 200, "TOPLEFT", size, "BOTTOMLEFT", 0, -40,
        function(v) return string.format(L.OPT_CURRENT, v) end,
        function() return db.spacing end,
        function(v) db.spacing = v; ApplyAppearance() end)

    local align = MakeRadioGroup(f, L.OPT_ALIGN, {
        { "LEFT", L.OPT_ALIGN_LEFT },
        { "CENTER", L.OPT_ALIGN_CENTER },
        { "RIGHT", L.OPT_ALIGN_RIGHT },
    }, "TOPLEFT", spacing, "BOTTOMLEFT", -4, -34,
        function() return db.align end,
        function(v) db.align = v; LayoutIcons(true) end)

    local reset = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    reset:SetSize(140, 22)
    reset:SetPoint("TOPLEFT", align.last, "BOTTOMLEFT", 4, -10)
    reset:SetText(L.OPT_RESET_POS)
    reset:SetScript("OnClick", function() ResetPositions() end)

    local tip = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    tip:SetPoint("TOPLEFT", reset, "BOTTOMLEFT", 0, -16)
    tip:SetWidth(210)
    tip:SetJustifyH("LEFT")
    tip:SetText(L.OPT_TIP)

    AddRefresher(function()
        lock:SetChecked(db.locked)
        labels:SetChecked(db.showLabels)
        minimap:SetChecked(not db.minimap.hide)
        showWhen.Refresh()
        movement.Refresh()
        align.Refresh()
        size.Refresh()
        spacing.Refresh()
    end)
end

local function LowTimeText(v)
    if v == 0 then return L.OPT_LOW_TIME_OFF end
    return string.format(L.OPT_LOW_TIME_VALUE, v)
end

-- One "Track X" checkbox with its time-left slider underneath.
local function MakeTrackBlock(f, key, text, rel, relPoint, x, y)
    local cb = MakeCheck(f, text, "TOPLEFT", rel, relPoint, x, y, function(v)
        db.track[key] = v
        UpdateDisplay()
    end)
    local s = MakeSlider(f, L.OPT_LOW_TIME, 0, 60, 200, "TOPLEFT", cb, "BOTTOMLEFT", 6, -16,
        LowTimeText,
        function() return db.lowTime[key] end,
        function(v) db.lowTime[key] = v; UpdateDisplay() end)
    AddRefresher(function()
        cb:SetChecked(db.track[key])
        s.Refresh()
    end)
    return s
end

local function BuildTrackingTab()
    local f = trackingTab

    local weapon = MakeTrackBlock(f, "weapon", L.OPT_TRACK_WEAPON, f, "TOPLEFT", 16, -8)
    local flask = MakeTrackBlock(f, "flask", L.OPT_TRACK_FLASK, weapon, "BOTTOMLEFT", -6, -26)
    local elixir = MakeTrackBlock(f, "elixir", L.OPT_TRACK_ELIXIR, flask, "BOTTOMLEFT", -6, -26)

    local food = MakeTrackBlock(f, "food", L.OPT_TRACK_FOOD, f, "TOPLEFT", 280, -8)

    local repair = MakeCheck(f, L.OPT_TRACK_REPAIR, "TOPLEFT", food, "BOTTOMLEFT", -6, -26, function(v)
        db.track.repair = v
        UpdateDisplay()
    end)
    local dura = MakeSlider(f, L.OPT_DURABILITY, 0, 100, 200, "TOPLEFT", repair, "BOTTOMLEFT", 6, -16,
        function(v) return string.format(L.OPT_DURABILITY_VALUE, v) end,
        function() return db.durabilityThreshold end,
        function(v) db.durabilityThreshold = v; UpdateDisplay() end)

    local avg = MakeCheck(f, L.OPT_DURABILITY_AVG, "TOPLEFT", dura, "BOTTOMLEFT", -6, -24, function(v)
        db.durabilityAverage = v
        ScanDurability()
        UpdateDisplay()
    end)
    local offhand = MakeCheck(f, L.OPT_CHECK_OFFHAND, "TOPLEFT", avg, "BOTTOMLEFT", 0, -2, function(v)
        db.checkOffHand = v
        UpdateDisplay()
    end)
    local flaskElixir = MakeCheck(f, L.OPT_FLASK_COVERS_ELIXIR, "TOPLEFT", offhand, "BOTTOMLEFT", 0, -2, function(v)
        db.flaskCoversElixir = v
        UpdateDisplay()
    end)
    -- Long option texts wrap inside the right column.
    for _, cb in ipairs({ avg, offhand, flaskElixir }) do
        local label = cb.Text or cb.text or GetGlobal(cb:GetName() .. "Text")
        if label then
            label:SetWidth(200)
            label:SetJustifyH("LEFT")
        end
    end

    AddRefresher(function()
        repair:SetChecked(db.track.repair)
        dura.Refresh()
        avg:SetChecked(db.durabilityAverage)
        offhand:SetChecked(db.checkOffHand)
        flaskElixir:SetChecked(db.flaskCoversElixir)
    end)
end

local function BuildRaidBuffsTab()
    local f = raidTab

    local enable = MakeCheck(f, L.OPT_TRACK_RAIDBUFFS, "TOPLEFT", f, "TOPLEFT", 16, -8, function(v)
        db.track.buffs = v
        UpdateDisplay()
    end)
    local always = MakeCheck(f, L.OPT_RAIDBUFFS_ALWAYS, "TOPLEFT", enable, "BOTTOMLEFT", 0, 2, function(v)
        db.raidBuffsAlways = v
        UpdateDisplay()
    end)

    local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header:SetPoint("TOPLEFT", always, "BOTTOMLEFT", 4, -12)
    header:SetText(L.OPT_RAIDBUFFS_LIST)

    local checks = {}
    local prev = header
    for i, buff in ipairs(RAID_BUFFS) do
        local cb = MakeCheck(f, buff.label, "TOPLEFT", prev, "BOTTOMLEFT", (i == 1) and -2 or 0, (i == 1) and -2 or 4, function(v)
            db.raidBuffs[buff.key] = v
            UpdateDisplay()
        end)
        local icon = cb:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("LEFT", cb, "RIGHT", 2, 1)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        icon:SetTexture(buff.icon)
        -- Put the name to the right of the spell icon instead of under it.
        local label = cb.Text or cb.text or GetGlobal(cb:GetName() .. "Text")
        if label then
            label:ClearAllPoints()
            label:SetPoint("LEFT", icon, "RIGHT", 6, 0)
        end
        cb.buffKey = buff.key
        checks[#checks + 1] = cb
        prev = cb
    end

    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 4, -10)
    hint:SetWidth(PANEL_WIDTH - 48)
    hint:SetJustifyH("LEFT")
    hint:SetText(L.OPT_RAIDBUFFS_HINT)

    AddRefresher(function()
        enable:SetChecked(db.track.buffs)
        always:SetChecked(db.raidBuffsAlways)
        for _, cb in ipairs(checks) do cb:SetChecked(db.raidBuffs[cb.buffKey]) end
    end)
end

local function BuildRepairTab()
    local f = repairTab

    local enable = MakeCheck(f, L.OPT_REPAIR_ENABLE, "TOPLEFT", f, "TOPLEFT", 16, -8, function(v)
        db.repair.enabled = v
    end)
    local ask = MakeCheck(f, L.OPT_REPAIR_ASK, "TOPLEFT", enable, "BOTTOMLEFT", 0, 2, function(v)
        db.repair.ask = v
    end)
    local limit = MakeSlider(f, L.OPT_REPAIR_LIMIT, 0, 200, 240, "TOPLEFT", ask, "BOTTOMLEFT", 6, -24,
        function(v)
            if v == 0 then return L.OPT_REPAIR_LIMIT_OFF end
            return string.format(L.OPT_REPAIR_LIMIT_VALUE, v)
        end,
        function() return db.repair.limit end,
        function(v) db.repair.limit = v end)

    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", limit, "BOTTOMLEFT", -6, -30)
    hint:SetWidth(PANEL_WIDTH - 48)
    hint:SetJustifyH("LEFT")
    hint:SetText(L.OPT_REPAIR_HINT)

    AddRefresher(function()
        enable:SetChecked(db.repair.enabled)
        ask:SetChecked(db.repair.ask)
        limit.Refresh()
    end)
end

local function SkinOptionsPanel()
    optionsPanel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    optionsPanel:SetFrameStrata("DIALOG")
    optionsPanel:SetMovable(true)
    optionsPanel:SetClampedToScreen(true)
    optionsPanel:EnableMouse(true)
    optionsPanel:RegisterForDrag("LeftButton")
    optionsPanel:SetScript("OnDragStart", optionsPanel.StartMoving)
    optionsPanel:SetScript("OnDragStop", optionsPanel.StopMovingOrSizing)

    local bg = optionsPanel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(optionsPanel)
    SetSolidColor(bg, 0, 0, 0, 0.8)

    if optionsPanel.SetBackdrop then
        optionsPanel:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 },
        })
    end

    local title = optionsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(L.OPTIONS_TITLE)

    local titleIcon = optionsPanel:CreateTexture(nil, "ARTWORK")
    titleIcon:SetSize(20, 20)
    titleIcon:SetPoint("LEFT", title, "RIGHT", 6, 0)
    titleIcon:SetTexture(ICON_ADDON)

    local closeBtn = CreateFrame("Button", nil, optionsPanel, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -5, -5)

    local footer = optionsPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    footer:SetPoint("BOTTOMLEFT", 16, 14)
    footer:SetText(string.format(L.FOOTER, tostring(GetAddonVersion())))

    optionsPanel:SetScript("OnShow", function()
        optionsOpen = true
        UpdateDisplay()
    end)
    optionsPanel:SetScript("OnHide", function()
        optionsOpen = false
        UpdateDisplay()
    end)
end

ToggleOptions = function()
    if not db then return end
    if optionsPanel:IsShown() then
        optionsPanel:Hide()
    else
        for _, fn in ipairs(refreshers) do fn() end
        optionsPanel:ClearAllPoints()
        optionsPanel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        optionsPanel:Show()
    end
end

-- ---------------------------------------------------------------------
-- Slash commands
-- ---------------------------------------------------------------------

SLASH_RAIDSMART1 = "/raidsmart"
SLASH_RAIDSMART2 = "/rsm"
SLASH_RAIDSMART3 = "/rs"
SlashCmdList["RAIDSMART"] = function(msg)
    local cmd = string.lower(msg or ""):match("^%s*(%S*)") or ""
    if not db then return end
    if cmd == "lock" then
        SetLocked(true)
        Chat(L.MSG_LOCKED)
    elseif cmd == "unlock" then
        SetLocked(false)
        Chat(L.MSG_UNLOCKED)
    elseif cmd == "reset" then
        ResetPositions()
        Chat(L.MSG_RESET)
    elseif cmd == "buffs" then
        Chat(L.MSG_BUFF_LIST)
        ForEachPlayerBuff(function(name, _, _, _, spellId)
            local cat = ClassifyAura(name, spellId)
            DEFAULT_CHAT_FRAME:AddMessage(string.format("  %s - %s%s", tostring(name), tostring(spellId or "?"),
                cat and (" |cff33ff33[" .. cat .. "]|r") or ""))
        end)
    elseif cmd == "help" then
        Chat(L.MSG_HELP)
    else
        ToggleOptions()
    end
end

-- ---------------------------------------------------------------------
-- Events
-- ---------------------------------------------------------------------

local events = CreateFrame("Frame")
local function SafeRegister(event) pcall(events.RegisterEvent, events, event) end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
SafeRegister("UNIT_AURA")
SafeRegister("UPDATE_INVENTORY_DURABILITY")
SafeRegister("PLAYER_EQUIPMENT_CHANGED")
SafeRegister("UNIT_INVENTORY_CHANGED")
SafeRegister("GROUP_ROSTER_UPDATE")
SafeRegister("RAID_ROSTER_UPDATE")
SafeRegister("PARTY_MEMBERS_CHANGED")
SafeRegister("ZONE_CHANGED_NEW_AREA")
SafeRegister("SPELLS_CHANGED")
SafeRegister("MERCHANT_SHOW")
SafeRegister("MERCHANT_CLOSED")
SafeRegister("PLAYER_REGEN_DISABLED")
SafeRegister("PLAYER_REGEN_ENABLED")
SafeRegister("BAG_UPDATE_DELAYED")

events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        RaidSmartDB = CopyDefaults(DEFAULTS, RaidSmartDB)
        db = RaidSmartDB

        ApplyPosition()
        ApplyIconFonts()

        BuildTabButtons()
        BuildGeneralTab()
        BuildTrackingTab()
        BuildRaidBuffsTab()
        BuildRepairTab()
        SkinOptionsPanel()
        SelectTab(1)

        CreateMinimapButton()
        ApplyMinimapVisibility()
        ApplyLockState()
        return
    end
    if not db then return end
    if event == "UNIT_AURA" then
        if arg1 ~= "player" then return end
        ScanAuras()
    elseif event == "UPDATE_INVENTORY_DURABILITY" or event == "PLAYER_EQUIPMENT_CHANGED" then
        ScanDurability()
    elseif event == "UNIT_INVENTORY_CHANGED" then
        if arg1 ~= "player" then return end
        ScanDurability()
    elseif event == "GROUP_ROSTER_UPDATE" or event == "RAID_ROSTER_UPDATE" or event == "PARTY_MEMBERS_CHANGED" then
        ScanGroup()
    elseif event == "MERCHANT_SHOW" then
        OnMerchantShow()
    elseif event == "MERCHANT_CLOSED" then
        OnMerchantClosed()
    elseif event == "PLAYER_REGEN_ENABLED" then
        if layoutPending then LayoutIcons(true) end
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- Secure buttons can't change in combat, so close the picker now.
        picker:Hide()
    elseif event == "BAG_UPDATE_DELAYED" then
        RefreshOpenPicker()
    elseif event == "PLAYER_ENTERING_WORLD" then
        ScanAuras()
        ScanDurability()
        ScanGroup()
    end
    UpdateDisplay()
end)
