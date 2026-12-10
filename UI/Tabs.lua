local JD = DungeonCodex
local L = JD.L
local Theme = JD.Theme
local LootFilters = JD.LootFilters
local COLORS = Theme.colors

local TABS = {
    { key = "boss", text = "Bosses and abilities", icon = "shield" },
    { key = "loot", text = "Loot", icon = "reward" },
    { key = "quests", text = "Quests and prerequisites", icon = "quest" },
    { key = "map", text = "Entrance and map", icon = "map" },
}

local RAIL_WIDTH, QUEST_RAIL_WIDTH, RAIL_GAP = 232, 262, 12
local CONTENT_TOP, PANE_INSET, FILTER_INSET = -48, 12, 103
local BOSS_PORTRAIT_SIZE = 82
local LINK_METADATA_WIDTH = 148

local ROLES = {
    { key = "all", text = "All roles" },
    { key = "tank", text = "Tank" },
    { key = "heal", text = "Healer" },
    { key = "dps", text = "DPS" },
}

local SLOTS = {
    { key = "all", text = "All slots" },
    { key = "INVTYPE_HEAD", text = "Head" },
    { key = "INVTYPE_NECK", text = "Neck" },
    { key = "INVTYPE_SHOULDER", text = "Shoulders" },
    { key = "INVTYPE_CLOAK", text = "Cloak" },
    { key = "INVTYPE_CHEST", text = "Chest" },
    { key = "INVTYPE_WRIST", text = "Wrists" },
    { key = "INVTYPE_HAND", text = "Hands" },
    { key = "INVTYPE_WAIST", text = "Waist" },
    { key = "INVTYPE_LEGS", text = "Legs" },
    { key = "INVTYPE_FEET", text = "Feet" },
    { key = "INVTYPE_FINGER", text = "Finger" },
    { key = "INVTYPE_TRINKET", text = "Trinket" },
    { key = "INVTYPE_WEAPON", text = "Melee weapon" },
    { key = "INVTYPE_SHIELD", text = "Shield" },
    { key = "INVTYPE_HOLDABLE", text = "Held in off-hand" },
    { key = "INVTYPE_RANGED", text = "Ranged weapon / relic", buttonText = "Ranged / relic" },
    { key = "other", text = "Other items" },
}

local SLOT_NAMES = {}
for _, choice in ipairs(SLOTS) do
    SLOT_NAMES[choice.key] = choice.text
end

local SLOT_GROUPS = {
    INVTYPE_ROBE = "INVTYPE_CHEST",
    INVTYPE_2HWEAPON = "INVTYPE_WEAPON",
    INVTYPE_WEAPONMAINHAND = "INVTYPE_WEAPON",
    INVTYPE_WEAPONOFFHAND = "INVTYPE_WEAPON",
    INVTYPE_RANGEDRIGHT = "INVTYPE_RANGED",
    INVTYPE_THROWN = "INVTYPE_RANGED",
    INVTYPE_RELIC = "INVTYPE_RANGED",
}

local UNKNOWN_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
local GOLD = COLORS.gold
local LIGHT = COLORS.text
local MUTED = COLORS.muted
local STATUS_COLORS = COLORS.status
local REPEATABILITY = {
    daily = "Daily",
    weekly = "Weekly",
    other = "Repeatable",
}
local ACCESS_ACHIEVEMENTS = {
    [3916] = "Call of the Crusade (25 player)",
    [3917] = "Call of the Crusade (10 player)",
    [4530] = "The Frozen Throne (10 player)",
    [4597] = "The Frozen Throne (25 player)",
}

local function makeWell(parent, fill, style)
    local well = CreateFrame("Frame", nil, parent)
    Theme.ApplySurface(well, fill, nil, style)
    return well
end

local function makeScroll(frame, suffix, topInset)
    local scroll = CreateFrame("ScrollFrame", "DungeonCodex" .. suffix, frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", PANE_INSET, -(topInset or PANE_INSET))
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -29, PANE_INSET)
    scroll.scrollBarHideable = true
    scroll:EnableMouseWheel(true)
    Theme.SkinScroll(scroll)

    local canvas = CreateFrame("Frame", nil, scroll)
    canvas:SetWidth(1)
    canvas:SetHeight(1)
    scroll:SetScrollChild(canvas)
    scroll.canvas = canvas
    scroll.pool = {}
    return scroll
end

local function beginRows(scroll)
    for _, group in pairs(scroll.pool) do
        for _, row in ipairs(group) do
            row:Hide()
        end
    end
    scroll.used = {}
    scroll.y = 4
    scroll.width = math.max(1, scroll:GetWidth() - 2)
    scroll.canvas:SetWidth(scroll.width + 2)
end

local function endRows(scroll, reset)
    local previous = scroll:GetVerticalScroll()
    scroll.canvas:SetHeight(math.max(1, scroll.y + 3))
    scroll:UpdateScrollChildRect()
    scroll:SetVerticalScroll(reset and 0 or math.min(previous, scroll:GetVerticalScrollRange()))
end

local function nextRow(scroll, kind, create, height, width, indent)
    local group = scroll.pool[kind]
    if not group then
        group = {}
        scroll.pool[kind] = group
    end
    local index = (scroll.used[kind] or 0) + 1
    scroll.used[kind] = index

    local row = group[index]
    if not row then
        row = create(scroll.canvas)
        group[index] = row
    end
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", scroll.canvas, "TOPLEFT", 1 + (indent or 0), -scroll.y)
    row:SetWidth(width or math.max(1, scroll.width - (indent or 0)))
    row:SetHeight(height)
    row:Show()
    scroll.y = scroll.y + height
    return row
end

local function newLabel(parent, font)
    local label = Theme.FontString(parent, "ARTWORK", font)
    label:SetJustifyH("LEFT")
    label:SetJustifyV("TOP")
    return label
end

local function newTextRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.label = newLabel(row, "GameFontHighlight")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 2, -3)
    return row
end

local function textRow(scroll, value, style, width, tint, indent)
    local row = nextRow(scroll, "text", newTextRow, 21, width, indent)
    local font = "GameFontHighlight"
    if style == "title" then
        font = "GameFontNormalLarge"
        tint = tint or GOLD
    elseif style == "caption" then
        font = "GameFontHighlightSmall"
        tint = tint or MUTED
    end
    row.label:SetFontObject(Theme.FontObject(font))
    row.label:SetTextColor(unpack(tint or LIGHT))
    row.label:SetWidth(math.max(1, row:GetWidth() - 6))
    row.label:SetText(value)
    local height = math.max(style == "title" and 28 or 21, row.label:GetStringHeight() + 10)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 21
end

local function newListRow(parent)
    local row = CreateFrame("Button", nil, parent)
    row.selected = row:CreateTexture(nil, "BACKGROUND")
    row.selected:SetAllPoints()
    row.selected:SetTexture(unpack(COLORS.panel))
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetTexture(unpack(COLORS.hover))

    row.label = newLabel(row, "GameFontHighlight")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -7)
    row:SetScript("OnClick", function(self)
        self.action(self.value)
    end)
    return row
end

local function newBossListRow(parent)
    local row = newListRow(parent)
    local rule = Theme.Rule(row)
    rule:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 12, 0)
    rule:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -8, 0)
    local rail = row:CreateTexture(nil, "ARTWORK")
    rail:SetPoint("TOPLEFT", row, "TOPLEFT")
    rail:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT")
    rail:SetWidth(3)
    rail:SetTexture(unpack(GOLD))
    row.rail = rail
    return row
end

local function listRow(scroll, label, value, selected, visible, action)
    local row = nextRow(scroll, "list", newBossListRow, 32)
    row.label:SetWidth(math.max(1, row:GetWidth() - 24))
    row.label:SetText(label)
    row.label:SetTextColor(unpack(visible and (selected and GOLD or LIGHT) or MUTED))
    row.selected:SetTexture(unpack(selected and COLORS.selected or COLORS.inset))
    if selected then
        row.rail:Show()
    else
        row.rail:Hide()
    end
    local height = math.max(32, row.label:GetStringHeight() + 14)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 32 + 2
    row.value = value
    row.action = action
end

local function hideTooltip(widget)
    if GameTooltip:IsOwned(widget) then
        GameTooltip:Hide()
    end
end

local function addChatLink(link)
    if link and not ChatEdit_InsertLink(link) then
        ChatFrame_OpenChat(link)
    end
end

local function showLinkTooltip(row)
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    if row.kind == "item" then
        GameTooltip:SetHyperlink("item:" .. row.id)
    else
        GameTooltip:SetSpellByID(row.id)
    end
    GameTooltip:Show()
end

