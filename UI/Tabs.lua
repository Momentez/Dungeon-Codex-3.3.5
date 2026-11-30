local JD = JournalDeDonjon
local Theme = JD.Theme
local COLORS = Theme.colors

local TABS = {
    { key = "boss", text = "Boss et compétences" },
    { key = "loot", text = "Butin" },
    { key = "quests", text = "Quêtes et prérequis" },
    { key = "map", text = "Entrée et carte" },
}

local RAIL_WIDTH, QUEST_RAIL_WIDTH, RAIL_GAP = 232, 262, 12
local CONTENT_TOP, PANE_INSET, FILTER_INSET = -48, 12, 72

local ROLES = {
    { key = "all", text = "Tous les rôles" },
    { key = "tank", text = "Tank" },
    { key = "heal", text = "Soigneur" },
    { key = "dps", text = "DPS" },
}

local SLOTS = {
    { key = "all", text = "Tous les emplacements" },
    { key = "INVTYPE_HEAD", text = "Tête" },
    { key = "INVTYPE_NECK", text = "Cou" },
    { key = "INVTYPE_SHOULDER", text = "Épaules" },
    { key = "INVTYPE_CLOAK", text = "Dos" },
    { key = "INVTYPE_CHEST", text = "Torse" },
    { key = "INVTYPE_WRIST", text = "Poignets" },
    { key = "INVTYPE_HAND", text = "Mains" },
    { key = "INVTYPE_WAIST", text = "Taille" },
    { key = "INVTYPE_LEGS", text = "Jambes" },
    { key = "INVTYPE_FEET", text = "Pieds" },
    { key = "INVTYPE_FINGER", text = "Doigt" },
    { key = "INVTYPE_TRINKET", text = "Bijou" },
    { key = "INVTYPE_WEAPON", text = "Arme de mêlée" },
    { key = "INVTYPE_SHIELD", text = "Bouclier" },
    { key = "INVTYPE_HOLDABLE", text = "Tenu en main gauche" },
    { key = "INVTYPE_RANGED", text = "Arme à distance / relique" },
    { key = "other", text = "Autres objets" },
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
    daily = "Journalière",
    weekly = "Hebdomadaire",
    other = "Répétable",
}

local function makeWell(parent, fill)
    local well = CreateFrame("Frame", nil, parent)
    Theme.ApplySurface(well, fill)
    return well
end

local function makeScroll(frame, suffix, topInset)
    local scroll = CreateFrame("ScrollFrame", "JournalDeDonjon" .. suffix, frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", PANE_INSET, -(topInset or PANE_INSET))
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -29, PANE_INSET)
    scroll.scrollBarHideable = true
    scroll:EnableMouseWheel(true)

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
    local label = parent:CreateFontString(nil, "ARTWORK", font)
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
    row.label:SetFontObject(font)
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
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -9)
    row:SetScript("OnClick", function(self)
        self.action(self.value)
    end)
    return row
end

local function newBossListRow(parent)
    local row = newListRow(parent)
    local rail = row:CreateTexture(nil, "ARTWORK")
    rail:SetPoint("TOPLEFT", row, "TOPLEFT")
    rail:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT")
    rail:SetWidth(3)
    rail:SetTexture(unpack(GOLD))
    row.rail = rail
    return row
end

