local JD = JournalDeDonjon

local TABS = {
    { key = "boss", text = "Boss et compétences", width = 168 },
    { key = "loot", text = "Butin", width = 92 },
    { key = "quests", text = "Quêtes et prérequis", width = 164 },
    { key = "map", text = "Entrée et carte", width = 143 },
}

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
local WHITE = "Interface\\Buttons\\WHITE8X8"
local GOLD = { 0.96, 0.77, 0.42 }
local LIGHT = { 0.91, 0.89, 0.83 }
local MUTED = { 0.67, 0.71, 0.73 }
local STATUS_COLORS = {
    available = { 0.96, 0.77, 0.42 },
    active = { 0.51, 0.77, 0.94 },
    complete = { 0.51, 0.82, 0.63 },
    unknown = MUTED,
}
local REPEATABILITY = {
    daily = "Journalière",
    weekly = "Hebdomadaire",
    other = "Répétable",
}

local function makeWell(parent)
    local well = CreateFrame("Frame", nil, parent)
    well:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    well:SetBackdropColor(0.055, 0.064, 0.075, 0.95)
    well:SetBackdropBorderColor(0.24, 0.27, 0.29, 0.9)
    return well
end

local function makeButton(parent, width, height, text)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetWidth(width)
    button:SetHeight(height)
    button:SetText(text)
    return button
end

local function makeScroll(frame, suffix)
    local scroll = CreateFrame("ScrollFrame", "JournalDeDonjon" .. suffix, frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 7, -7)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -28, 7)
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
    scroll.canvas:SetWidth(scroll.width)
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
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 3, -2)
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
    local height = math.max(21, row.label:GetStringHeight() + 8)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 21
end

local function newListRow(parent)
    local row = CreateFrame("Button", nil, parent)
    row.selected = row:CreateTexture(nil, "BACKGROUND")
    row.selected:SetAllPoints()
    row.selected:SetTexture(0.20, 0.18, 0.12, 0.95)
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetTexture(0.48, 0.44, 0.33, 0.26)

    row.label = newLabel(row, "GameFontHighlight")
    row.label:SetJustifyV("MIDDLE")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 6, 0)
    row.label:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -6, 0)
    row:SetScript("OnClick", function(self)
        self.action(self.value)
    end)
    return row
end

local function listRow(scroll, label, value, selected, visible, action)
    local row = nextRow(scroll, "list", newListRow, 35)
    row.label:SetText(label)
    row.label:SetTextColor(unpack(visible and (selected and GOLD or LIGHT) or MUTED))
    if selected then
        row.selected:Show()
    else
        row.selected:Hide()
    end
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
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetWidth(30)
    row.icon:SetHeight(30)
    row.icon:SetPoint("TOPLEFT", row, "TOPLEFT", 3, -4)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    row.label:ClearAllPoints()
    row.label:SetJustifyV("TOP")
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 40, -4)

    row.extra = newLabel(row, "GameFontHighlightSmall")
    row.extra:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -3)
    row.extra:SetTextColor(unpack(MUTED))
    row:SetScript("OnEnter", showLinkTooltip)
    row:SetScript("OnLeave", hideTooltip)
    row:SetScript("OnHide", hideTooltip)
    row:SetScript("OnClick", clickLink)
    return row
end

local function linkRow(scroll, kind, id, label, texture, detail, r, g, b)
    local row = nextRow(scroll, "link", newLinkRow, 39)
    row.kind = kind
    row.id = id
    row.title = label
    row.label:SetWidth(math.max(1, scroll.width - 44))
    row.label:SetText(label)
    row.label:SetTextColor(r or LIGHT[1], g or LIGHT[2], b or LIGHT[3])
    row.icon:SetTexture(texture or UNKNOWN_ICON)
    row.extra:SetWidth(math.max(1, scroll.width - 44))
    row.extra:SetText(detail or "")
    local height = math.max(39, row.label:GetStringHeight() + row.extra:GetStringHeight() + 12)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 39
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
    local name, _, rarity, level, _, _, _, _, slot, texture = GetItemInfo(entry.id)
    if not name then
        view.pendingItems[entry.id] = true
    end
    return name or entry.name or ("Objet " .. entry.id), rarity, level or entry.itemLevel, slot or entry.slot, texture
end