local function clickLink(row)
    if row.kind == "item" then
        local _, link = GetItemInfo(row.id)
        if IsControlKeyDown() then
            DressUpItemLink(link or ("item:" .. row.id))
        elseif IsShiftKeyDown() then
            addChatLink(link)
        end
    elseif IsShiftKeyDown() then
        addChatLink(GetSpellLink(row.id) or ("|cff71d5ff|Hspell:" .. row.id .. "|h[" .. row.title .. "]|h|r"))
    end
end

local function newLinkRow(parent)
    local row = newListRow(parent)
    row.selected:Hide()
    Theme.ApplySurface(row, COLORS.inset, COLORS.divider)

    local iconWell = makeWell(row, COLORS.inset, "icon")
    iconWell:SetWidth(32)
    iconWell:SetHeight(32)
    iconWell:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -8)
    row.icon = iconWell:CreateTexture(nil, "ARTWORK")
    row.icon:SetPoint("TOPLEFT", iconWell, "TOPLEFT", 1, -1)
    row.icon:SetPoint("BOTTOMRIGHT", iconWell, "BOTTOMRIGHT", -1, 1)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 49, -8)
    row.label:SetFontObject(Theme.FontObject("GameFontNormal"))

    row.extra = newLabel(row, "GameFontHighlightSmall")
    row.extra:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -3)
    row.extra:SetTextColor(unpack(MUTED))
    row.note = newLabel(row, "GameFontHighlightSmall")
    row.note:SetTextColor(unpack(GOLD))
    row.level = newLabel(row, "GameFontNormal")
    row.level:SetPoint("TOPRIGHT", row, "TOPRIGHT", -10, -8)
    row.level:SetWidth(LINK_METADATA_WIDTH)
    row.level:SetJustifyH("RIGHT")
    row.level:SetTextColor(unpack(GOLD))
    row.source = newLabel(row, "GameFontHighlightSmall")
    row.source:SetWidth(LINK_METADATA_WIDTH)
    row.source:SetJustifyH("RIGHT")
    row.source:SetTextColor(unpack(MUTED))
    row.metaRule = row:CreateTexture(nil, "ARTWORK")
    row.metaRule:SetPoint("TOPRIGHT", row, "TOPRIGHT", -LINK_METADATA_WIDTH - 18, -8)
    row.metaRule:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -LINK_METADATA_WIDTH - 18, 8)
    row.metaRule:SetWidth(1)
    row.metaRule:SetTexture(unpack(COLORS.divider))
    row:SetScript("OnEnter", showLinkTooltip)
    row:SetScript("OnLeave", hideTooltip)
    row:SetScript("OnHide", hideTooltip)
    row:SetScript("OnClick", clickLink)
    return row
end

local function linkRow(scroll, kind, id, label, texture, detail, r, g, b, metadata)
    local row = nextRow(scroll, "link", newLinkRow, 48)
    row.kind = kind
    row.id = id
    row.title = label
    local level = metadata and metadata.level
    local source = metadata and metadata.source
    local width = row:GetWidth() - 59
    if level or source then
        width = width - LINK_METADATA_WIDTH - 16
        row.metaRule:Show()
    else
        row.metaRule:Hide()
    end
    width = math.max(1, width)

    local metaHeight = 0
    if level then
        row.level:SetText(L["Item level %d"]:format(level))
        row.level:Show()
        metaHeight = row.level:GetStringHeight()
    else
        row.level:Hide()
    end
    if source then
        row.source:ClearAllPoints()
        if level then
            row.source:SetPoint("TOPRIGHT", row.level, "BOTTOMRIGHT", 0, -4)
        else
            row.source:SetPoint("TOPRIGHT", row, "TOPRIGHT", -10, -8)
        end
        row.source:SetText(source)
        row.source:Show()
        metaHeight = metaHeight + row.source:GetStringHeight() + (level and 4 or 0)
    else
        row.source:Hide()
    end
    row.label:SetWidth(width)
    row.label:SetText(label)
    row.label:SetTextColor(r or LIGHT[1], g or LIGHT[2], b or LIGHT[3])
    row.icon:SetTexture(texture or UNKNOWN_ICON)
    row.extra:SetWidth(width)
    row.extra:SetText(detail or "")
    local hasDetail = detail and detail ~= ""
    local height = row.label:GetStringHeight() + 17
    if hasDetail then
        height = height + row.extra:GetStringHeight() + 3
    end
    local note = metadata and metadata.note
    if note then
        row.note:ClearAllPoints()
        row.note:SetPoint("TOPLEFT", hasDetail and row.extra or row.label, "BOTTOMLEFT", 0, -4)
        row.note:SetWidth(width)
        row.note:SetText(note)
        row.note:Show()
        height = height + row.note:GetStringHeight() + 4
    else
        row.note:Hide()
    end
    height = math.max(48, height, metaHeight + 17)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 48 + 4
end

local function slotGroup(slot)
    if not slot then
        return nil
    end
    slot = SLOT_GROUPS[slot] or slot
    for _, choice in ipairs(SLOTS) do
        if slot == choice.key or slot == choice.text or slot == L[choice.text] then
            return choice.key
        end
    end
    return "other"
end

local function resolveItem(view, entry)
    local info = LootFilters.Resolve(entry)
    if info.pending then
        view.pendingItems[entry.id] = true
    end
    return info
end

local lootSourceKeys = {
    chest = "Reward chest",
    event = "Event reward",
    skinning = "Obtained by skinning",
    trash = "Ordinary enemies",
}

local function showItem(view, scroll, entry, source, info)
    info = info or resolveItem(view, entry)
    local name, level, slot = info.name, info.level, info.slot
    local subtype = info.subtype or info.category
    local parts = {}
    local slotLabel
    if slot and slot ~= "" then
        local group = slotGroup(slot)
        slotLabel = L[SLOT_NAMES[group]]
        parts[#parts + 1] = slotLabel
    end
    if subtype and subtype ~= "" and subtype ~= slotLabel then
        parts[#parts + 1] = subtype
    end
    if entry.choice then
        parts[#parts + 1] = L["Of your choice"]
    end
    local note = entry.difficultyNotes and entry.difficultyNotes[view.difficulty] or entry.note
    note = note and JD:LocalizedText(note)
    local sourceKindKey = entry.temporary and "Temporary item" or lootSourceKeys[entry.sourceKind]
    if sourceKindKey then
        local label = L[sourceKindKey]
        note = note and (label .. "  ·  " .. note) or label
    end
    if entry.rewardedQuestID then
        local requirement = L["Loot requires turning in %s."]:format(JD:GetQuestName(entry.rewardedQuestID))
        note = note and (note .. "  ·  " .. requirement) or requirement
    end
    if entry.controlZoneID then
        local requirement = L["Your faction must control %s."]:format(JD:GetLocalizedZoneName(entry.controlZoneID))
        note = note and (note .. "  ·  " .. requirement) or requirement
    end
    if entry.count and entry.count > 1 then
        name = name .. " ×" .. entry.count
    end
    local r, g, b
    if info.quality then
        r, g, b = GetItemQualityColor(info.quality)
    end
    linkRow(scroll, "item", entry.id, name, info.texture, table.concat(parts, "  ·  "), r, g, b, {
        level = level and level > 0 and level or nil,
        note = note,
        source = source,
    })
end

local function newMapRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.button = Theme.Button(row, L["View on map"], 184, 29, "primary")
    row.button:SetPoint("TOPLEFT", row, "TOPLEFT", 2, -4)
    local icon = Theme.Icon(row.button, "pin", 16)
    icon:SetPoint("LEFT", row.button, "LEFT", 8, 0)
    row.button:GetFontString():SetPoint("TOPLEFT", row.button, "TOPLEFT", 23, 0)
    row.button:SetScript("OnClick", function(self)
        local _, message = JD:ShowMapPin(self.location, self.pinLabel, self.approximate)
        if message then
            DEFAULT_CHAT_FRAME:AddMessage(message)
        end
    end)
    return row
end

local function newSectionRow(parent)
    local row = newTextRow(parent)
    row.label:SetFontObject(Theme.FontObject("GameFontNormalLarge"))
    row.icon = Theme.Icon(row, "shield", 17)
    row.icon:SetPoint("TOPLEFT", row, "TOPLEFT", 2, -2)
    row.divider = Theme.Rule(row)
    row.divider:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 2, 4)
    row.divider:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -2, 4)
    return row
end

local function sectionRow(scroll, title, indent, emphasized, icon)
    scroll.y = scroll.y + 6
    local row = nextRow(scroll, "section", newSectionRow, 30, nil, indent)
    local offset = icon and 26 or 2
    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", offset, -3)
    row.label:SetWidth(math.max(1, row:GetWidth() - offset - 4))
    row.label:SetText(title)
    row.label:SetTextColor(unpack(emphasized and (COLORS.brightGold or GOLD) or GOLD))
    row.divider:SetTexture(unpack(emphasized and COLORS.border or COLORS.divider))
    if icon then
        Theme.SetIcon(row.icon, icon)
        row.icon:Show()
    else
        row.icon:Hide()
    end
    local height = math.max(30, row.label:GetStringHeight() + 14)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 30 + 3
    return row
end

local function newPhaseRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    Theme.ApplySurface(row, COLORS.raised, COLORS.divider)
    local rail = row:CreateTexture(nil, "ARTWORK")
    rail:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -1)
    rail:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 1)
    rail:SetWidth(2)
    rail:SetTexture(unpack(COLORS.border))
    row.label = newLabel(row, "GameFontHighlight")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -7)
    row.label:SetTextColor(unpack(LIGHT))
    return row
