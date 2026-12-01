local JD = DungeonCodex
local L = JD.L
local Theme = JD.Theme
local Colors = Theme.colors

local WIDTH, HEIGHT = 900, 660
local PADDING = 24
local CONTENT_WIDTH = WIDTH - 2 * PADDING
local FILTER_GAP = 18
local FILTER_WIDTH = (CONTENT_WIDTH - 2 * FILTER_GAP) / 3
local SCROLLBAR_SPACE = 26
local GRID_WIDTH = CONTENT_WIDTH - SCROLLBAR_SPACE
local CARD_HEIGHT, CARD_GAP, CARD_ROW_GAP = 145, 12, 8
local CARD_WIDTH = (GRID_WIDTH - CARD_GAP) / 2
local REPOSITORY_URL = "https://github.com/Momentez/Dungeon-Codex-3.3.5"

local expansions = {
    { value = "wotlk", labelKey = "Wrath of the Lich King" },
    { value = "tbc", labelKey = "Burning Crusade" },
    { value = "classic", labelKey = "Classic" },
}
local kinds = {
    { value = "dungeon", labelKey = "Dungeons" },
    { value = "raid", labelKey = "Raids" },
}

local searchNames = {}
local NormalizeSearch = JD.NormalizeSearch

local function NameMatches(name, query)
    if type(name) ~= "string" then
        return false
    end
    if not searchNames[name] then
        searchNames[name] = NormalizeSearch(name)
    end
    return searchNames[name]:find(query, 1, true) ~= nil
end

local function RecordMatches(record, localizedName, query)
    if NameMatches(localizedName, query) or NameMatches(record.name, query) then
        return true
    end
    for _, name in pairs(record.names or {}) do
        if NameMatches(name, query) then
            return true
        end
    end
    return false
end

local function LevelRange(instance, difficulty)
    return instance.levelsByDifficulty and instance.levelsByDifficulty[difficulty] or instance.levels
end

local function MatchesLevel(instance, difficulty, level)
    if not level then
        return true
    end
    local range = LevelRange(instance, difficulty)
    return level >= range[1] and level <= (range[2] or range[1])
end

local function SearchInstance(instance, query, preferredDifficulty, level)
    local matchedName = RecordMatches(instance, JD:GetInstanceName(instance), query)
        or NameMatches(JD:GetInstanceLocaleName(instance, "enUS"), query)
    if not matchedName then
        for _, wing in ipairs(instance.wings or {}) do
            if RecordMatches(wing, JD:GetWingName(wing), query) then
                matchedName = true
                break
            end
        end
    end
    local function match(difficulty)
        if not MatchesLevel(instance, difficulty, level) then
            return
        end
        if matchedName then
            return { difficulty = difficulty }
        end
        for _, quest in ipairs(JD:GetQuests(instance, difficulty)) do
            if RecordMatches(quest, JD:GetQuestName(quest), query) then
                return { difficulty = difficulty, quest = quest }
            end
        end
    end
    if preferredDifficulty and JD:MatchesDifficulty(instance, preferredDifficulty) then
        local result = match(preferredDifficulty)
        if result then
            return result
        end
    end
    for _, difficulty in ipairs(instance.difficulties) do
        if difficulty ~= preferredDifficulty then
            local result = match(difficulty)
            if result then
                return result
            end
        end
    end
end

local function Button(parent, label, width, script, style)
    local button = Theme.Button(parent, label, width, 28, style)
    button:SetScript("OnClick", script)
    return button
end

local function DecorateButton(button, token)
    local icon = Theme.Icon(button, token, 14)
    icon:SetPoint("LEFT", button, "LEFT", 9, 0)
    button:GetFontString():SetPoint("TOPLEFT", button, "TOPLEFT", 26, 0)
end

local function Text(parent, font, point, relative, relativePoint, x, y, color)
    local text = Theme.FontString(parent, "OVERLAY", font)
    text:SetPoint(point, relative, relativePoint, x, y)
    text:SetJustifyH("LEFT")
    if color then
        text:SetTextColor(unpack(color))
    end
    return text
end

local function OptionLabel(option)
    return option.labelKey and L[option.labelKey] or option.label
end

local function FindLabel(options, value)
    for _, option in ipairs(options) do
        if option.value == value then
            return OptionLabel(option)
        end
    end
end