local function showItem(view, scroll, entry, source, name, rarity, level, slot, texture)
    if not name then
        name, rarity, level, slot, texture = resolveItem(view, entry)
    end
    local parts = {}
    if source then
        parts[#parts + 1] = source
    end
    if slot and slot ~= "" then
        parts[#parts + 1] = _G[slot] or entry.slot or slot
    end
    if level and level > 0 then
        parts[#parts + 1] = "ilvl " .. level
    end
    if entry.choice then
        parts[#parts + 1] = "Au choix"
    end
    local note = entry.difficultyNotes and entry.difficultyNotes[view.difficulty] or entry.note
    if note then
        parts[#parts + 1] = note
    end
    if entry.count and entry.count > 1 then
        name = name .. " ×" .. entry.count
    end
    local r, g, b
    if rarity then
        r, g, b = GetItemQualityColor(rarity)
    end
    linkRow(scroll, "item", entry.id, name, texture, table.concat(parts, "  ·  "), r, g, b)
end

local function newMapRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.button = makeButton(row, 158, 24, "Voir sur la carte")
    row.button:SetPoint("TOPLEFT", row, "TOPLEFT", 3, -3)
    row.button:SetScript("OnClick", function(self)
        local _, message = JD:ShowMapPin(self.location, self.pinLabel)
        if message then
            DEFAULT_CHAT_FRAME:AddMessage(message)
        end
    end)
    return row
end

local function showMapButton(scroll, location, label, indent)
    local row = nextRow(scroll, "map", newMapRow, 35, nil, indent)
    row.button.location = location
    row.button.pinLabel = label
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
        textWidth = textWidth - 107
        model:ClearModel()
        model:SetCreature(id)
        model:Show()
    end

    textRow(scroll, boss.name, "title", textWidth)
    if boss.wing then
        textRow(scroll, boss.wing, "caption", textWidth)
    end
    if boss.description then
        textRow(scroll, boss.description, nil, textWidth)
    end
    if hasModel then
        scroll.y = math.max(scroll.y, 112)
    end
    if boss.phases and #boss.phases > 0 then
        textRow(scroll, "Phases", "title")
        for _, phase in ipairs(boss.phases) do
            textRow(scroll, "• " .. phase)
        end
    end

    textRow(scroll, "Compétences", "title")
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

    local shown, eligible, unknownSlot, roleMissing = 0, 0, false, false
    local function addItems(items, source)
        for _, entry in ipairs(items or {}) do
            if JD:MatchesDifficulty(entry, view.difficulty) then
                eligible = eligible + 1
                if matchesRole(entry, view.role) then
                    local name, rarity, level, slot, texture = resolveItem(view, entry)
                    if view.slot == "all" or slotGroup(slot) == view.slot then
                        showItem(view, scroll, entry, source, name, rarity, level, slot, texture)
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

local function newQuestRow(parent)
    local row = newListRow(parent)
    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -8)
    row.label:SetJustifyV("TOP")

    row.status = newLabel(row, "GameFontHighlightSmall")
    row.status:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -4)

    row.accent = row:CreateTexture(nil, "ARTWORK")
    row.accent:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    row.accent:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
    row.accent:SetWidth(2)
    return row
end

local function questCard(scroll, kind, quest, title, selected, action, indent)
    local status = JD:GetQuestStatus(quest.id)
    local color = STATUS_COLORS[status] or MUTED
    local row = nextRow(scroll, kind, newQuestRow, 48, nil, indent)
    row.value, row.action = quest.id, action
    if selected then
        row.selected:SetTexture(0.23, 0.19, 0.12, 0.97)
    else
        row.selected:SetTexture(0.10, 0.12, 0.14, 0.95)
    end
    row.accent:SetTexture(color[1], color[2], color[3], selected and 1 or 0.6)
    row.label:SetWidth(math.max(1, row:GetWidth() - 22))
    row.label:SetText(title)
    row.label:SetTextColor(unpack(selected and GOLD or LIGHT))
    row.status:SetText(JD.QuestStatusNames[status] or "État inconnu")
    row.status:SetTextColor(unpack(color))
    local height = math.max(48, row.label:GetStringHeight() + row.status:GetStringHeight() + 20)
    row:SetHeight(height)
    scroll.y = scroll.y + height - 48 + 5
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

local function newSectionRow(parent)
    local row = newTextRow(parent)
    row.label:SetFontObject("GameFontNormal")
    row.label:SetTextColor(unpack(GOLD))
    local divider = row:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 3, 5)
    divider:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -3, 5)
    divider:SetHeight(1)
    divider:SetTexture(0.42, 0.34, 0.23, 0.8)
    return row
end

local function sectionRow(scroll, title)
    scroll.y = scroll.y + 9
    local row = nextRow(scroll, "section", newSectionRow, 25)
    row.label:SetText(title)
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
                scroll.y = scroll.y + 8
            end
        end
    end
end

local function renderQuest(view, scroll, quest, hasQuests)
    if not quest then
        local message = hasQuests and "Sélectionnez une quête dans la liste."
            or "Aucune quête répertoriée pour votre faction et cette difficulté."
        textRow(scroll, message, "caption")
        return
    end

    textRow(scroll, quest.name, "title")
    local status = JD:GetQuestStatus(quest.id)
    local caption = JD.QuestStatusNames[status] or "État inconnu"
    local progress = JD:GetQuestProgress(quest.id)
    if progress then
        caption = caption .. "  ·  " .. progress
    end
    textRow(scroll, caption, "caption", nil, STATUS_COLORS[status])

    local details = {}
    if quest.level and quest.level > 0 then
        details[#details + 1] = "Niveau requis " .. quest.level
    end
    if quest.repeatable then
        details[#details + 1] = REPEATABILITY[quest.repeatable] or "Répétable"
    end
    if #details > 0 then
        textRow(scroll, table.concat(details, "  ·  "), "caption")
    end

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
        button:GetFontString():SetTextColor(unpack(key == view.tab and GOLD or LIGHT))
        if key == view.tab then
            button.accent:Show()
        else
            button.accent:Hide()
        end
    end
    local isLoot = view.tab == "loot"
    local isQuestTab = view.tab == "quests"
    local showList = view.tab == "boss" or isLoot or isQuestTab
    local listWidth = isQuestTab and 253 or 191
    if showList then
        view.listWell:SetWidth(listWidth)
        view.listWell:Show()
    else
        view.listWell:Hide()
    end
    if isLoot then
        view.roleButton:Show()
        view.slotButton:Show()
    else
        view.roleButton:Hide()
        view.slotButton:Hide()
    end
    view.detailWell:SetPoint("TOPLEFT", view, "TOPLEFT", showList and listWidth + 8 or 0, isLoot and -65 or -38)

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

    local offset = 0
    for _, tab in ipairs(TABS) do
        local key = tab.key
        local button = makeButton(view, tab.width, 27, tab.text)
        button:SetPoint("TOPLEFT", view, "TOPLEFT", offset, 0)
        button.accent = button:CreateTexture(nil, "OVERLAY")
        button.accent:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 10, 0)
        button.accent:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -10, 0)
        button.accent:SetHeight(2)
        button.accent:SetTexture(GOLD[1], GOLD[2], GOLD[3], 0.85)
        button:SetScript("OnClick", function()
            if key ~= view.tab then
                view.tab = key
                view:Render(view.instance, view.difficulty, true)
            end
        end)
        view.tabButtons[key] = button
        offset = offset + tab.width + 3
    end

    view.listWell = makeWell(view)
    view.listWell:SetWidth(191)
    view.listWell:SetPoint("TOPLEFT", view, "TOPLEFT", 0, -38)
    view.listWell:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", 0, 0)
    view.list = makeScroll(view.listWell, "EncounterScroll")

    view.detailWell = makeWell(view)
    view.detailWell:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", 0, 0)
    view.detail = makeScroll(view.detailWell, "DetailScroll")

    view.model = CreateFrame("PlayerModel", nil, view.detail.canvas)
    view.model:SetWidth(100)
    view.model:SetHeight(100)
    view.model:SetPoint("TOPRIGHT", view.detail.canvas, "TOPRIGHT", -2, -3)
    view.model:Hide()

    view.roleButton = makeButton(view, 146, 23, ROLES[1].text)
    view.roleButton:SetPoint("TOPLEFT", view, "TOPLEFT", 199, -37)
    installFilter(view, view.roleButton, ROLES, "role")
    view.slotButton = makeButton(view, 202, 23, SLOTS[1].text)
    view.slotButton:SetPoint("LEFT", view.roleButton, "RIGHT", 5, 0)
    installFilter(view, view.slotButton, SLOTS, "slot")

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