end

local function phaseRow(scroll, phase)
    local row = nextRow(scroll, "phase", newPhaseRow, 30)
    row.label:SetWidth(math.max(1, row:GetWidth() - 24))
    row.label:SetText(phase)
    local height = math.max(30, row.label:GetStringHeight() + 14)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 30 + 4
end

local function newBossOverview(parent)
    local row = makeWell(parent, COLORS.raised, "banner")
    row.modelWell = JD:CreateBossPortrait(row, BOSS_PORTRAIT_SIZE)
    row.modelWell:SetPoint("LEFT", row, "LEFT", 12, 0)
    row.model = row.modelWell.model

    row.label = newLabel(row, "GameFontNormalLarge")
    row.label:SetTextColor(unpack(GOLD))
    row.context = newLabel(row, "GameFontHighlightSmall")
    row.context:SetTextColor(unpack(MUTED))
    row.context:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -4)
    row.description = newLabel(row, "GameFontHighlight")
    row.description:SetTextColor(unpack(LIGHT))
    return row
end

local encounterTypeKeys = { event = "Scripted encounter", rare = "Rare encounter", summoned = "Summoned encounter" }

local function showBossOverview(scroll, boss, onPortraitReady)
    local row = nextRow(scroll, "bossOverview", newBossOverview, 0)
    local hasPortrait = row.modelWell:Prepare(boss, onPortraitReady)
    local left = hasPortrait and BOSS_PORTRAIT_SIZE + 26 or 12
    local width = math.max(1, row:GetWidth() - left - 12)

    row.label:SetWidth(width)
    row.label:SetText(JD:GetBossName(boss))
    local textHeight = row.label:GetStringHeight()
    local context = boss.wing and JD:GetWingName(boss)
    local encounterTypeKey = encounterTypeKeys[boss.encounterType]
    if encounterTypeKey then
        local encounterType = L[encounterTypeKey]
        context = context and (context .. "  ·  " .. encounterType) or encounterType
    end
    if boss.optional then
        context = context and (context .. "  ·  " .. L["Optional"]) or L["Optional encounter"]
    end
    if context then
        row.context:SetWidth(width)
        row.context:SetText(context)
        row.context:Show()
        textHeight = textHeight + row.context:GetStringHeight() + 4
    else
        row.context:Hide()
    end
    if boss.description and boss.description ~= "" then
        row.description:ClearAllPoints()
        row.description:SetPoint("TOPLEFT", context and row.context or row.label, "BOTTOMLEFT", 0, -7)
        row.description:SetWidth(width)
        row.description:SetText(JD:LocalizedText(boss.description))
        row.description:Show()
        textHeight = textHeight + row.description:GetStringHeight() + 7
    else
        row.description:Hide()
    end

    local height = math.max(textHeight, hasPortrait and BOSS_PORTRAIT_SIZE or 0) + 24
    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", left, -math.floor((height - textHeight) / 2))
    row:SetHeight(height)
    scroll.y = scroll.y + height + 4
end

local function renderBoss(view, scroll)
    local instance, boss = view.instance, view.boss
    if not boss then
        textRow(scroll, L["No boss is listed for this difficulty."], "caption")
        return
    end
    if not JD:IsBossDiscovered(instance, boss) then
        textRow(scroll, L["??? - Not discovered"], "title")
        textRow(scroll, L["Encounter this boss in the instance to discover its abilities and loot."], "caption")
        return
    end

    showBossOverview(scroll, boss, view.onPortraitReady)
    if boss.phases and #boss.phases > 0 then
        sectionRow(scroll, L["Encounter strategy"], nil, nil, "objective")
        for _, phase in ipairs(boss.phases) do
            phaseRow(scroll, JD:LocalizedText(phase))
        end
    end

    sectionRow(scroll, L["Abilities"], nil, nil, "shield")
    local found = false
    local modeVariants = JD.SpellModeVariants and JD.SpellModeVariants[instance.mapID]
    for _, spell in ipairs(boss.spells or {}) do
        if JD:MatchesDifficulty(spell, view.difficulty) then
            local variants = not spell.difficulties and modeVariants and modeVariants[spell.id]
            local id = variants and variants[view.difficulty] or spell.id
            local _, _, icon = GetSpellInfo(id)
            local name = JD:GetLocalizedSpell(id, spell.name, spell.id)
            linkRow(scroll, "spell", id, name, icon, spell.description and JD:LocalizedText(spell.description))
            found = true
        end
    end
    if not found then
        textRow(scroll, L["No abilities are documented for this difficulty."], "caption")
    end
end

local function matchesRole(entry, role)
    if role == "all" then
        return true
    end
    for _, possibleRole in ipairs(entry.roles or {}) do
        if possibleRole == role then
            return true
        end
    end
    return false
end

local function renderLoot(view, scroll, bosses)
    local instance, scope = view.instance, view.lootBoss
    if scope and not JD:IsBossDiscovered(instance, scope) then
        textRow(scroll, L["??? - Not discovered"], "title")
        textRow(scroll, L["Loot is hidden until this boss is discovered."], "caption")
        return
    end

    sectionRow(scroll, scope and JD:GetBossName(scope) or L["Instance loot"], nil, nil, "reward")
    local shown, eligible, unknownSlot, roleMissing = 0, 0, false, false
    local unknownMetadata = false
    local playerClass = view.classOnly and select(2, UnitClass("player"))
    local faction = UnitFactionGroup("player")
    local itemInfo = {}
    view.normalizedSearch = LootFilters.NormalizeSearch(view.search)
    local function addItems(items, source)
        for _, entry in ipairs(items or {}) do
            if LootFilters.MatchesSource(entry, view.difficulty, faction) then
                eligible = eligible + 1
                if matchesRole(entry, view.role) then
                    local info = itemInfo[entry.id]
                    if not info then
                        info = resolveItem(view, entry)
                        itemInfo[entry.id] = info
                    end
                    if view.slot == "all" or slotGroup(info.slot) == view.slot then
                        local matches, uncertain = LootFilters.Matches(info, view, playerClass)
                        if matches then
                            showItem(view, scroll, entry, source, info)
                            shown = shown + 1
                        end
                        unknownMetadata = unknownMetadata or uncertain
                    elseif not info.slot then
                        unknownSlot = true
                    end
                elseif not entry.roles or #entry.roles == 0 then
                    roleMissing = true
                end
            end
        end
    end

    local hidden = false
    if scope then
        addItems(scope.loot)
    else
        addItems(instance.loot, L["Instance loot"])
        for _, boss in ipairs(bosses) do
            if JD:IsBossDiscovered(instance, boss) then
                addItems(boss.loot, JD:GetBossName(boss))
            else
                hidden = true
            end
        end
    end
    if shown == 0 then
        if eligible > 0 then
            textRow(scroll, L["No items match the filters."], "caption")
        elseif not hidden then
            textRow(scroll, L["No loot is documented for this difficulty."], "caption")
        end
    end
    if hidden then
        textRow(scroll, L["Loot from undiscovered bosses is hidden."], "caption")
    end
    if roleMissing then
        textRow(scroll, L["Roles are unknown for some items."], "caption")
    end
    if unknownSlot then
        textRow(scroll, L["Item slots appear once item data is loaded. Hover over the items in the full list."], "caption")
    end
    if unknownMetadata then
        textRow(scroll, L["Some items lack information for the selected filters."], "caption")
    end
end

local function newQuestStatus(parent)
    local badge = CreateFrame("Frame", nil, parent)
    badge:SetHeight(22)
    badge:SetWidth(1)
    Theme.ApplySurface(badge, COLORS.inset, COLORS.divider)
    badge.label = newLabel(badge, "GameFontHighlight")
    badge.icon = Theme.Icon(badge, "unknown", 14)
    badge.icon:SetPoint("LEFT", badge, "LEFT", 6, 0)
    badge.label:SetPoint("LEFT", badge.icon, "RIGHT", 3, 0)
    return badge
end