local function CreateDropdown(parent, name, width, choices, current, select, forceUnicode)
    local menu = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
    UIDropDownMenu_SetWidth(menu, width, 0)
    UIDropDownMenu_SetAnchor(menu, -4, -1, "TOPLEFT", menu, "BOTTOMLEFT")
    local value = _G[name .. "Text"]
    value:ClearAllPoints()
    value:SetPoint("LEFT", menu, "LEFT", 12, 0)
    value:SetSize(width - 48, 20)
    value:SetFontObject(Theme.FontObject("GameFontHighlight", forceUnicode))
    value:SetJustifyH("LEFT")
    value:SetTextColor(unpack(Colors.text))

    local button = _G[name .. "Button"]
    button:ClearAllPoints()
    button:SetAllPoints(menu)
    Theme.SkinDropdown(menu)
    UIDropDownMenu_Initialize(menu, function()
        for _, option in ipairs(choices()) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = OptionLabel(option)
            info.fontObject = Theme.FontObject("GameFontHighlightSmallLeft", forceUnicode)
            info.value = option.value
            info.checked = option.value == current()
            info.func = function(button)
                select(button.value)
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    return menu
end

local function FilterDropdown(parent, name, label, token, column, choices, current, select)
    local x = (column - 1) * (FILTER_WIDTH + FILTER_GAP)
    local icon = Theme.Icon(parent, token, 14)
    icon:SetPoint("TOPLEFT", parent, "TOPLEFT", x + 1, 0)
    local caption = Text(parent, "GameFontHighlightSmall", "LEFT", icon, "RIGHT", 6, 0, Colors.gold)
    caption:SetText(label)
    local menu = CreateDropdown(parent, name, FILTER_WIDTH, choices, current, select)
    menu:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -17)
    return menu
end

local function RenderDropdown(menu, label, enabled)
    UIDropDownMenu_SetText(menu, label)
    if enabled then
        UIDropDownMenu_EnableDropDown(menu)
    else
        UIDropDownMenu_DisableDropDown(menu)
    end
end

local function UpdateDifficultyChoices(frame)
    local filters = frame.filters
    local choices, supported = {}, {}
    local selection = frame.searchSelection
    if selection then
        for _, key in ipairs(frame.instance.difficulties) do
            supported[key] = true
        end
    else
        for _, instance in ipairs(JD.Instances) do
            if instance.expansion == filters.expansion and instance.kind == filters.kind then
                for _, key in ipairs(instance.difficulties) do
                    supported[key] = true
                end
            end
        end
    end
    local kind = selection and frame.instance.kind or filters.kind
    for _, key in ipairs(JD.Difficulties[kind]) do
        if supported[key] then
            choices[#choices + 1] = { value = key, label = JD.DifficultyNames[key] }
        end
    end
    frame.difficultyChoices = choices
    if not selection and not supported[filters.difficulty] then
        filters.difficulty = choices[1] and choices[1].value
    end
end

local function ResetGridScroll(frame)
    frame.grid:SetVerticalScroll(0)
end

local function CloseDetail(frame)
    frame.instance = nil
    frame.searchSelection = nil
    frame.openQuestID = nil
end

local function CreateCard(frame, index)
    local card = CreateFrame("Frame", nil, frame.gridContent)
    card:SetSize(CARD_WIDTH, CARD_HEIGHT)
    local column = (index - 1) % 2
    local row = math.floor((index - 1) / 2)
    card:SetPoint("TOPLEFT", frame.gridContent, "TOPLEFT",
        column * (CARD_WIDTH + CARD_GAP), -row * (CARD_HEIGHT + CARD_ROW_GAP))
    Theme.ApplySurface(card, Colors.panel, Colors.border, "ornate")

    local portrait = CreateFrame("Frame", nil, card)
    portrait:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    portrait:SetSize(68, 68)
    Theme.ApplySurface(portrait, Colors.inset, Colors.border, "icon")
    card.icon = portrait:CreateTexture(nil, "ARTWORK")
    card.icon:SetPoint("TOPLEFT", portrait, "TOPLEFT", 3, -3)
    card.icon:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", -3, 3)
    card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    card.title = Text(card, "GameFontNormalHuge", "TOPLEFT", portrait, "TOPRIGHT", 12, -2, Colors.gold)
    card.title:SetWidth(CARD_WIDTH - 106)
    card.level = Text(card, "GameFontHighlightSmall", "TOPLEFT", card.title, "BOTTOMLEFT", 0, -3, Colors.muted)
    card.level:SetWidth(CARD_WIDTH - 106)
    card.resultLabel = Text(card, "GameFontHighlightSmall", "TOPLEFT", card.level, "BOTTOMLEFT", 0, -1, Colors.gold)
    card.resultLabel:SetSize(CARD_WIDTH - 106, 12)
    card.resultLabel:SetJustifyV("TOP")
    card.quests = Text(card, "GameFontHighlightSmall", "TOPLEFT", card, "TOPLEFT", 14, -84, Colors.muted)
    card.quests:SetWidth(CARD_WIDTH - 28)

    local footer = card:CreateTexture(nil, "BACKGROUND")
    footer:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 1, 1)
    footer:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, 1)
    footer:SetHeight(37)
    footer:SetTexture(unpack(Colors.inset))

    local rule = Theme.Rule(card)
    rule:SetPoint("TOPLEFT", footer, "TOPLEFT")
    rule:SetPoint("TOPRIGHT", footer, "TOPRIGHT")

    local function openInstance()
        frame.instance = card.instance
        frame.searchSelection = card.searchResult
        frame.openQuestID = card.searchResult and card.searchResult.quest and card.searchResult.quest.id
        JD:RefreshMainFrame()
    end

    local body = CreateFrame("Button", nil, card)
    body:SetAllPoints(card)
    body:SetFrameLevel(card:GetFrameLevel() + 2)
    local function highlightCard(self)
        card:SetBackdropColor(unpack(Colors.raised))
        card:SetBackdropBorderColor(unpack(Colors.gold))
        local quest = card.searchResult and card.searchResult.quest
        if quest then
            local tooltip = Theme.Tooltip()
            tooltip:SetOwner(self, "ANCHOR_TOP")
            tooltip:SetText(JD:GetQuestName(quest), 1, 1, 1, 1, true)
            Theme.ShowTooltip(tooltip)
        end
    end
    local function resetCard(self)
        card:SetBackdropColor(unpack(Colors.panel))
        card:SetBackdropBorderColor(unpack(Colors.border))
        local tooltip = Theme.Tooltip()
        if tooltip:IsOwned(self) then
            tooltip:Hide()
        end
    end
    body:SetScript("OnEnter", highlightCard)
    body:SetScript("OnLeave", resetCard)
    body:SetScript("OnHide", resetCard)
    body:SetScript("OnClick", openInstance)

    card.open = Button(card, L["Open"], 136, openInstance, "primary")
    card.open:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 14, 5)
    card.open:SetFrameLevel(card:GetFrameLevel() + 3)
    DecorateButton(card.open, Theme.Branding.icon64)
    card.map = Button(card, L["View on map"], 144, function()
        local success, message = JD:ShowMapPin(card.instance.entrance, JD:GetInstanceName(card.instance))
        if not success then
            JD:Print(message)
        end
    end)
    card.map:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -14, 5)
    card.map:SetFrameLevel(card:GetFrameLevel() + 3)
    DecorateButton(card.map, "pin")
    return card