local function listRow(scroll, label, value, selected, visible, action)
    local row = nextRow(scroll, "list", newBossListRow, 36)
    row.label:SetWidth(math.max(1, row:GetWidth() - 24))
    row.label:SetText(label)
    row.label:SetTextColor(unpack(visible and (selected and GOLD or LIGHT) or MUTED))
    row.selected:SetTexture(unpack(selected and COLORS.selected or COLORS.panel))
    if selected then
        row.rail:Show()
    else
        row.rail:Hide()
    end
    local height = math.max(36, row.label:GetStringHeight() + 18)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 36 + 3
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
    Theme.ApplySurface(row, COLORS.raised, COLORS.divider)

    local iconWell = makeWell(row, COLORS.inset)
    iconWell:SetWidth(36)
    iconWell:SetHeight(36)
    iconWell:SetPoint("TOPLEFT", row, "TOPLEFT", 9, -9)
    row.icon = iconWell:CreateTexture(nil, "ARTWORK")
    row.icon:SetPoint("TOPLEFT", iconWell, "TOPLEFT", 1, -1)
    row.icon:SetPoint("BOTTOMRIGHT", iconWell, "BOTTOMRIGHT", -1, 1)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 55, -10)

    row.extra = newLabel(row, "GameFontHighlightSmall")
    row.extra:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -3)
    row.extra:SetTextColor(unpack(MUTED))
    row.note = newLabel(row, "GameFontHighlightSmall")
    row.note:SetTextColor(unpack(GOLD))
    row.level = newLabel(row, "GameFontHighlightSmall")
    row.level:SetPoint("TOPRIGHT", row, "TOPRIGHT", -10, -12)
    row.level:SetWidth(104)
    row.level:SetJustifyH("RIGHT")
    row.level:SetTextColor(unpack(MUTED))
    row:SetScript("OnEnter", showLinkTooltip)
    row:SetScript("OnLeave", hideTooltip)
    row:SetScript("OnHide", hideTooltip)
    row:SetScript("OnClick", clickLink)
    return row
end

local function linkRow(scroll, kind, id, label, texture, detail, r, g, b, metadata)
    local row = nextRow(scroll, "link", newLinkRow, 54)
    row.kind = kind
    row.id = id
    row.title = label
    local contentWidth = math.max(1, row:GetWidth() - 65)
    local level = metadata and metadata.level
    if level then
        row.level:SetText("Niv. d’objet " .. level)
        row.level:Show()
    else
        row.level:Hide()
    end
    row.label:SetWidth(math.max(1, contentWidth - (level and 114 or 0)))
    row.label:SetText(label)
    row.label:SetTextColor(r or LIGHT[1], g or LIGHT[2], b or LIGHT[3])
    row.icon:SetTexture(texture or UNKNOWN_ICON)
    row.extra:SetWidth(contentWidth)
    row.extra:SetText(detail or "")
    local hasDetail = detail and detail ~= ""
    local height = row.label:GetStringHeight() + 22
    if hasDetail then
        height = height + row.extra:GetStringHeight() + 3
    end
    local note = metadata and metadata.note
    if note then
        row.note:ClearAllPoints()
        row.note:SetPoint("TOPLEFT", hasDetail and row.extra or row.label, "BOTTOMLEFT", 0, -4)
        row.note:SetWidth(contentWidth)
        row.note:SetText(note)
        row.note:Show()
        height = height + row.note:GetStringHeight() + 4
    else
        row.note:Hide()
    end
    height = math.max(54, height)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 54 + 5
end

local function slotGroup(slot)
    if not slot then
        return nil
    end
    slot = SLOT_GROUPS[slot] or slot
    for _, choice in ipairs(SLOTS) do
        if slot == choice.key or slot == choice.text then
            return choice.key
        end
    end
    return "other"
end

local function resolveItem(view, entry)
    local name, _, rarity, level, _, category, subtype, _, slot, texture = GetItemInfo(entry.id)
    if not name then
        view.pendingItems[entry.id] = true
    end
    return name or entry.name or ("Objet " .. entry.id), rarity, level or entry.itemLevel,
        slot or entry.slot, texture, subtype and subtype ~= "" and subtype or category
end