local function setQuestStatus(badge, status, caption)
    local color = STATUS_COLORS[status] or MUTED
    badge.label:SetText(caption or JD.QuestStatusNames[status] or L["Unknown"])
    badge.label:SetTextColor(unpack(color))
    Theme.SetIcon(badge.icon, status)
    badge.icon:SetVertexColor(unpack(color))
    badge:SetBackdropColor(0.025 + color[1] * 0.12, 0.035 + color[2] * 0.12, 0.048 + color[3] * 0.12, 1)
    badge:SetBackdropBorderColor(color[1] * 0.48, color[2] * 0.48, color[3] * 0.48, 1)
    badge:SetWidth(math.ceil(badge.label:GetStringWidth()) + 30)
    return color
end

local function newQuestRow(parent)
    local row = newListRow(parent)
    Theme.ApplySurface(row, COLORS.panel)
    row.selected:ClearAllPoints()
    row.selected:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    row.selected:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -1, 1)
    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -8)
    row.label:SetJustifyV("TOP")

    row.statusBadge = newQuestStatus(row)
    row.statusBadge:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -5)
    row.status = row.statusBadge.label

    row.accent = row:CreateTexture(nil, "ARTWORK")
    row.accent:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    row.accent:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 1, 1)
    row.accent:SetWidth(3)
    return row
end

local function newPrerequisiteRow(parent)
    local row = newQuestRow(parent)
    row.disclosure = Theme.Icon(row, "plus", 16)
    row.disclosure:SetPoint("TOPRIGHT", row, "TOPRIGHT", -10, -8)
    return row
end

local function questCard(scroll, kind, quest, title, selected, action, indent)
    local status = JD:GetQuestDisplayStatus(quest)
    local prerequisite = kind == "prerequisite"
    local baseHeight = prerequisite and 51 or 55
    local row = nextRow(scroll, kind, prerequisite and newPrerequisiteRow or newQuestRow, baseHeight, nil, indent)
    row.value, row.action = quest.id, action
    row.selected:SetTexture(unpack(selected and COLORS.selected or COLORS.raised))
    row.selected:Show()
    row:SetBackdropBorderColor(unpack(selected and GOLD or COLORS.border))
    row.label:SetWidth(math.max(1, row:GetWidth() - (prerequisite and 48 or 30)))
    row.label:SetText(title)
    row.label:SetTextColor(unpack(selected and GOLD or LIGHT))
    local color = setQuestStatus(row.statusBadge, status)
    local accent = selected and GOLD or color
    row.accent:SetTexture(accent[1], accent[2], accent[3], selected and 1 or 0.55)
    if prerequisite then
        Theme.SetIcon(row.disclosure, selected and "minus" or "plus")
    end
    local height = math.max(baseHeight, row.label:GetStringHeight() + 42)
    row:SetHeight(height)
    scroll.y = scroll.y + height - baseHeight + 5
end

local function renderQuestList(view, scroll, quests)
    local selectedQuest
    local function pickQuest(id)
        if view.questID ~= id then
            view.questID = id
            view.prerequisitePath = {}
            view:Render(view.instance, view.difficulty, true)
        end
    end
    for _, quest in ipairs(quests) do
        local selected = quest.id == view.questID
        if selected then
            selectedQuest = quest
        end
        questCard(scroll, "quest", quest, JD:GetQuestName(quest), selected, pickQuest)
    end
    if not selectedQuest and view.questID then
        view.questID = nil
        view.prerequisitePath = {}
    end
    return selectedQuest
end

local function newQuestLocationRow(parent)
    local row = newMapRow(parent)
    row.button:SetWidth(146)
    row.button:ClearAllPoints()
    row.button:SetPoint("TOPRIGHT", row, "TOPRIGHT", -2, -3)
    row.label = newLabel(row, "GameFontHighlight")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 2, -3)
    row.description = newLabel(row, "GameFontHighlightSmall")
    row.description:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -5)
    row.description:SetTextColor(unpack(MUTED))
    return row
end

local function renderQuestSource(scroll, quest, indent, questID, sourceName, approximate)
    local giver = sourceName or JD:GetQuestGiver(quest.id or questID, quest.giver)
    if not quest.map then
        if giver then
            textRow(scroll, giver, nil, nil, nil, indent)
        end
        return
    end

    local point = quest.map
    local pointLabel = not approximate and point.label
        and (point.label == quest.giver and giver or JD:LocalizedText(point.label))
    local title = giver or pointLabel or JD:GetQuestName(quest.id and quest or questID)
    local row = nextRow(scroll, "map", newQuestLocationRow, 38, nil, indent)
    local width = math.max(1, row:GetWidth() - 166)
    row.label:SetWidth(width)
    row.label:SetText(title)
    row.label:SetTextColor(unpack(LIGHT))
    local location = JD:GetLocalizedZoneName(point.areaID, point.zoneName or JD:GetMapAreaName(point))
    local parts = {}
    if pointLabel and giver and pointLabel ~= giver then
        parts[#parts + 1] = pointLabel
    end
    if location and location ~= pointLabel then
        parts[#parts + 1] = location
    end
    if point.x and point.y then
        parts[#parts + 1] = JD:FormatMapCoordinates(point, approximate or not point.precision)
    end
    row.description:SetWidth(width)
    row.description:SetText(table.concat(parts, "  ·  "))
    row.button.location = point
    row.button.pinLabel = pointLabel or title
    row.button.approximate = approximate or not point.precision
    local height = math.max(38, row.label:GetStringHeight() + row.description:GetStringHeight() + 13)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 38
end

local function renderQuestActors(scroll, actors, questID, indent, historicalPoint)
    local hasPoint = false
    for _, actor in ipairs(actors) do
        local locale = JD:GetLocale()
        local localized = actor.names and (actor.names[locale] or locale == "esMX" and actor.names.esES)
        local name
        if actor.kind == "item" then
            name = L["Quest-starting item: %s"]:format(localized or JD:GetLocalizedItem(actor.id, actor.name))
        elseif actor.kind == "object" then
            name = localized or JD:GetWorldObjectName(actor.id, actor.name)
        else
            name = localized or JD:GetCreatureName(actor.id, actor.name)
        end
        renderQuestSource(scroll, actor, indent, questID, name)
        hasPoint = hasPoint or actor.map ~= nil
    end
    if not hasPoint and historicalPoint then
        renderQuestSource(scroll, {map = historicalPoint}, indent, questID, L["Approximate map hint"], true)
    end
end

local function renderObjectives(scroll, objectives, indent)
    for _, objective in ipairs(objectives or {}) do
        textRow(scroll, "• " .. objective, nil, nil, nil, indent)
    end
end

local overrideStates = { "available", "active", "ready", "complete", "locked", "unknown" }

local function openQuestOverride(button)
    local questID, view = button.questID, button.view
    local current = JD:GetQuestStatusOverride(questID)
    local font = Theme.FontObject("GameFontHighlightSmallLeft")
    local entries = {
        { text = L["Automatic"], fontObject = font, checked = current == nil,
            func = function() JD:SetQuestStatusOverride(questID, nil) end },
    }
    for _, key in ipairs(overrideStates) do
        local state = key
        entries[#entries + 1] = {
            text = JD.QuestStatusNames[state], fontObject = font, checked = current == state,
            func = function() JD:SetQuestStatusOverride(questID, state) end,
        }
    end
    EasyMenu(entries, view.menu, button, 0, 0, "MENU", 5)
end

local function bindQuestOverride(button, view, id)
    button.view, button.questID = view, id
    local isManual = JD:GetQuestStatusOverride(id) ~= nil
    button:SetText(isManual and L["Manual status"] or L["Change status"])
    Theme.SetButtonSelected(button, isManual)
end

local function newPrerequisiteOverride(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.button = Theme.Button(row, "", 114, 24)
    row.button:SetPoint("TOPRIGHT", row, "TOPRIGHT", -2, -1)
    row.button:SetScript("OnClick", openQuestOverride)
    row.label = newLabel(row, "GameFontHighlightSmall")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 2, -6)
    row.label:SetTextColor(unpack(MUTED))
    return row
end

local function renderPrerequisiteDetails(view, scroll, questID, details, indent)
    local status = nextRow(scroll, "prerequisiteOverride", newPrerequisiteOverride, 29, nil, indent)
    status.label:SetText(details and details.level and details.level > 0 and (L["Required level %d"]:format(details.level)) or "")
    bindQuestOverride(status.button, view, questID)
    if not details then
        textRow(scroll, L["No details are available for this quest."], "caption", nil, nil, indent)
        return
    end
    scroll.y = scroll.y + 3
    textRow(scroll, L["Quest start"], nil, nil, GOLD, indent)
    local reference = JD.QuestReference and JD.QuestReference[questID]
    if reference and reference.starts and #reference.starts > 0 then
        renderQuestActors(scroll, reference.starts, questID, indent, details.map)
    elseif details.giver or details.map then
        renderQuestSource(scroll, details, indent, questID)
    else
        textRow(scroll, L["Quest start is undocumented."], "caption", nil, nil, indent)
    end
    scroll.y = scroll.y + 4
    textRow(scroll, L["Objectives"], nil, nil, GOLD, indent)
    local objectives = JD:GetQuestObjectives(questID, details.objectives)
    if objectives and #objectives > 0 then
        renderObjectives(scroll, objectives, indent)
    else
        textRow(scroll, L["Objectives are undocumented."], "caption", nil, nil, indent)
    end
end

local function renderPrerequisites(view, scroll, prerequisites, depth, ancestors)
    local path = view.prerequisitePath
    local indent = math.min((depth - 1) * 16, 64)
    local titleCounts = {}
    local titles = {}
    for _, quest in ipairs(prerequisites or {}) do
        local title = JD:GetQuestName(quest)
        titles[quest] = title
        titleCounts[title] = (titleCounts[title] or 0) + 1
    end
    local function toggle(id)
        local opens = path[depth] ~= id
        for index = #path, depth, -1 do
            path[index] = nil
        end
        if opens then
            path[depth] = id
        end
        view:Render(view.instance, view.difficulty)
    end

    for index, quest in ipairs(prerequisites or {}) do
        if not ancestors[quest.id] then
            local expanded = path[depth] == quest.id
            local title = titles[quest]
            if titleCounts[title] > 1 then
                title = title .. "  ·  " .. L["Step %d"]:format(index)
            end
            questCard(scroll, "prerequisite", quest, title, expanded, toggle, indent)
            if expanded then
                local details = JD.QuestDetails and JD.QuestDetails[quest.id]
                renderPrerequisiteDetails(view, scroll, quest.id, details, indent + 14)
                if details and details.prerequisites then
                    ancestors[quest.id] = true
                    renderPrerequisites(view, scroll, details.prerequisites, depth + 1, ancestors)
                    ancestors[quest.id] = nil
                end
                scroll.y = scroll.y + 15
            end
        end
    end
end

local function newQuestSummary(parent)
    local row = CreateFrame("Frame", nil, parent)
    Theme.ApplySurface(row, COLORS.raised, COLORS.border, "ornate")
    local emblem = CreateFrame("Frame", nil, row)
    emblem:SetWidth(48)
    emblem:SetHeight(48)
    emblem:SetPoint("LEFT", row, "LEFT", 13, 0)
    Theme.ApplySurface(emblem, COLORS.inset, COLORS.border, "icon")
    local icon = Theme.Icon(emblem, "quest", 31)
    icon:SetPoint("CENTER", emblem, "CENTER")
    row.label = newLabel(row, "GameFontNormalLarge")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 73, -10)
    row.label:SetTextColor(unpack(GOLD))
    row.statusBadge = newQuestStatus(row)
    row.statusBadge:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -8)
    row.meta = newLabel(row, "GameFontHighlightSmall")
    row.meta:SetPoint("LEFT", row.statusBadge, "RIGHT", 8, 0)
    row.meta:SetTextColor(unpack(MUTED))
    row.override = Theme.Button(row, "", 106, 23)
    row.override:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -10, 8)
    row.override:SetScript("OnClick", openQuestOverride)
    return row