end

local function QuestCount(count, label, key)
    local color = Colors.status[key]
    return string.format("|cff%02x%02x%02x%s|r",
        math.floor(color[1] * 255 + 0.5), math.floor(color[2] * 255 + 0.5),
        math.floor(color[3] * 255 + 0.5), label:format(count))
end

local function SetCard(card, instance, difficulty, searchResult)
    card.instance = instance
    card.searchResult = searchResult
    local icon = instance.icon
    if icon and not string.find(icon, "\\", 1, true) then
        icon = "Interface\\Icons\\" .. icon
    end
    if not icon then
        icon = instance.kind == "raid" and "Interface\\Icons\\Achievement_Raid_Naxxramas"
            or "Interface\\Icons\\INV_Misc_Key_10"
    end
    card.icon:SetTexture(icon)
    card.title:SetText(JD:GetInstanceName(instance))
    local minLevel, maxLevel = unpack(LevelRange(instance, difficulty))
    local levels = tostring(minLevel)
    if maxLevel and maxLevel ~= minLevel then
        levels = levels .. "–" .. maxLevel
    end
    local itemLevel = instance.itemLevel
    if instance.itemLevels then
        itemLevel = instance.itemLevels[difficulty]
    end
    card.level:SetText(L["Level %s · Avg. loot ilvl %s"]:format(levels, itemLevel or "—"))
    if searchResult then
        if searchResult.quest then
            card.resultLabel:SetText(L["Quest · %s"]:format(JD:GetQuestName(searchResult.quest)))
        else
            card.resultLabel:SetText(FindLabel(expansions, instance.expansion) .. "  ·  " .. JD.DifficultyNames[difficulty])
        end
        card.resultLabel:Show()
    else
        card.resultLabel:Hide()
    end

    local available, active, complete, unknown = JD:GetQuestCounts(instance, difficulty)
    if available + active + complete + unknown == 0 then
        card.quests:SetText(L["No quests listed"])
    else
        local status = L["Quests"] .. "  " .. QuestCount(available, L["%d available"], "available")
            .. "  ·  " .. QuestCount(active, L["%d in progress"], "active")
            .. "  ·  " .. QuestCount(complete, L["%d completed"], "complete")
        if unknown > 0 then
            status = status .. "  ·  " .. QuestCount(unknown, L["%d unknown"], "unknown")
        end
        card.quests:SetText(status)
    end
    if instance.entrance then
        card.map:Show()
    else
        card.map:Hide()
    end
    card:Show()
end