local function showItem(view, scroll, entry, source, name, rarity, level, slot, texture, subtype)
    if not name then
        name, rarity, level, slot, texture, subtype = resolveItem(view, entry)
    end
    local parts = {}
    local slotLabel
    if slot and slot ~= "" then
        local group = slotGroup(slot)
        slotLabel = _G[slot] or (group ~= "other" and SLOT_NAMES[group]) or slot
        parts[#parts + 1] = slotLabel
    end
    if subtype and subtype ~= "" and subtype ~= slotLabel then
        parts[#parts + 1] = subtype
    end
    if source then
        parts[#parts + 1] = source
    end
    if entry.choice then
        parts[#parts + 1] = "Au choix"
    end
    local note = entry.difficultyNotes and entry.difficultyNotes[view.difficulty] or entry.note
    if entry.count and entry.count > 1 then
        name = name .. " ×" .. entry.count
    end
    local r, g, b
    if rarity then
        r, g, b = GetItemQualityColor(rarity)
    end
    linkRow(scroll, "item", entry.id, name, texture, table.concat(parts, "  ·  "), r, g, b, {
        level = level and level > 0 and level or nil,
        note = note,
    })
end

local function newMapRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.button = Theme.Button(row, "Voir sur la carte", 184, 29, "primary")
    row.button:SetPoint("TOPLEFT", row, "TOPLEFT", 2, -4)
    row.button:SetScript("OnClick", function(self)
        local _, message = JD:ShowMapPin(self.location, self.pinLabel)
        if message then
            DEFAULT_CHAT_FRAME:AddMessage(message)
        end
    end)
    return row
end

local function showMapButton(scroll, location, label, indent)
    local row = nextRow(scroll, "map", newMapRow, 41, nil, indent)
    row.button.location = location
    row.button.pinLabel = label
end

local function newSectionRow(parent)
    local row = newTextRow(parent)
    row.label:SetFontObject("GameFontNormal")
    row.label:SetTextColor(unpack(GOLD))
    local divider = Theme.Rule(row)
    divider:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 2, 4)
    divider:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -2, 4)
    return row
end

local function sectionRow(scroll, title, indent)
    scroll.y = scroll.y + 8
    local row = nextRow(scroll, "section", newSectionRow, 26, nil, indent)
    row.label:SetWidth(math.max(1, row:GetWidth() - 6))
    row.label:SetText(title)
    local height = math.max(26, row.label:GetStringHeight() + 14)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 26 + 3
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
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -9)
    row.label:SetTextColor(unpack(LIGHT))
    return row
end

local function phaseRow(scroll, phase)
    local row = nextRow(scroll, "phase", newPhaseRow, 36)
    row.label:SetWidth(math.max(1, row:GetWidth() - 24))
    row.label:SetText(phase)
    local height = math.max(36, row.label:GetStringHeight() + 18)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 36 + 5
end

local function renderBoss(view, scroll)
    local instance, boss = view.instance, view.boss
    if not boss then
        textRow(scroll, "Aucun boss répertorié pour cette difficulté.", "caption")
        return
    end
    if not JD:IsBossDiscovered(instance, boss) then
        textRow(scroll, "??? - Non découvert", "title")
        textRow(scroll, "Rencontrez ce boss en instance pour découvrir ses compétences et son butin.", "caption")
        return
    end

    local model = view.model
    local id = boss.npcIDs and boss.npcIDs[1]
    local hasModel = id and model.SetCreature
    local textWidth = scroll.width
    if hasModel then
        textWidth = math.max(1, textWidth - 166)
        model:ClearModel()
        model:SetCreature(id)
        view.modelWell:Show()
        model:Show()
    end

    textRow(scroll, boss.name, "title", textWidth)
    if boss.wing or boss.optional then
        local context = boss.wing
        if boss.optional then
            context = context and (context .. "  ·  Facultatif") or "Rencontre facultative"
        end
        textRow(scroll, context, "caption", textWidth)
    end
    if boss.description then
        textRow(scroll, boss.description, nil, textWidth)
    end
    if hasModel then
        scroll.y = math.max(scroll.y, view.modelWell:GetHeight() + 10)
    end
    if boss.phases and #boss.phases > 0 then
        sectionRow(scroll, "Déroulement")
        for _, phase in ipairs(boss.phases) do
            phaseRow(scroll, phase)
        end
    end

    sectionRow(scroll, "Compétences")
    local found = false
    for _, spell in ipairs(boss.spells or {}) do
        if JD:MatchesDifficulty(spell, view.difficulty) then
            local name, _, icon = GetSpellInfo(spell.id)
            linkRow(scroll, "spell", spell.id, name or spell.name or ("Sort " .. spell.id), icon, spell.description)
            found = true
        end
    end
    if not found then
        textRow(scroll, "Aucune compétence documentée pour cette difficulté.", "caption")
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
        textRow(scroll, "??? - Non découvert", "title")
        textRow(scroll, "Le butin est masqué jusqu’à la découverte de ce boss.", "caption")
        return
    end

    textRow(scroll, scope and scope.name or "Butin de l’instance", "title")
    scroll.y = scroll.y + 4
    local shown, eligible, unknownSlot, roleMissing = 0, 0, false, false
    local function addItems(items, source)
        for _, entry in ipairs(items or {}) do
            if JD:MatchesDifficulty(entry, view.difficulty) then
                eligible = eligible + 1
                if matchesRole(entry, view.role) then
                    local name, rarity, level, slot, texture, subtype = resolveItem(view, entry)
                    if view.slot == "all" or slotGroup(slot) == view.slot then
                        showItem(view, scroll, entry, source, name, rarity, level, slot, texture, subtype)
                        shown = shown + 1
                    elseif not slot then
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
        addItems(instance.loot, "Butin d’instance")
        for _, boss in ipairs(bosses) do
            if JD:IsBossDiscovered(instance, boss) then
                addItems(boss.loot, boss.name)
            else
                hidden = true
            end
        end
    end
    if shown == 0 then
        if eligible > 0 then
            textRow(scroll, "Aucun objet ne correspond aux filtres.", "caption")
        elseif not hidden then
            textRow(scroll, "Aucun butin documenté pour cette difficulté.", "caption")
        end
    end
    if hidden then
        textRow(scroll, "Le butin des boss non découverts est masqué.", "caption")
    end
    if roleMissing then
        textRow(scroll, "Certains objets n’ont pas de rôle renseigné.", "caption")
    end
    if unknownSlot then
        textRow(scroll, "Des emplacements seront disponibles après chargement des objets. Survolez-les dans la liste complète.", "caption")
    end
end

local function newQuestStatus(parent)
    local badge = CreateFrame("Frame", nil, parent)
    badge:SetHeight(19)
    badge:SetWidth(1)
    Theme.ApplySurface(badge, COLORS.inset, COLORS.divider)
    badge.label = newLabel(badge, "GameFontHighlightSmall")
    badge.label:SetPoint("LEFT", badge, "LEFT", 7, 0)
    return badge
end

local function setQuestStatus(badge, status, caption)
    local color = STATUS_COLORS[status] or MUTED
    badge.label:SetText(caption or JD.QuestStatusNames[status] or "État inconnu")
    badge.label:SetTextColor(unpack(color))
    badge:SetWidth(math.ceil(badge.label:GetStringWidth()) + 14)
    return color
end

local function newQuestRow(parent)
    local row = newListRow(parent)
    Theme.ApplySurface(row, COLORS.panel)
    row.selected:ClearAllPoints()
    row.selected:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    row.selected:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -1, 1)
    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 14, -9)
    row.label:SetJustifyV("TOP")

    row.statusBadge = newQuestStatus(row)
    row.statusBadge:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -6)
    row.status = row.statusBadge.label

    row.accent = row:CreateTexture(nil, "ARTWORK")
    row.accent:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    row.accent:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 1, 1)
    row.accent:SetWidth(3)
    return row