end

local function renderQuestSummary(view, scroll, quest)
    local row = nextRow(scroll, "questSummary", newQuestSummary, 64)
    local textWidth = math.max(1, row:GetWidth() - 86)
    row.label:SetWidth(textWidth)
    row.label:SetText(JD:GetQuestName(quest))
    local status = JD:GetQuestDisplayStatus(quest)
    local caption = JD.QuestStatusNames[status] or L["Unknown"]
    local progress = JD:GetQuestProgress(quest.id)
    if progress and progress ~= caption then
        caption = caption .. "  ·  " .. progress
    end
    setQuestStatus(row.statusBadge, status, caption)
    bindQuestOverride(row.override, view, quest.id)

    local details = {}
    if quest.level and quest.level > 0 then
        details[#details + 1] = L["Required level %d"]:format(quest.level)
    end
    if quest.repeatable then
        details[#details + 1] = L[REPEATABILITY[quest.repeatable] or "Repeatable"]
    end
    local height = math.max(64, row.label:GetStringHeight() + 48)
    if #details > 0 then
        local available = textWidth - row.statusBadge:GetWidth() - row.override:GetWidth() - 15
        row.meta:ClearAllPoints()
        if available < 125 then
            row.meta:SetPoint("TOPLEFT", row.statusBadge, "BOTTOMLEFT", 0, -4)
            row.meta:SetWidth(math.max(1, textWidth - row.override:GetWidth() - 12))
        else
            row.meta:SetPoint("LEFT", row.statusBadge, "RIGHT", 8, 0)
            row.meta:SetWidth(available)
        end
        row.meta:SetText(table.concat(details, "  ·  "))
        row.meta:Show()
        if available < 125 then
            height = height + row.meta:GetStringHeight() + 5
        else
            height = height + math.max(0, row.meta:GetStringHeight() - row.statusBadge:GetHeight())
        end
    else
        row.meta:Hide()
    end
    row:SetHeight(height)
    scroll.y = scroll.y + height - 64 + 2
end

local function newRewardRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.tiles = {}
    for index = 1, 2 do
        local tile = CreateFrame("Button", nil, row)
        Theme.ApplySurface(tile, COLORS.raised, COLORS.border)
        tile.icon = Theme.Icon(tile, "reward", 27)
        tile.icon:SetPoint("TOPLEFT", tile, "TOPLEFT", 8, -8)
        tile.label = newLabel(tile, "GameFontHighlight")
        tile.label:SetPoint("TOPLEFT", tile.icon, "TOPRIGHT", 9, 0)
        tile.details = newLabel(tile, "GameFontHighlightSmall")
        tile.details:SetPoint("TOPLEFT", tile.label, "BOTTOMLEFT", 0, -3)
        tile.details:SetTextColor(unpack(MUTED))
        tile:SetScript("OnEnter", function(self)
            if self.id then showLinkTooltip(self) end
        end)
        tile:SetScript("OnLeave", hideTooltip)
        tile:SetScript("OnHide", hideTooltip)
        tile:SetScript("OnClick", function(self)
            if self.id then clickLink(self) end
        end)
        row.tiles[index] = tile
    end
    return row
end

local function renderRewards(view, scroll, quest, sourceItems)
    local rewards = {}
    if quest.rewardText then
        rewards[#rewards + 1] = { name = quest.rewardText }
    end
    for _, reward in ipairs(sourceItems or {}) do
        rewards[#rewards + 1] = reward
    end
    for index = 1, #rewards, 2 do
        local row = nextRow(scroll, "reward", newRewardRow, 44)
        local paired = rewards[index + 1] ~= nil
        local width = paired and (row:GetWidth() - 8) / 2 or row:GetWidth()
        local height = 44
        for column, tile in ipairs(row.tiles) do
            local reward = rewards[index + column - 1]
            if reward then
                tile:ClearAllPoints()
                tile:SetPoint("TOPLEFT", row, "TOPLEFT", (column - 1) * (width + 8), 0)
                tile:SetWidth(width)
                tile.id = reward.id
                tile.kind = "item"
                local name = reward.name and JD:LocalizedText(reward.name)
                local r, g, b = unpack(LIGHT)
                local metadata = {}
                if reward.id then
                    local info = resolveItem(view, reward)
                    name = info.name
                    if info.quality then r, g, b = GetItemQualityColor(info.quality) end
                    Theme.SetIcon(tile.icon, info.texture or UNKNOWN_ICON)
                    if info.subtype or info.category then metadata[#metadata + 1] = info.subtype or info.category end
                    if info.level and info.level > 0 then metadata[#metadata + 1] = L["Item level %d"]:format(info.level) end
                else
                    Theme.SetIcon(tile.icon, "reward")
                end
                if reward.count and reward.count > 1 then
                    name = name .. " ×" .. reward.count
                end
                if reward.choice then metadata[#metadata + 1] = L["Of your choice"] end
                local note = reward.difficultyNotes and reward.difficultyNotes[view.difficulty] or reward.note
                if note then metadata[#metadata + 1] = JD:LocalizedText(note) end
                tile.label:SetWidth(math.max(1, width - 52))
                tile.label:SetText(name)
                tile.label:SetTextColor(r, g, b)
                tile:Show()
                local tileHeight = tile.label:GetStringHeight() + 17
                if #metadata > 0 then
                    tile.details:SetWidth(math.max(1, width - 52))
                    tile.details:SetText(table.concat(metadata, "  ·  "))
                    tile.details:Show()
                    tileHeight = tileHeight + tile.details:GetStringHeight() + 3
                else
                    tile.details:Hide()
                end
                height = math.max(height, tileHeight)
            else
                tile:Hide()
                tile.id = nil
            end
        end
        for _, tile in ipairs(row.tiles) do tile:SetHeight(height) end
        row:SetHeight(height)
        scroll.y = scroll.y + height - 44 + 5
    end
end

local function moneyText(copper)
    return (GetCoinTextureString and GetCoinTextureString(copper)) or L["%d copper"]:format(copper)
end

local function renderQuest(view, scroll, quest, hasQuests)
    if not quest then
        local message = hasQuests and L["Select a quest from the list."]
            or L["No quests are listed for your faction and this difficulty."]
        textRow(scroll, message, "caption")
        return
    end

    renderQuestSummary(view, scroll, quest)
    local reference = JD.QuestReference and JD.QuestReference[quest.id]
    if reference and reference.events then
        textRow(scroll, L["Availability depends on an in-game event."], "caption")
    end
    if reference and reference.starts and #reference.starts > 0 then
        sectionRow(scroll, L["Quest start"], nil, false, "quest")
        renderQuestActors(scroll, reference.starts, quest.id, nil, quest.map)
    elseif quest.giver or quest.map then
        sectionRow(scroll, L["Quest start"], nil, false, "quest")
        renderQuestSource(scroll, quest)
    end
    local questDetails = JD.QuestDetails and JD.QuestDetails[quest.id]
    local objectives = JD:GetQuestObjectives(quest.id, questDetails and questDetails.objectives)
    if objectives and #objectives > 0 then
        sectionRow(scroll, L["Objectives"], nil, false, "objective")
        renderObjectives(scroll, objectives)
    end
    if reference and reference.ends and #reference.ends > 0 then
        sectionRow(scroll, L["Quest turn-in"], nil, false, "quest")
        renderQuestActors(scroll, reference.ends, quest.id)
    end
    local additionalRewards = reference and (reference.money or reference.xpBase
        or reference.displaySpell or reference.reputation)
    local sourceItems = quest.rewards and #quest.rewards > 0 and quest.rewards or (reference and reference.items)
    if quest.rewardText or (sourceItems and #sourceItems > 0) or additionalRewards then
        sectionRow(scroll, L["Rewards"], nil, true, "reward")
        renderRewards(view, scroll, quest, sourceItems)
        if additionalRewards then
            textRow(scroll, L["Reference rewards. Values may vary by character and server."], "caption")
            if reference.money then
                textRow(scroll, L["Money: %s"]:format(moneyText(reference.money)))
            end
            if reference.xpBase then
                textRow(scroll, L["Base experience: %d"]:format(reference.xpBase))
            end
            for _, reward in ipairs(reference.reputation or {}) do
                local name = JD:UsesClientLocale() and GetFactionInfoByID and GetFactionInfoByID(reward.faction)
                textRow(scroll, L["Reputation: %s"]:format(("%s (%+d)"):format(name or reward.name, reward.amount)))
            end
            if reference.displaySpell then
                local id = reference.displaySpell
                local _, _, icon = GetSpellInfo(id)
                linkRow(scroll, "spell", id, JD:GetLocalizedSpell(id), icon)
            end
        end
    end
    local prerequisites = quest.prerequisites or (questDetails and questDetails.prerequisites)
    if quest.requirementText or (prerequisites and #prerequisites > 0) or (reference and reference.cost) then
        sectionRow(scroll, L["Prerequisites"], nil, false, "expansion")
        if quest.requirementText then
            textRow(scroll, JD:LocalizedText(quest.requirementText))
        end
        if reference and reference.cost then
            textRow(scroll, L["Quest cost: %s"]:format(moneyText(reference.cost)))
        end
        renderPrerequisites(view, scroll, prerequisites, 1, { [quest.id] = true })
    end
end

local function showEnlargedEntrance(button)
    local view = button.view
    local overlay = view.entryZoom
    if not overlay then
        overlay = CreateFrame("Frame", nil, view.detailWell)
        overlay:SetAllPoints(view.detailWell)
        overlay:SetFrameLevel(view.detailWell:GetFrameLevel() + 20)
        overlay:EnableMouse(true)
        Theme.ApplySurface(overlay, COLORS.window, COLORS.metal, "ornate")
        overlay.label = newLabel(overlay, "GameFontNormalLarge")
        overlay.label:SetPoint("TOPLEFT", overlay, "TOPLEFT", 20, -14)
        overlay.label:SetTextColor(unpack(GOLD))
        overlay.preview = JD:CreateEntryMapPreview(overlay)
        overlay.preview:SetPoint("CENTER", overlay, "CENTER", 0, -15)
        overlay.close = Theme.Button(overlay, L["Close"], 84, 26)
        overlay.close:SetPoint("TOPRIGHT", overlay, "TOPRIGHT", -14, -10)
        overlay.close:SetScript("OnClick", function() overlay:Hide() end)
        view.entryZoom = overlay
    end
    local width, height = view.detailWell:GetWidth(), view.detailWell:GetHeight()
    overlay.label:SetWidth(math.max(1, width - 126))
    overlay.label:SetText(button.pinLabel)
    overlay.preview:Render(button.location, math.max(1, width - 42), math.max(1, height - 76))
    overlay:Show()
end

local function newEntranceCard(parent)
    local row = newMapRow(parent)
    Theme.ApplySurface(row, COLORS.raised, COLORS.border, "ornate")
    row.label = newLabel(row, "GameFontNormalLarge")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 16, -17)
    row.label:SetTextColor(unpack(GOLD))
    row.zone = newLabel(row, "GameFontHighlight")
    row.zone:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -6)
    row.zone:SetTextColor(unpack(MUTED))
    row.coordinatesLabel = newLabel(row, "GameFontHighlightSmall")
    row.coordinatesLabel:SetText(L["Coordinates"])
    row.coordinatesLabel:SetTextColor(unpack(MUTED))
    row.coords = newLabel(row, "GameFontNormalLarge")
    row.coords:SetPoint("TOPLEFT", row.coordinatesLabel, "BOTTOMLEFT", 0, -5)
    row.coords:SetTextColor(unpack(LIGHT))

    row.button:ClearAllPoints()
    row.button:SetWidth(158)
    row.button:SetPoint("TOPLEFT", row.coords, "BOTTOMLEFT", 0, -18)
    row.zoom = Theme.Button(row, L["Enlarge"], 84, 29)
    row.zoom:SetPoint("LEFT", row.button, "RIGHT", 8, 0)
    row.zoom:SetScript("OnClick", showEnlargedEntrance)
    row.preview = JD:CreateEntryMapPreview(row)
    row.preview:SetPoint("RIGHT", row, "RIGHT", -16, 0)
    local divider = row:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("TOPRIGHT", row.preview, "TOPLEFT", -9, 0)
    divider:SetPoint("BOTTOMRIGHT", row.preview, "BOTTOMLEFT", -9, 0)
    divider:SetWidth(1)
    divider:SetTexture(unpack(COLORS.divider))
    return row
end

local function renderEntrance(view, scroll, entrance, title)
    local row = nextRow(scroll, "entrance", newEntranceCard, 214)
    local width = row:GetWidth()
    local previewWidth = math.max(1, math.min(336, math.floor((width - 48) * 0.46)))
    local previewHeight = math.max(1, math.floor(previewWidth * 0.625))
    local textWidth = math.max(1, width - previewWidth - 52)
    local _, areaName = row.preview:Render(entrance, previewWidth, previewHeight)
    local zoneName = JD:GetLocalizedZoneName(entrance.areaID, entrance.zoneName or areaName)
    row.label:SetWidth(textWidth)
    row.label:SetText(title)
    row.coordinatesLabel:ClearAllPoints()
    local zoneHeight = 0
    if zoneName then
        row.zone:SetWidth(textWidth)
        row.zone:SetText(zoneName)
        row.zone:Show()
        row.coordinatesLabel:SetPoint("TOPLEFT", row.zone, "BOTTOMLEFT", 0, -15)
        zoneHeight = row.zone:GetStringHeight() + 6
    else
        row.zone:Hide()
        row.coordinatesLabel:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -15)
    end
    row.coords:SetWidth(textWidth)
    row.coords:SetText(JD:FormatMapCoordinates(entrance))
    row.button.location = entrance
    row.button.pinLabel = title
    row.zoom.location, row.zoom.pinLabel, row.zoom.view = entrance, title, view
    local textHeight = row.label:GetStringHeight() + zoneHeight
        + row.coordinatesLabel:GetStringHeight() + row.coords:GetStringHeight() + row.button:GetHeight() + 38
    local height = math.max(previewHeight, textHeight) + 32
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 16, -math.floor((height - textHeight) / 2))
    row:SetHeight(height)
    scroll.y = scroll.y + height - 214 + 12
    if entrance.accessQuest then
        textRow(scroll, L["Complete “%s”"]:format(JD:GetQuestName(entrance.accessQuest)), "caption")
    end
end

local function renderAccessConditions(view, scroll)
    local byDifficulty = JD.AccessConditions and JD.AccessConditions[view.instance.mapID]
    local conditions = byDifficulty and byDifficulty[view.difficulty]
    if not conditions then
        return
    end

    local faction = UnitFactionGroup("player")
    local visible = {}
    for _, requirement in ipairs(conditions) do
        if not requirement.faction or requirement.faction == faction then
            local label
            if requirement.kind == "achievement" then
                local key = ACCESS_ACHIEVEMENTS[requirement.id]
                local name
                if JD:UsesClientLocale() and GetAchievementInfo then
                    local _, title = GetAchievementInfo(requirement.id)
                    name = title
                end
                name = name or (key and L[key]) or L["Achievement %d"]:format(requirement.id)
                label = L["Earn the achievement “%s”"]:format(name)
            elseif requirement.kind == "quest" then
                local name = JD:GetQuestName(requirement) or L["Quest %d"]:format(requirement.id)
                label = L["Complete “%s”"]:format(name)
            else
                local name = JD:GetLocalizedItem(requirement.id, requirement.name) or L["Item %d"]:format(requirement.id)
                label = L["Have “%s”"]:format(name)
            end
            if requirement.leaderOnly then label = L["%s (group leader)"]:format(label) end
            visible[#visible + 1] = label
        end
    end
    if #visible > 0 then
        sectionRow(scroll, L["Entry requirements"], nil, false, "locked")
        textRow(scroll, L["Reference requirements for 3.3.5a. Server rules may vary."], "caption")
        for _, label in ipairs(visible) do
            textRow(scroll, "• " .. label)
        end
    end
end

local function entranceName(entrance, instance, index)
    if entrance.npcID and entrance.labelKey then
        return L[entrance.labelKey]:format(JD:GetCreatureName(entrance.npcID, entrance.npcName))
    end
    if entrance.routeMapID then
        local route = JD:GetInstanceByMapID(entrance.routeMapID)
        return L["Approach via %s"]:format(route and JD:GetInstanceName(route) or entrance.routeName)
    end
    if entrance.routeWingID then
        return L["Approach via %s"]:format(JD:GetWingName({ wingID = entrance.routeWingID }))
    end
    if entrance.labelKey then return L[entrance.labelKey] end
    if entrance.label and entrance.label ~= "Entrée : " .. instance.name then
        return JD:LocalizedText(entrance.label)
    end
    if index then
        return L["Entrance %d"]:format(index)
    end
    return L["Entrance: %s"]:format(JD:GetInstanceName(instance))
end

local function renderEntry(view, scroll)
    local instance = view.instance
    if instance.maxPlayers then
        textRow(scroll, L["Up to %d players"]:format(instance.maxPlayers), "caption")
        for _, wing in ipairs(instance.wings or {}) do
            if wing.groupSize then
                textRow(scroll, L["%s · %d-player group"]:format(JD:GetWingName(wing), wing.groupSize), "caption")
            end
        end
    end
    if instance.description then
        textRow(scroll, JD:LocalizedText(instance.description))
    end
    if instance.entrances and #instance.entrances > 1 then
        sectionRow(scroll, L["Instance entrances"], nil, true, "entrance")
        for index, entrance in ipairs(instance.entrances) do
            renderEntrance(view, scroll, entrance, entranceName(entrance, instance, index))
        end
    elseif instance.entrance then
        sectionRow(scroll, L["Instance entrances"], nil, true, "entrance")
        renderEntrance(view, scroll, instance.entrance, entranceName(instance.entrance, instance))
    else
        textRow(scroll, L["The entrance location is undocumented."], "caption")
    end
    renderAccessConditions(view, scroll)
end

local function installFilter(view, button, options, key, allLabel)
    button:SetScript("OnClick", function(self)
        local entries = {}
        local font = Theme.FontObject("GameFontHighlightSmallLeft")
        for _, choice in ipairs(options) do
            local value, label = choice.key, L[choice.text]
            local buttonText = value == "all" and allLabel or (choice.buttonText and L[choice.buttonText]) or label
            entries[#entries + 1] = {
                text = label,
                fontObject = font,
                checked = view[key] == value,
                func = function()
                    view[key] = value
                    self:SetText(buttonText)
                    view:Render(view.instance, view.difficulty, true)
                end,
            }
        end
        EasyMenu(entries, view.menu, self, 0, 0, "MENU", 5)
    end)
end

local function makeFilter(view, key, caption, options, width, offset, allLabel)
    local bar = view.filterBar
    local label = newLabel(bar, "GameFontHighlightSmall")
    label:SetPoint("TOPLEFT", bar, "TOPLEFT", offset, 0)
    label:SetText(caption)
    label:SetTextColor(unpack(MUTED))

    local button = Theme.Button(bar, allLabel, width, 25)
    button:SetPoint("TOPLEFT", bar, "TOPLEFT", offset, -16)
    local text = button:GetFontString()
    text:SetJustifyH("LEFT")
    text:SetPoint("TOPLEFT", button, "TOPLEFT", 9, 0)
    text:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -22, 0)
    local arrow = Theme.Icon(button, "arrow", 12)
    arrow:SetPoint("RIGHT", button, "RIGHT", -4, 0)
    installFilter(view, button, options, key, allLabel)
    return button
end

local function makeLootSearch(view)
    local searchWell = makeWell(view.filterBar, COLORS.inset, "icon")
    searchWell:SetWidth(246)
    searchWell:SetHeight(26)
    searchWell:SetPoint("TOPLEFT", view.filterBar, "TOPLEFT", 0, -49)
    local icon = Theme.Icon(searchWell, "search", 14)
    icon:SetPoint("LEFT", searchWell, "LEFT", 7, 0)
    local placeholder = newLabel(searchWell, "GameFontHighlightSmall")
    placeholder:SetPoint("LEFT", icon, "RIGHT", 7, 0)
    placeholder:SetText(L["Search for an item"])
    placeholder:SetTextColor(unpack(MUTED))

    local input = CreateFrame("EditBox", nil, searchWell)
    input:SetPoint("TOPLEFT", searchWell, "TOPLEFT", 27, -1)
    input:SetPoint("BOTTOMRIGHT", searchWell, "BOTTOMRIGHT", -6, 1)
    input:SetAutoFocus(false)
    input:EnableMouse(true)
    input:SetFontObject(Theme.FontObject("GameFontHighlight"))
    input:SetTextColor(unpack(LIGHT))
    input:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        if text == "" then
            placeholder:Show()
        else
            placeholder:Hide()
        end
        if view.search ~= text then
            view.search = text
            view.searchDelay = 0.12
        end
    end)
    local function clearFocus(self)
        self:ClearFocus()
    end
    input:SetScript("OnEnterPressed", clearFocus)
    input:SetScript("OnEscapePressed", clearFocus)
    input:SetScript("OnHide", clearFocus)
    return input
end

local function makeLootToggle(view, key, label, width, offset)
    local button = Theme.Button(view.filterBar, label, width, 26)
    button:SetPoint("TOPLEFT", view.filterBar, "TOPLEFT", offset, -49)
    button:SetScript("OnClick", function(self)
        view[key] = not view[key]
        Theme.SetButtonSelected(self, view[key])
        view:Render(view.instance, view.difficulty, true)
    end)
    return button
end

local function renderTabs(view, instance, difficulty, resetContent)
    if not instance then
        return
    end
    local changedInstance = view.instance ~= instance
    local changedDifficulty = view.difficulty ~= difficulty
    local changedTab = view.lastTab ~= view.tab
    if view.entryZoom and (changedTab or changedInstance or changedDifficulty) then
        view.entryZoom:Hide()
    end
    if changedInstance then
        view.boss = nil
        view.lootBoss = nil
        view.lootAll = false
        view.questID = nil
        view.prerequisitePath = {}
    end
    view.instance = instance
    view.difficulty = difficulty
    view.lastTab = view.tab
    view.pendingItems = {}
    view.model:Hide()
    view.modelWell:Hide()

    local bosses, available = {}, {}
    for _, boss in ipairs(instance.bosses or {}) do
        if JD:MatchesDifficulty(boss, difficulty) then
            bosses[#bosses + 1] = boss
            available[boss] = true
        end
    end
    if not available[view.boss] then
        view.boss = bosses[1]
    end
    if not view.lootAll and not available[view.lootBoss] then
        view.lootBoss = view.boss
    end

    for key, button in pairs(view.tabButtons) do
        local selected = key == view.tab
        Theme.SetButtonSelected(button, selected)
        if selected then
            button.accent:Show()
        else
            button.accent:Hide()
        end
    end
    local isLoot = view.tab == "loot"
    local isQuestTab = view.tab == "quests"
    local showList = view.tab == "boss" or isLoot or isQuestTab
    local listWidth = isQuestTab and QUEST_RAIL_WIDTH or RAIL_WIDTH
    if showList then
        view.listWell:SetWidth(listWidth)
        view.listCaption:SetText(isQuestTab and L["Quests"] or L["Encounters"])
        Theme.SetIcon(view.listIcon, isQuestTab and "quest" or "shield")
        view.listWell:Show()
    else
        view.listWell:Hide()
    end
    if isLoot then
        view.filterBar:Show()
        view.roleButton:Show()
        view.slotButton:Show()
    else
        view.filterBar:Hide()
        view.roleButton:Hide()
        view.slotButton:Hide()
    end
    view.detailWell:SetPoint("TOPLEFT", view, "TOPLEFT", showList and listWidth + RAIL_GAP or 0, CONTENT_TOP)
    view.detail:SetPoint("TOPLEFT", view.detailWell, "TOPLEFT", PANE_INSET,
        -(isLoot and FILTER_INSET or PANE_INSET))

    local quests, selectedQuest
    local resetScroll = changedInstance or changedDifficulty or changedTab
    if isQuestTab then
        quests = JD:GetQuests(instance, difficulty)
        beginRows(view.list)
        selectedQuest = renderQuestList(view, view.list, quests)
        endRows(view.list, resetScroll)
    elseif showList then
        local list = view.list
        beginRows(list)
        local function pickBoss(boss)
            view.boss = boss
            view.lootBoss = boss
            view.lootAll = false
            view:Render(instance, difficulty, true)
        end
        if isLoot then
            listRow(list, L["Entire instance"], false, not view.lootBoss, true, function()
                view.lootBoss = nil
                view.lootAll = true
                view:Render(instance, difficulty, true)
            end)
        end
        local previousWing
        for _, boss in ipairs(bosses) do
            if boss.wing and boss.wing ~= previousWing then
                list.y = list.y + 3
                textRow(list, JD:GetWingName(boss), "caption", nil, GOLD)
            end
            previousWing = boss.wing
            local visible = JD:IsBossDiscovered(instance, boss)
            local selected = (isLoot and view.lootBoss == boss) or (not isLoot and view.boss == boss)
            local label = visible and JD:GetBossName(boss) or L["??? - Not discovered"]
            listRow(list, label, boss, selected, visible, pickBoss)
        end
        endRows(list, resetScroll)
    end

    local detail = view.detail
    beginRows(detail)
    if view.tab == "boss" then
        renderBoss(view, detail)
    elseif isLoot then
        view.searchDelay = nil
        renderLoot(view, detail, bosses)
    elseif isQuestTab then
        renderQuest(view, detail, selectedQuest, #quests > 0)
    else
        renderEntry(view, detail)
    end
    endRows(detail, resetScroll or resetContent)
end

function JD:CreateTabs(parent)
    local view = CreateFrame("Frame", nil, parent)
    view:SetAllPoints(parent)
    view:SetScript("OnHide", function(self)
        if self.entryZoom then self.entryZoom:Hide() end
    end)
    view.tab = "boss"
    view.role = "all"
    view.slot = "all"
    view.quality = "all"
    view.armor = "all"
    view.search = ""
    view.classOnly = false
    view.equipmentOnly = false
    view.Render = renderTabs
    function view:OpenQuest(questID)
        if not self.instance or not questID then
            return false
        end
        self.tab = "quests"
        self.questID = questID
        self.prerequisitePath = {}
        self:Render(self.instance, self.difficulty, true)
        return self.questID == questID
    end
    view.tabButtons = {}
    view.menu = CreateFrame("Frame", "DungeonCodexDetailFilter", view, "UIDropDownMenuTemplate")

    local strip = makeWell(view, COLORS.inset, "banner")
    strip:SetPoint("TOPLEFT", view, "TOPLEFT")
    strip:SetPoint("TOPRIGHT", view, "TOPRIGHT")
    strip:SetHeight(39)
    local gap, padding = 6, 5
    local tabWidth = math.floor((parent:GetWidth() - 2 * padding - (#TABS - 1) * gap) / #TABS)
    local offset = padding
    for _, tab in ipairs(TABS) do
        local key = tab.key
        local button = Theme.Button(strip, L[tab.text], tabWidth, 29)
        button:SetPoint("TOPLEFT", strip, "TOPLEFT", offset, -5)
        local icon = Theme.Icon(button, tab.icon, 16)
        icon:SetPoint("LEFT", button, "LEFT", 9, 0)
        button:GetFontString():SetPoint("TOPLEFT", button, "TOPLEFT", 25, 0)
        button.accent = button:CreateTexture(nil, "OVERLAY")
        button.accent:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 2, 1)
        button.accent:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 1)
        button.accent:SetHeight(2)
        button.accent:SetTexture(unpack(GOLD))
        button:SetScript("OnClick", function()
            if key ~= view.tab then
                view.tab = key
                view:Render(view.instance, view.difficulty, true)
            end
        end)
        view.tabButtons[key] = button
        offset = offset + tabWidth + gap
    end

    view.listWell = makeWell(view, COLORS.inset, "ornate")
    view.listWell:SetWidth(RAIL_WIDTH)
    view.listWell:SetPoint("TOPLEFT", view, "TOPLEFT", 0, CONTENT_TOP)
    view.listWell:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", 0, 0)
    view.listIcon = Theme.Icon(view.listWell, "shield", 16)
    view.listIcon:SetPoint("TOPLEFT", view.listWell, "TOPLEFT", PANE_INSET, -11)
    view.listCaption = newLabel(view.listWell, "GameFontNormal")
    view.listCaption:SetPoint("LEFT", view.listIcon, "RIGHT", 7, 0)
    view.listCaption:SetTextColor(unpack(GOLD))
    local railRule = Theme.Rule(view.listWell)
    railRule:SetPoint("TOPLEFT", view.listWell, "TOPLEFT", PANE_INSET, -34)
    railRule:SetPoint("TOPRIGHT", view.listWell, "TOPRIGHT", -PANE_INSET, -34)
    view.list = makeScroll(view.listWell, "EncounterScroll", 40)

    view.detailWell = makeWell(view, nil, "ornate")
    view.detailWell:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", 0, 0)
    view.detail = makeScroll(view.detailWell, "DetailScroll")

    local overview = newBossOverview(view.detail.canvas)
    view.detail.pool.bossOverview = {overview}
    view.modelWell = overview.modelWell
    view.model = overview.model
    overview:Hide()
    view.modelWell:Hide()
    view.model:Hide()
    view.onPortraitReady = function()
        if view.tab == "boss" and view.instance then
            view:Render(view.instance, view.difficulty)
        end
    end

    view.filterBar = CreateFrame("Frame", nil, view.detailWell)
    view.filterBar:SetHeight(84)
    view.filterBar:SetPoint("TOPLEFT", view.detailWell, "TOPLEFT", PANE_INSET, -10)
    view.filterBar:SetPoint("TOPRIGHT", view.detailWell, "TOPRIGHT", -PANE_INSET, -10)
    local filterRule = Theme.Rule(view.filterBar)
    filterRule:SetPoint("BOTTOMLEFT", view.filterBar, "BOTTOMLEFT")
    filterRule:SetPoint("BOTTOMRIGHT", view.filterBar, "BOTTOMRIGHT")
    view.roleButton = makeFilter(view, "role", L["Role"], ROLES, 122, 0, L["All"])
    view.slotButton = makeFilter(view, "slot", L["Slot"], SLOTS, 154, 134, L["All"])
    view.qualityButton = makeFilter(view, "quality", L["Quality"], LootFilters.Qualities, 122, 300, L["All"])
    view.armorButton = makeFilter(view, "armor", L["Armor type"], LootFilters.ArmorTypes, 140, 434, L["All"])
    view.lootSearch = makeLootSearch(view)
    view.classButton = makeLootToggle(view, "classOnly", L["My class"], 128, 258)
    view.equipmentButton = makeLootToggle(view, "equipmentOnly", L["Equippable items"], 176, 398)
    view.filterBar:Hide()

    local elapsed = 0
    view:SetScript("OnUpdate", function(self, delta)
        if self.searchDelay then
            self.searchDelay = self.searchDelay - delta
            if self.searchDelay <= 0 then
                self.searchDelay = nil
                if self.tab == "loot" and self.instance then
                    self:Render(self.instance, self.difficulty, true)
                    return
                end
            end
        end
        if not self.pendingItems or not next(self.pendingItems) then
            return
        end
        elapsed = elapsed + delta
        if elapsed < 1 then
            return
        end
        elapsed = 0
        for id in pairs(self.pendingItems) do
            if GetItemInfo(id) then
                self:Render(self.instance, self.difficulty)
                return
            end
        end
    end)
    return view
end