local function RenderGrid(frame)
    local count = 0
    local filters = frame.filters
    local query = frame.searchQuery
    local level = filters.atPlayerLevel and (frame.playerLevel or UnitLevel("player")) or nil
    if level and level <= 0 then
        level = nil
    end
    for _, instance in ipairs(JD.Instances) do
        local difficulty, result
        if query then
            result = SearchInstance(instance, query, filters.difficulty, level)
            difficulty = result and result.difficulty
        elseif instance.expansion == filters.expansion and instance.kind == filters.kind
            and JD:MatchesDifficulty(instance, filters.difficulty) and MatchesLevel(instance, filters.difficulty, level) then
            difficulty = filters.difficulty
        end
        if difficulty then
            count = count + 1
            local card = frame.cards[count]
            if not card then
                card = CreateCard(frame, count)
                frame.cards[count] = card
            end
            SetCard(card, instance, difficulty, result)
        end
    end
    for index = count + 1, #frame.cards do
        frame.cards[index]:Hide()
    end
    frame.gridContent:SetHeight(math.max(1, math.ceil(count / 2) * (CARD_HEIGHT + CARD_ROW_GAP) - CARD_ROW_GAP))
    frame.grid:UpdateScrollChildRect()
    if query then
        frame.collectionTitle:SetText(L["Results (%d)"]:format(count))
    elseif filters.kind == "raid" then
        frame.collectionTitle:SetText(L["Raids (%d)"]:format(count))
    else
        frame.collectionTitle:SetText(L["Dungeons (%d)"]:format(count))
    end
    if count == 0 then
        local message = L["No instances for this difficulty."]
        if query then
            message = level and L["No result at your level."] or L["No instance or quest found."]
        elseif level then
            message = L["No instances suitable for your level."]
        elseif filters.kind == "raid" and #frame.difficultyChoices == 0 then
            message = L["No raids listed for this expansion."]
        end
        frame.empty:SetText(message)
        frame.empty:Show()
    else
        frame.empty:Hide()
    end
end

local function CreateSearchBar(frame)
    local bar = CreateFrame("Frame", nil, frame)
    bar:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -128)
    bar:SetSize(CONTENT_WIDTH, 32)

    local input = CreateFrame("EditBox", nil, bar)
    input:SetPoint("TOPLEFT", bar, "TOPLEFT")
    input:SetSize(610, 32)
    input:SetAutoFocus(false)
    input:EnableMouse(true)
    input:SetFontObject(Theme.FontObject("GameFontHighlight"))
    input:SetTextInsets(34, 36, 0, 0)
    input:SetTextColor(unpack(Colors.text))
    Theme.ApplySurface(input, Colors.inset, Colors.border)
    local icon = Theme.Icon(input, "search", 17)
    icon:SetPoint("LEFT", input, "LEFT", 10, 0)
    local hint = Text(input, "GameFontHighlight", "LEFT", input, "LEFT", 34, 0, Colors.muted)
    hint:SetText(L["Search for an instance or quest"])

    local clear = Button(bar, "", 26, function()
        input:SetText("")
        input:ClearFocus()
    end)
    clear:SetSize(26, 24)
    clear:SetPoint("RIGHT", input, "RIGHT", -4, 0)
    clear:SetFrameLevel(input:GetFrameLevel() + 1)
    local clearIcon = Theme.Icon(clear, "close", 12)
    clearIcon:SetPoint("CENTER", clear, "CENTER")
    clear:Hide()

    input:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        if text == "" then
            hint:Show()
            clear:Hide()
        else
            hint:Hide()
            clear:Show()
        end
        local normalized = NormalizeSearch(text)
        local query = normalized ~= "" and normalized or nil
        if frame.searchQuery ~= query then
            frame.searchQuery = query
            ResetGridScroll(frame)
            JD:RefreshMainFrame()
        end
    end)
    input:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)
    input:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        self:ClearFocus()
    end)
    input:SetScript("OnEditFocusGained", function(self)
        self:SetBackdropBorderColor(unpack(Colors.gold))
    end)
    input:SetScript("OnEditFocusLost", function(self)
        self:SetBackdropBorderColor(unpack(Colors.border))
    end)
    bar:SetScript("OnHide", function()
        input:ClearFocus()
    end)

    local level = Button(bar, "", 228, function()
        frame.filters.atPlayerLevel = not frame.filters.atPlayerLevel
        ResetGridScroll(frame)
        JD:RefreshMainFrame()
    end)
    level:SetHeight(32)
    level:SetPoint("RIGHT", bar, "RIGHT")
    level:SetScript("OnEnter", function(self)
        local tooltip = Theme.Tooltip()
        tooltip:SetOwner(self, "ANCHOR_BOTTOM")
        tooltip:SetText(L["At my level"], unpack(Colors.gold))
        tooltip:AddLine(L["Show instances whose level range includes your character level."], 1, 1, 1, true)
        Theme.ShowTooltip(tooltip)
    end)
    level:SetScript("OnLeave", function()
        Theme.Tooltip():Hide()
    end)
    frame.searchInput = input
    frame.levelButton = level
    return bar
end

local modifierKeys = {
    LSHIFT = true, RSHIFT = true, SHIFT = true,
    LCTRL = true, RCTRL = true, CTRL = true,
    LALT = true, RALT = true, ALT = true,
    UNKNOWN = true,
}