end

local function questCard(scroll, kind, quest, title, selected, action, indent)
    local status = JD:GetQuestStatus(quest.id)
    local baseHeight = kind == "prerequisite" and 52 or 58
    local row = nextRow(scroll, kind, newQuestRow, baseHeight, nil, indent)
    row.value, row.action = quest.id, action
    row.selected:SetTexture(unpack(selected and COLORS.selected or COLORS.raised))
    row.selected:Show()
    row:SetBackdropBorderColor(unpack(selected and GOLD or COLORS.border))
    row.label:SetWidth(math.max(1, row:GetWidth() - 26))
    row.label:SetText(title)
    row.label:SetTextColor(unpack(selected and GOLD or LIGHT))
    local color = setQuestStatus(row.statusBadge, status)
    local accent = selected and GOLD or color
    row.accent:SetTexture(accent[1], accent[2], accent[3], selected and 1 or 0.55)
    local height = math.max(baseHeight, row.label:GetStringHeight() + 43)
    row:SetHeight(height)
    scroll.y = scroll.y + height - baseHeight + 7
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
        questCard(scroll, "quest", quest, quest.name, selected, pickQuest)
    end
    if not selectedQuest and view.questID then
        view.questID = nil
        view.prerequisitePath = {}
    end
    return selectedQuest
end

local function renderQuestSource(scroll, quest, indent)
    if quest.giver then
        textRow(scroll, quest.giver, nil, nil, nil, indent)
    end
    if quest.map then
        if quest.map.zoneName then
            textRow(scroll, quest.map.zoneName, "caption", nil, nil, indent)
        end
        showMapButton(scroll, quest.map, quest.map.label or quest.giver or quest.name, indent)
    end