local function CreateAbout(parent, previous)
    local about = CreateFrame("Frame", nil, parent)
    about:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, -10)
    about:SetPoint("TOPRIGHT", previous, "BOTTOMRIGHT", 0, -10)
    about:SetHeight(160)
    Theme.ApplySurface(about, Colors.panel, Colors.border)

    local title = Text(about, "GameFontNormal", "TOPLEFT", about, "TOPLEFT", 16, -14, Colors.text)
    title:SetText(L["About"])
    about.logo = about:CreateTexture(nil, "ARTWORK")
    about.logo:SetTexture(Theme.Branding.logo)
    about.logo:SetTexCoord(0, 1, 0, 1)
    about.logo:SetWidth(68)
    about.logo:SetHeight(68)
    about.logo:SetPoint("TOPLEFT", about, "TOPLEFT", 16, -34)

    about.name = Text(about, "GameFontNormalLarge", "TOPLEFT", about.logo, "TOPRIGHT", 16, -3, Colors.gold)
    about.name:SetText(L["Dungeon Codex"])
    about.version = Text(about, "GameFontHighlightSmall", "TOPLEFT", about.name, "BOTTOMLEFT", 0, -6, Colors.text)
    about.version:SetText(L["Version %s"]:format(JD.VERSION))
    about.author = Text(about, "GameFontHighlightSmall", "TOPLEFT", about.version, "BOTTOMLEFT", 0, -4, Colors.muted)
    about.author:SetText(L["Created by %s"]:format("Momentez"))

    local url = CreateFrame("EditBox", nil, about)
    url:SetPoint("BOTTOMLEFT", about, "BOTTOMLEFT", 16, 12)
    url:SetPoint("BOTTOMRIGHT", about, "BOTTOMRIGHT", -16, 12)
    url:SetHeight(24)
    url:SetAutoFocus(false)
    url:EnableMouse(true)
    url:SetTextInsets(8, 8, 0, 0)
    url:SetFontObject(Theme.FontObject("GameFontHighlightSmall"))
    url:SetTextColor(unpack(Colors.text))
    Theme.ApplySurface(url, Colors.inset, Colors.border)
    url:SetText(REPOSITORY_URL)
    url:SetScript("OnTextChanged", function(self)
        if self:GetText() ~= REPOSITORY_URL then
            self:SetText(REPOSITORY_URL)
            self:HighlightText()
        end
    end)
    url:SetScript("OnEditFocusGained", function(self)
        self:HighlightText()
        self:SetBackdropBorderColor(unpack(Colors.gold))
    end)
    url:SetScript("OnEditFocusLost", function(self)
        self:SetBackdropBorderColor(unpack(Colors.border))
    end)
    url:SetScript("OnMouseUp", function(self) self:HighlightText() end)
    url:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    url:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    about.url = url

    local repository = Text(about, "GameFontHighlightSmall", "BOTTOMLEFT", url, "TOPLEFT", 0, 4, Colors.muted)
    repository:SetText(L["Project repository"])
    return about
end