end

local function renderObjectives(scroll, objectives, indent)
    for _, objective in ipairs(objectives or {}) do
        textRow(scroll, "• " .. objective, nil, nil, nil, indent)
    end
end

local function renderPrerequisiteDetails(scroll, details, indent)
    if not details then
        textRow(scroll, "Détails indisponibles pour cette quête.", "caption", nil, nil, indent)
        return
    end
    if details.level and details.level > 0 then
        textRow(scroll, "Niveau requis " .. details.level, "caption", nil, nil, indent)
    end
    textRow(scroll, "Départ de la quête", "caption", nil, GOLD, indent)
    if details.giver or details.map then
        renderQuestSource(scroll, details, indent)
    else
        textRow(scroll, "Départ non documenté.", "caption", nil, nil, indent)
    end
    textRow(scroll, "Objectifs", "caption", nil, GOLD, indent)
    if details.objectives and #details.objectives > 0 then
        renderObjectives(scroll, details.objectives, indent)
    else
        textRow(scroll, "Objectifs non documentés.", "caption", nil, nil, indent)
    end
end

local function renderPrerequisites(view, scroll, prerequisites, depth, ancestors)
    local path = view.prerequisitePath
    local indent = math.min((depth - 1) * 16, 64)
    local titleCounts = {}
    for _, quest in ipairs(prerequisites or {}) do
        titleCounts[quest.name] = (titleCounts[quest.name] or 0) + 1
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
            local title = (expanded and "−  " or "+  ") .. quest.name
            if titleCounts[quest.name] > 1 then
                title = title .. "  ·  Étape " .. index
            end
            questCard(scroll, "prerequisite", quest, title, expanded, toggle, indent)
            if expanded then
                local details = JD.QuestDetails and JD.QuestDetails[quest.id]
                renderPrerequisiteDetails(scroll, details, indent + 12)
                if details and details.prerequisites then
                    ancestors[quest.id] = true
                    renderPrerequisites(view, scroll, details.prerequisites, depth + 1, ancestors)
                    ancestors[quest.id] = nil
                end
                scroll.y = scroll.y + 12
            end
        end
    end
end

local function newQuestSummary(parent)
    local row = CreateFrame("Frame", nil, parent)
    Theme.ApplySurface(row, COLORS.raised)
    row.label = newLabel(row, "GameFontNormalLarge")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 14, -13)
    row.label:SetTextColor(unpack(GOLD))
    row.statusBadge = newQuestStatus(row)
    row.statusBadge:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -7)
    row.meta = newLabel(row, "GameFontHighlightSmall")
    row.meta:SetPoint("TOPLEFT", row.statusBadge, "BOTTOMLEFT", 0, -8)
    row.meta:SetTextColor(unpack(MUTED))
    return row
end

local function renderQuestSummary(scroll, quest)
    local row = nextRow(scroll, "questSummary", newQuestSummary, 70)
    local textWidth = math.max(1, row:GetWidth() - 28)
    row.label:SetWidth(textWidth)
    row.label:SetText(quest.name)
    local status = JD:GetQuestStatus(quest.id)
    local caption = JD.QuestStatusNames[status] or "État inconnu"
    local progress = JD:GetQuestProgress(quest.id)
    if progress then
        caption = caption .. "  ·  " .. progress
    end
    setQuestStatus(row.statusBadge, status, caption)

    local details = {}
    if quest.level and quest.level > 0 then
        details[#details + 1] = "Niveau requis " .. quest.level
    end
    if quest.repeatable then
        details[#details + 1] = REPEATABILITY[quest.repeatable] or "Répétable"
    end
    local height = row.label:GetStringHeight() + 52
    if #details > 0 then
        row.meta:SetWidth(textWidth)
        row.meta:SetText(table.concat(details, "  ·  "))
        row.meta:Show()
        height = height + row.meta:GetStringHeight() + 8
    else
        row.meta:Hide()
    end
    row:SetHeight(height)
    scroll.y = scroll.y + height - 70 + 5
end

local function renderQuest(view, scroll, quest, hasQuests)
    if not quest then
        local message = hasQuests and "Sélectionnez une quête dans la liste."
            or "Aucune quête répertoriée pour votre faction et cette difficulté."
        textRow(scroll, message, "caption")
        return
    end

    renderQuestSummary(scroll, quest)
    if quest.giver or quest.map then
        sectionRow(scroll, "Départ de la quête")
        renderQuestSource(scroll, quest)
    end
    local questDetails = JD.QuestDetails and JD.QuestDetails[quest.id]
    if questDetails and questDetails.objectives and #questDetails.objectives > 0 then
        sectionRow(scroll, "Objectifs")
        renderObjectives(scroll, questDetails.objectives)
    end
    if quest.requirementText or (quest.prerequisites and #quest.prerequisites > 0) then
        sectionRow(scroll, "Prérequis")
        if quest.requirementText then
            textRow(scroll, quest.requirementText)
        end
        renderPrerequisites(view, scroll, quest.prerequisites, 1, { [quest.id] = true })
    end
    if quest.rewardText or (quest.rewards and #quest.rewards > 0) then
        sectionRow(scroll, "Récompenses")
        if quest.rewardText then
            textRow(scroll, quest.rewardText)
        end
        for _, item in ipairs(quest.rewards or {}) do
            showItem(view, scroll, item)
        end
    end
end

local function renderEntrance(scroll, entrance, label)
    if entrance.zoneName then
        textRow(scroll, entrance.zoneName)
    end
    textRow(scroll, string.format("Coordonnées  ·  %.1f, %.1f", entrance.x * 100, entrance.y * 100), "caption")
    showMapButton(scroll, entrance, entrance.label or label)
end

local function renderEntry(view, scroll)
    local instance = view.instance
    textRow(scroll, instance.name, "title")
    if instance.description then
        textRow(scroll, instance.description)
    end
    if instance.entrances and #instance.entrances > 1 then
        for index, entrance in ipairs(instance.entrances) do
            sectionRow(scroll, entrance.label or ("Entrée " .. index))
            renderEntrance(scroll, entrance, instance.name)
        end
    elseif instance.entrance then
        sectionRow(scroll, "Accès à l’instance")
        renderEntrance(scroll, instance.entrance, instance.name)
    else
        textRow(scroll, "L’emplacement de l’entrée reste à documenter.", "caption")
    end
end

local function installFilter(view, button, options, key)
    button:SetScript("OnClick", function(self)
        local entries = {}
        for _, choice in ipairs(options) do
            local value, label = choice.key, choice.text
            entries[#entries + 1] = {
                text = label,
                checked = view[key] == value,
                func = function()
                    view[key] = value
                    self:SetText(label)
                    view:Render(view.instance, view.difficulty, true)
                end,
            }
        end
        EasyMenu(entries, view.menu, self, 0, 0, "MENU", 5)
    end)
end

local function makeFilter(view, key, caption, options, width, offset)
    local bar = view.filterBar
    local label = newLabel(bar, "GameFontHighlightSmall")
    label:SetPoint("TOPLEFT", bar, "TOPLEFT", offset, 0)
    label:SetText(caption)
    label:SetTextColor(unpack(MUTED))

    local button = Theme.Button(bar, options[1].text, width, 27)
    button:SetPoint("TOPLEFT", bar, "TOPLEFT", offset, -16)
    local text = button:GetFontString()
    text:SetJustifyH("LEFT")
    text:SetPoint("TOPLEFT", button, "TOPLEFT", 9, 0)
    text:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -22, 0)
    local arrow = button:CreateTexture(nil, "ARTWORK")
    arrow:SetWidth(16)
    arrow:SetHeight(16)
    arrow:SetPoint("RIGHT", button, "RIGHT", -4, 0)
    arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    installFilter(view, button, options, key)
    return button
end

local function renderTabs(view, instance, difficulty, resetContent)
    if not instance then
        return
    end
    local changedInstance = view.instance ~= instance
    local changedDifficulty = view.difficulty ~= difficulty
    local changedTab = view.lastTab ~= view.tab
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
        view.listCaption:SetText(isQuestTab and "Quêtes" or "Rencontres")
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
            listRow(list, "Toute l’instance", false, not view.lootBoss, true, function()
                view.lootBoss = nil
                view.lootAll = true
                view:Render(instance, difficulty, true)
            end)
        end
        local previousWing
        for _, boss in ipairs(bosses) do
            if boss.wing and boss.wing ~= previousWing then
                list.y = list.y + 3
                textRow(list, boss.wing, "caption", nil, GOLD)
            end
            previousWing = boss.wing
            local visible = JD:IsBossDiscovered(instance, boss)
            local selected = (isLoot and view.lootBoss == boss) or (not isLoot and view.boss == boss)
            local label = visible and boss.name or "??? - Non découvert"
            listRow(list, label, boss, selected, visible, pickBoss)
        end
        endRows(list, resetScroll)
    end

    local detail = view.detail
    beginRows(detail)
    if view.tab == "boss" then
        renderBoss(view, detail)
    elseif isLoot then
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
    view.tab = "boss"
    view.role = "all"
    view.slot = "all"
    view.Render = renderTabs
    view.tabButtons = {}
    view.menu = CreateFrame("Frame", "JournalDeDonjonDetailFilter", view, "UIDropDownMenuTemplate")

    local strip = makeWell(view, COLORS.inset)
    strip:SetPoint("TOPLEFT", view, "TOPLEFT")
    strip:SetPoint("TOPRIGHT", view, "TOPRIGHT")
    strip:SetHeight(39)
    local gap, padding = 6, 5
    local tabWidth = math.floor((parent:GetWidth() - 2 * padding - (#TABS - 1) * gap) / #TABS)
    local offset = padding
    for _, tab in ipairs(TABS) do
        local key = tab.key
        local button = Theme.Button(strip, tab.text, tabWidth, 29)
        button:SetPoint("TOPLEFT", strip, "TOPLEFT", offset, -5)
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

    view.listWell = makeWell(view, COLORS.inset)
    view.listWell:SetWidth(RAIL_WIDTH)
    view.listWell:SetPoint("TOPLEFT", view, "TOPLEFT", 0, CONTENT_TOP)
    view.listWell:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", 0, 0)
    view.listCaption = newLabel(view.listWell, "GameFontNormal")
    view.listCaption:SetPoint("TOPLEFT", view.listWell, "TOPLEFT", PANE_INSET, -12)
    view.listCaption:SetTextColor(unpack(GOLD))
    local railRule = Theme.Rule(view.listWell)
    railRule:SetPoint("TOPLEFT", view.listWell, "TOPLEFT", PANE_INSET, -34)
    railRule:SetPoint("TOPRIGHT", view.listWell, "TOPRIGHT", -PANE_INSET, -34)
    view.list = makeScroll(view.listWell, "EncounterScroll", 40)

    view.detailWell = makeWell(view)
    view.detailWell:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", 0, 0)
    view.detail = makeScroll(view.detailWell, "DetailScroll")

    view.modelWell = makeWell(view.detail.canvas, COLORS.inset)
    view.modelWell:SetWidth(154)
    view.modelWell:SetHeight(136)
    view.modelWell:SetPoint("TOPRIGHT", view.detail.canvas, "TOPRIGHT", -2, -3)
    view.model = CreateFrame("PlayerModel", nil, view.modelWell)
    view.model:SetPoint("TOPLEFT", view.modelWell, "TOPLEFT", 1, -1)
    view.model:SetPoint("BOTTOMRIGHT", view.modelWell, "BOTTOMRIGHT", -1, 1)
    view.modelWell:Hide()
    view.model:Hide()

    view.filterBar = CreateFrame("Frame", nil, view.detailWell)
    view.filterBar:SetHeight(53)
    view.filterBar:SetPoint("TOPLEFT", view.detailWell, "TOPLEFT", PANE_INSET, -10)
    view.filterBar:SetPoint("TOPRIGHT", view.detailWell, "TOPRIGHT", -PANE_INSET, -10)
    local filterRule = Theme.Rule(view.filterBar)
    filterRule:SetPoint("BOTTOMLEFT", view.filterBar, "BOTTOMLEFT")
    filterRule:SetPoint("BOTTOMRIGHT", view.filterBar, "BOTTOMRIGHT")
    view.roleButton = makeFilter(view, "role", "Rôle", ROLES, 159, 0)
    view.slotButton = makeFilter(view, "slot", "Emplacement", SLOTS, 209, 171)
    view.filterBar:Hide()

    local elapsed = 0
    view:SetScript("OnUpdate", function(self, delta)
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