local function CreateOptions(frame)
    local panel = CreateFrame("Frame", nil, frame)
    panel:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -76)
    panel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING, 22)
    local icon = Theme.Icon(panel, "gear", 18)
    icon:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    local title = Text(panel, "GameFontNormalLarge", "LEFT", icon, "RIGHT", 7, 0, Colors.gold)
    title:SetText(L["Options"])
    panel.checkboxes = {}

    local rows = {
        { name = "discovery", label = L["Discovery mode"],
            description = L["Hide bosses, abilities, and loot until you encounter them."] },
        { name = "tracker", label = L["Show the instance tracker"],
            description = L["Tracks remaining bosses and instance quests."] },
        { name = "minimap", label = L["Show the minimap button"],
            description = L["Drag to move the button. Right-click to hide it."] },
    }
    local lastSetting
    for index, row in ipairs(rows) do
        local name = row.name
        local setting = CreateFrame("Frame", nil, panel)
        setting:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -34 - (index - 1) * 74)
        setting:SetSize(512, 64)
        Theme.ApplySurface(setting, Colors.panel, Colors.border)
        local check = CreateFrame("CheckButton", nil, setting, "UICheckButtonTemplate")
        check:SetSize(28, 28)
        check:SetPoint("TOPLEFT", setting, "TOPLEFT", 12, -9)
        check:SetScript("OnClick", function(button)
            JD:SetOption(name, button:GetChecked() and true or false)
        end)
        local label = Text(setting, "GameFontNormal", "LEFT", check, "RIGHT", 8, 0, Colors.text)
        label:SetText(row.label)
        local description = Text(setting, "GameFontHighlightSmall", "TOPLEFT", label, "BOTTOMLEFT", 0, -6, Colors.muted)
        description:SetWidth(448)
        description:SetText(row.description)
        panel.checkboxes[name] = check
        lastSetting = setting
    end
    panel.about = CreateAbout(panel, lastSetting)

    local binding = CreateFrame("Frame", nil, panel)
    binding:SetPoint("TOPLEFT", panel, "TOPLEFT", 530, -34)
    binding:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -34)
    binding:SetHeight(130)
    Theme.ApplySurface(binding, Colors.panel, Colors.border)
    local bindingTitle = Text(binding, "GameFontNormal", "TOPLEFT", binding, "TOPLEFT", 16, -16, Colors.text)
    bindingTitle:SetText(L["Journal shortcut"])
    local capture = CreateFrame("Frame", nil, panel)
    capture:Hide()
    panel.capture = capture
    panel.bindingMessage = Text(binding, "GameFontHighlightSmall", "TOPLEFT", bindingTitle, "BOTTOMLEFT", 0, -48, Colors.gold)
    panel.bindingMessage:SetWidth(290)
    panel.bindingButton = Button(binding, "", 202, function()
        panel.bindingMessage:SetText(L["Press the shortcut keys. Escape to cancel."])
        capture:Show()
        capture:EnableKeyboard(true)
        JD:RefreshMainFrame()
    end)
    panel.bindingButton:SetPoint("TOPLEFT", bindingTitle, "BOTTOMLEFT", 0, -10)
    local clear = Button(binding, L["Clear"], 80, function()
        capture:Hide()
        local success, message = JD:SetBindingKey(nil)
        panel.bindingMessage:SetText(success and "" or message)
        JD:RefreshMainFrame()
    end)
    clear:SetPoint("LEFT", panel.bindingButton, "RIGHT", 7, 0)
    capture:SetScript("OnHide", function(self)
        self:EnableKeyboard(false)
    end)
    capture:SetScript("OnKeyDown", function(self, key)
        if modifierKeys[key] then
            return
        end
        self:Hide()
        if key == "ESCAPE" then
            panel.bindingMessage:SetText("")
            JD:RefreshMainFrame()
            return
        end
        if IsShiftKeyDown() then
            key = "SHIFT-" .. key
        end
        if IsControlKeyDown() then
            key = "CTRL-" .. key
        end
        if IsAltKeyDown() then
            key = "ALT-" .. key
        end
        local success, message = JD:SetBindingKey(key)
        panel.bindingMessage:SetText(success and "" or message)
        JD:RefreshMainFrame()
    end)

    local language = CreateFrame("Frame", nil, panel)
    language:SetPoint("TOPLEFT", binding, "BOTTOMLEFT", 0, -14)
    language:SetPoint("TOPRIGHT", binding, "BOTTOMRIGHT", 0, -14)
    language:SetHeight(130)
    Theme.ApplySurface(language, Colors.panel, Colors.border)
    local languageTitle = Text(language, "GameFontNormal", "TOPLEFT", language, "TOPLEFT", 16, -16, Colors.text)
    languageTitle:SetText(L["Language"])
    panel.languageChoices = { { value = "auto", labelKey = "Use game language" } }
    for _, choice in ipairs(JD.LocaleChoices) do
        panel.languageChoices[#panel.languageChoices + 1] = {
            value = choice.id,
            label = choice.label,
        }
    end
    panel.languageMenu = CreateDropdown(language, "DungeonCodexLanguageMenu", 290,
        function() return panel.languageChoices end,
        function() return JD:GetLocaleSetting() end,
        function(value)
            if JD:SetLocaleSetting(value) and type(ReloadUI) == "function" then
                ReloadUI()
            end
        end, true)
    panel.languageMenu:SetPoint("TOPLEFT", languageTitle, "BOTTOMLEFT", 0, -10)
    local languageNote = Text(language, "GameFontHighlightSmall", "TOPLEFT", panel.languageMenu, "BOTTOMLEFT", 0, -10, Colors.muted)
    languageNote:SetWidth(290)
    languageNote:SetText(L["Changing the language reloads the interface."])

    panel:SetScript("OnHide", function()
        capture:Hide()
        panel.about.url:ClearFocus()
        panel.bindingMessage:SetText("")
    end)
    panel:Hide()
    return panel
end

local function RenderOptions(panel)
    for name, check in pairs(panel.checkboxes) do
        check:SetChecked(JD.DB.options[name])
    end
    local key = JD:GetBindingKey()
    if panel.capture:IsShown() then
        panel.bindingButton:SetText(L["Waiting for a shortcut"])
    else
        panel.bindingButton:SetText(key and GetBindingText(key, "KEY_", 1) or L["Assign a shortcut"])
    end
    local setting = JD:GetLocaleSetting()
    RenderDropdown(panel.languageMenu, FindLabel(panel.languageChoices, setting) or setting, true)
end

local function FitFrame(frame)
    local scale = math.min(1, (UIParent:GetWidth() - 20) / WIDTH, (UIParent:GetHeight() - 20) / HEIGHT)
    if scale > 0 then
        frame:SetScale(scale)
    end
end

function JD:CreateMainFrame()
    if self.mainFrame then
        return self.mainFrame
    end

    local frame = CreateFrame("Frame", "DungeonCodexFrame", UIParent)
    frame:SetSize(WIDTH, HEIGHT)
    FitFrame(frame)
    frame:SetScript("OnShow", FitFrame)
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    Theme.ApplySurface(frame, Colors.window, Colors.border, "ornate")
    local position = self.CharDB.window
    if type(position) == "table" and position.point and position.relativePoint
        and type(position.x) == "number" and type(position.y) == "number" then
        frame:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER")
    end
    tinsert(UISpecialFrames, frame:GetName())

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -10)
    header:SetSize(WIDTH - 24, 50)
    Theme.ApplySurface(header, Colors.panel, Colors.border, "banner")
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function()
        frame:StartMoving()
    end)
    header:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local point, _, relativePoint, x, y = frame:GetPoint(1)
        JD.CharDB.window = { point = point, relativePoint = relativePoint, x = x, y = y }
    end)
    local crest = CreateFrame("Frame", nil, header)
    crest:SetPoint("LEFT", header, "LEFT", 10, 0)
    crest:SetSize(50, 50)
    Theme.ApplySurface(crest, Colors.raised, Colors.border, "icon")
    frame.brandIcon = Theme.Icon(crest, Theme.Branding.icon128, 41)
    frame.brandIcon:SetPoint("CENTER", crest, "CENTER")
    local title = Text(header, "GameFontNormalHuge", "LEFT", crest, "RIGHT", 12, 0, Colors.gold)
    local face, _, flags = title:GetFont()
    title:SetFont(face, 26, flags)
    title:SetText(L["Dungeon Codex"])

    local headerRule = Theme.Rule(frame)
    headerRule:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -62)
    headerRule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PADDING, -62)

    local close = Button(header, "", 32, function()
        frame:Hide()
    end, "danger")
    close:SetPoint("RIGHT", header, "RIGHT", -10, 0)
    local closeIcon = Theme.Icon(close, "close", 15)
    closeIcon:SetPoint("CENTER", close, "CENTER")
    frame.optionsButton = Button(header, L["Options"], 124, function()
        frame.showOptions = not frame.showOptions
        self:RefreshMainFrame()
    end)
    frame.optionsButton:SetPoint("RIGHT", close, "LEFT", -8, 0)
    DecorateButton(frame.optionsButton, "gear")

    local filters = self.CharDB.filters
    if not FindLabel(expansions, filters.expansion) then
        filters.expansion = "wotlk"
    end
    if not FindLabel(kinds, filters.kind) then
        filters.kind = "dungeon"
    end
    frame.filters = filters
    UpdateDifficultyChoices(frame)
    frame.filterBar = CreateFrame("Frame", nil, frame)
    frame.filterBar:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -71)
    frame.filterBar:SetSize(CONTENT_WIDTH, 49)
    frame.expansionMenu = FilterDropdown(frame.filterBar, "DungeonCodexExpansionMenu", L["Expansion"], "expansion", 1,
        function() return expansions end, function() return filters.expansion end, function(value)
            filters.expansion = value
            CloseDetail(frame)
            ResetGridScroll(frame)
            self:RefreshMainFrame()
        end)
    frame.kindMenu = FilterDropdown(frame.filterBar, "DungeonCodexKindMenu", L["Type"], "type", 2,
        function() return kinds end, function() return filters.kind end, function(value)
            filters.kind = value
            CloseDetail(frame)
            ResetGridScroll(frame)
            self:RefreshMainFrame()
        end)
    frame.difficultyMenu = FilterDropdown(frame.filterBar, "DungeonCodexDifficultyMenu", L["Difficulty"], "difficulty", 3,
        function() return frame.difficultyChoices end,
        function() return frame.searchSelection and frame.searchSelection.difficulty or filters.difficulty end, function(value)
            if frame.searchSelection then
                frame.searchSelection.difficulty = value
            else
                filters.difficulty = value
                if frame.instance and not self:MatchesDifficulty(frame.instance, value) then
                    CloseDetail(frame)
                end
            end
            ResetGridScroll(frame)
            self:RefreshMainFrame()
        end)

    frame.grid = CreateFrame("ScrollFrame", "DungeonCodexGridScroll", frame, "UIPanelScrollFrameTemplate")
    frame.grid:EnableMouseWheel(true)
    frame.grid:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -184)
    frame.grid:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING - SCROLLBAR_SPACE, PADDING)
    Theme.SkinScroll(frame.grid)
    frame.gridContent = CreateFrame("Frame", nil, frame.grid)
    frame.gridContent:SetSize(GRID_WIDTH, 1)
    frame.grid:SetScrollChild(frame.gridContent)
    frame.cards = {}
    frame.collectionTitle = Text(frame, "GameFontNormalLarge", "TOPLEFT", frame, "TOPLEFT", PADDING, -164, Colors.gold)
    frame.collectionRule = Theme.Rule(frame)
    frame.collectionRule:SetPoint("LEFT", frame.collectionTitle, "RIGHT", 13, 0)
    frame.collectionRule:SetPoint("RIGHT", frame, "TOPRIGHT", -PADDING, -172)
    frame.empty = Text(frame, "GameFontHighlight", "TOPLEFT", frame.grid, "TOPLEFT", 0, -8, Colors.muted)
    frame.searchBar = CreateSearchBar(frame)
    frame:RegisterEvent("PLAYER_LEVEL_UP")
    frame:RegisterEvent("DISPLAY_SIZE_CHANGED")
    frame:SetScript("OnEvent", function(_, event, level)
        if event == "DISPLAY_SIZE_CHANGED" then
            FitFrame(frame)
        else
            frame.playerLevel = level
            if filters.atPlayerLevel then
                self:RefreshMainFrame()
            end
        end
    end)

    frame.detail = CreateFrame("Frame", nil, frame)
    frame.detail:SetSize(CONTENT_WIDTH, 490)
    frame.detail:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -154)
    frame.back = Button(frame, "‹ " .. L["Instances"], 124, function()
        CloseDetail(frame)
        self:RefreshMainFrame()
    end)
    frame.back:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -122)
    frame.instanceTitle = Text(frame, "GameFontNormalLarge", "LEFT", frame.back, "RIGHT", 14, 0, Colors.gold)

    frame.options = CreateOptions(frame)
    frame:Hide()
    self.mainFrame = frame
    return frame
end

function JD:RefreshMainFrame()
    local frame = self.mainFrame
    if not frame or not frame:IsShown() then
        return
    end
    frame.optionsButton:SetText(frame.showOptions and L["Back"] or L["Options"])
    Theme.SetButtonSelected(frame.optionsButton, frame.showOptions)
    if frame.showOptions then
        frame.filterBar:Hide()
        frame.grid:Hide()
        frame.searchBar:Hide()
        frame.collectionTitle:Hide()
        frame.collectionRule:Hide()
        frame.empty:Hide()
        frame.detail:Hide()
        frame.back:Hide()
        frame.instanceTitle:Hide()
        frame.options:Show()
        RenderOptions(frame.options)
        return
    end

    frame.options:Hide()
    frame.filterBar:Show()
    local filters = frame.filters
    UpdateDifficultyChoices(frame)
    local selection = frame.searchSelection
    local global = frame.searchQuery and not frame.instance
    local expansion = selection and frame.instance.expansion or filters.expansion
    local kind = selection and frame.instance.kind or filters.kind
    local difficulty = selection and selection.difficulty or filters.difficulty
    local scoped = not global and not selection
    RenderDropdown(frame.expansionMenu, global and L["All expansions"] or FindLabel(expansions, expansion), scoped)
    RenderDropdown(frame.kindMenu, global and L["All types"] or FindLabel(kinds, kind), scoped)
    RenderDropdown(frame.difficultyMenu, global and L["All difficulties"] or self.DifficultyNames[difficulty] or "—",
        not global and #frame.difficultyChoices > 0)

    if frame.instance then
        frame.grid:Hide()
        frame.searchBar:Hide()
        frame.collectionTitle:Hide()
        frame.collectionRule:Hide()
        frame.empty:Hide()
        frame.back:Show()
        frame.back:SetText("‹ " .. (selection and L["Results"] or FindLabel(kinds, kind)))
        frame.instanceTitle:SetText(self:GetInstanceName(frame.instance))
        frame.instanceTitle:Show()
        frame.detail:Show()
        if not frame.tabs then
            frame.tabs = self:CreateTabs(frame.detail)
        end
        frame.tabs:Render(frame.instance, difficulty)
        if frame.openQuestID then
            frame.tabs:OpenQuest(frame.openQuestID)
            frame.openQuestID = nil
        end
    else
        frame.detail:Hide()
        frame.back:Hide()
        frame.instanceTitle:Hide()
        frame.searchBar:Show()
        local playerLevel = filters.atPlayerLevel and (frame.playerLevel or UnitLevel("player"))
        frame.levelButton:SetText(playerLevel and playerLevel > 0 and L["At my level · %d"]:format(playerLevel)
            or L["At my level"])
        Theme.SetButtonSelected(frame.levelButton, filters.atPlayerLevel)
        frame.collectionTitle:Show()
        frame.collectionRule:Show()
        frame.grid:Show()
        RenderGrid(frame)
    end
end

function JD:ToggleMainFrame()
    local frame = self:CreateMainFrame()
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        self:RefreshMainFrame()
    end
end

function JD:ShowOptions()
    local frame = self:CreateMainFrame()
    frame.showOptions = true
    frame:Show()
    self:RefreshMainFrame()
end
