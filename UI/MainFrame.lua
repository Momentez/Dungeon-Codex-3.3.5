local JD = JournalDeDonjon
local Theme = JD.Theme
local Colors = Theme.colors

local WIDTH, HEIGHT = 900, 660
local PADDING = 24
local CONTENT_WIDTH = WIDTH - 2 * PADDING
local FILTER_GAP = 18
local FILTER_WIDTH = (CONTENT_WIDTH - 2 * FILTER_GAP) / 3
local SCROLLBAR_SPACE = 26
local GRID_WIDTH = CONTENT_WIDTH - SCROLLBAR_SPACE
local CARD_HEIGHT, CARD_GAP = 148, 14
local CARD_WIDTH = (GRID_WIDTH - CARD_GAP) / 2

local expansions = {
    { value = "wotlk", label = "Wrath of the Lich King" },
    { value = "tbc", label = "Burning Crusade" },
    { value = "classic", label = "Classic" },
}
local kinds = {
    { value = "dungeon", label = "Donjons" },
    { value = "raid", label = "Raids" },
}

local function Button(parent, label, width, script, style)
    local button = Theme.Button(parent, label, width, 28, style)
    button:SetScript("OnClick", script)
    return button
end

local function Text(parent, font, point, relative, relativePoint, x, y, color)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint(point, relative, relativePoint, x, y)
    text:SetJustifyH("LEFT")
    if color then
        text:SetTextColor(unpack(color))
    end
    return text
end

local function FindLabel(options, value)
    for _, option in ipairs(options) do
        if option.value == value then
            return option.label
        end
    end
end

local function Dropdown(parent, name, label, column, choices, current, select)
    local x = (column - 1) * (FILTER_WIDTH + FILTER_GAP)
    local caption = Text(parent, "GameFontHighlightSmall", "TOPLEFT", parent, "TOPLEFT", x + 2, 0, Colors.muted)
    caption:SetText(label)

    local menu = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
    menu:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -17)
    UIDropDownMenu_SetWidth(menu, FILTER_WIDTH, 0)
    UIDropDownMenu_SetAnchor(menu, -4, -1, "TOPLEFT", menu, "BOTTOMLEFT")
    Theme.ApplySurface(menu, Colors.inset, Colors.border)
    _G[name .. "Left"]:Hide()
    _G[name .. "Middle"]:Hide()
    _G[name .. "Right"]:Hide()

    local value = _G[name .. "Text"]
    value:ClearAllPoints()
    value:SetPoint("LEFT", menu, "LEFT", 12, 0)
    value:SetSize(FILTER_WIDTH - 48, 20)
    value:SetFontObject(GameFontHighlight)
    value:SetJustifyH("LEFT")
    value:SetTextColor(unpack(Colors.text))

    local button = _G[name .. "Button"]
    button:ClearAllPoints()
    button:SetAllPoints(menu)
    for _, suffix in ipairs({ "NormalTexture", "PushedTexture", "DisabledTexture", "HighlightTexture" }) do
        local texture = _G[name .. "Button" .. suffix]
        texture:ClearAllPoints()
        texture:SetPoint("RIGHT", button, "RIGHT", -5, 0)
    end
    _G[name .. "ButtonNormalTexture"]:SetVertexColor(unpack(Colors.muted))
    _G[name .. "ButtonPushedTexture"]:SetVertexColor(unpack(Colors.gold))
    button:SetScript("OnEnter", function(self)
        if self:IsEnabled() == 1 then
            menu:SetBackdropColor(unpack(Colors.raised))
            menu:SetBackdropBorderColor(unpack(Colors.gold))
        end
    end)
    button:SetScript("OnLeave", function()
        menu:SetBackdropColor(unpack(Colors.inset))
        menu:SetBackdropBorderColor(unpack(Colors.border))
    end)
    UIDropDownMenu_Initialize(menu, function()
        for _, option in ipairs(choices()) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = option.label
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

local function UpdateDifficultyChoices(frame)
    local filters = frame.filters
    local choices, supported = {}, {}
    for _, instance in ipairs(JD.Instances) do
        if instance.expansion == filters.expansion and instance.kind == filters.kind then
            for _, key in ipairs(instance.difficulties) do
                supported[key] = true
            end
        end
    end
    for _, key in ipairs(JD.Difficulties[filters.kind]) do
        if supported[key] then
            choices[#choices + 1] = { value = key, label = JD.DifficultyNames[key] }
        end
    end
    frame.difficultyChoices = choices
    if not supported[filters.difficulty] then
        filters.difficulty = choices[1] and choices[1].value
    end
end

local function ResetGridScroll(frame)
    frame.grid:SetVerticalScroll(0)
end

local function CreateCard(frame, index)
    local card = CreateFrame("Frame", nil, frame.gridContent)
    card:SetSize(CARD_WIDTH, CARD_HEIGHT)
    local column = (index - 1) % 2
    local row = math.floor((index - 1) / 2)
    card:SetPoint("TOPLEFT", frame.gridContent, "TOPLEFT",
        column * (CARD_WIDTH + CARD_GAP), -row * (CARD_HEIGHT + CARD_GAP))
    Theme.ApplySurface(card, Colors.panel, Colors.border)

    local portrait = CreateFrame("Frame", nil, card)
    portrait:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -14)
    portrait:SetSize(56, 56)
    Theme.ApplySurface(portrait, Colors.inset, Colors.border)
    card.icon = portrait:CreateTexture(nil, "ARTWORK")
    card.icon:SetPoint("TOPLEFT", portrait, "TOPLEFT", 3, -3)
    card.icon:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", -3, 3)
    card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    card.title = Text(card, "GameFontNormalHuge", "TOPLEFT", portrait, "TOPRIGHT", 14, -1, Colors.gold)
    card.title:SetWidth(CARD_WIDTH - 98)
    card.level = Text(card, "GameFontHighlightSmall", "TOPLEFT", card.title, "BOTTOMLEFT", 0, -5, Colors.muted)
    card.level:SetWidth(CARD_WIDTH - 98)
    card.quests = Text(card, "GameFontHighlightSmall", "TOPLEFT", card, "TOPLEFT", 14, -82, Colors.muted)
    card.quests:SetWidth(CARD_WIDTH - 28)

    local footer = card:CreateTexture(nil, "BACKGROUND")
    footer:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 1, 1)
    footer:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, 1)
    footer:SetHeight(42)
    footer:SetTexture(unpack(Colors.inset))

    local rule = Theme.Rule(card)
    rule:SetPoint("TOPLEFT", footer, "TOPLEFT")
    rule:SetPoint("TOPRIGHT", footer, "TOPRIGHT")

    local function openInstance()
        frame.instance = card.instance
        JD:RefreshMainFrame()
    end

    local body = CreateFrame("Button", nil, card)
    body:SetAllPoints(card)
    body:SetFrameLevel(card:GetFrameLevel() + 2)
    local function highlightCard()
        card:SetBackdropColor(unpack(Colors.raised))
        card:SetBackdropBorderColor(unpack(Colors.gold))
    end
    local function resetCard()
        card:SetBackdropColor(unpack(Colors.panel))
        card:SetBackdropBorderColor(unpack(Colors.border))
    end
    body:SetScript("OnEnter", highlightCard)
    body:SetScript("OnLeave", resetCard)
    body:SetScript("OnHide", resetCard)
    body:SetScript("OnClick", openInstance)

    card.open = Button(card, "Consulter", 118, openInstance, "primary")
    card.open:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 14, 8)
    card.open:SetFrameLevel(card:GetFrameLevel() + 3)
    card.map = Button(card, "Voir sur la carte", 132, function()
        local success, message = JD:ShowMapPin(card.instance.entrance, card.instance.name)
        if not success then
            JD:Print(message)
        end
    end)
    card.map:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -14, 8)
    card.map:SetFrameLevel(card:GetFrameLevel() + 3)
    return card
end

local function QuestCount(count, label, key)
    local color = Colors.status[key]
    return string.format("|cff%02x%02x%02x%d %s|r",
        math.floor(color[1] * 255 + 0.5), math.floor(color[2] * 255 + 0.5),
        math.floor(color[3] * 255 + 0.5), count, label)
end

local function SetCard(card, instance, difficulty)
    card.instance = instance
    local icon = instance.icon
    if icon and not string.find(icon, "\\", 1, true) then
        icon = "Interface\\Icons\\" .. icon
    end
    if not icon then
        icon = instance.kind == "raid" and "Interface\\Icons\\Achievement_Raid_Naxxramas"
            or "Interface\\Icons\\INV_Misc_Key_10"
    end
    card.icon:SetTexture(icon)
    card.title:SetText(instance.name)
    local range = instance.levelsByDifficulty and instance.levelsByDifficulty[difficulty] or instance.levels
    local minLevel, maxLevel = unpack(range)
    local levels = tostring(minLevel)
    if maxLevel and maxLevel ~= minLevel then
        levels = levels .. "–" .. maxLevel
    end
    local itemLevel = instance.itemLevel
    if instance.itemLevels then
        itemLevel = instance.itemLevels[difficulty]
    end
    card.level:SetText("Niv. " .. levels .. "   ·   Niv. moyen du butin " .. (itemLevel or "—"))

    local available, active, complete, unknown = JD:GetQuestCounts(instance, difficulty)
    if available + active + complete + unknown == 0 then
        card.quests:SetText("Aucune quête répertoriée")
    else
        local status = "Quêtes  " .. QuestCount(available, "à prendre", "available")
            .. "  ·  " .. QuestCount(active, "en cours", "active")
            .. "  ·  " .. QuestCount(complete, "terminées", "complete")
        if unknown > 0 then
            status = status .. "  ·  " .. QuestCount(unknown, "à vérifier", "unknown")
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
    for _, instance in ipairs(JD.Instances) do
        if instance.expansion == filters.expansion and instance.kind == filters.kind
            and JD:MatchesDifficulty(instance, filters.difficulty) then
            count = count + 1
            local card = frame.cards[count]
            if not card then
                card = CreateCard(frame, count)
                frame.cards[count] = card
            end
            SetCard(card, instance, filters.difficulty)
        end
    end
    for index = count + 1, #frame.cards do
        frame.cards[index]:Hide()
    end
    frame.gridContent:SetHeight(math.max(1, math.ceil(count / 2) * (CARD_HEIGHT + CARD_GAP) - CARD_GAP))
    frame.grid:UpdateScrollChildRect()
    if filters.kind == "raid" then
        frame.collectionTitle:SetText(count .. (count > 1 and " raids" or " raid"))
    else
        frame.collectionTitle:SetText(count .. (count > 1 and " donjons" or " donjon"))
    end
    if count == 0 then
        local message = "Aucune instance pour cette difficulté."
        if filters.kind == "raid" and #frame.difficultyChoices == 0 then
            message = "Aucun raid répertorié pour cette extension."
        end
        frame.empty:SetText(message)
        frame.empty:Show()
    else
        frame.empty:Hide()
    end
end

local modifierKeys = {
    LSHIFT = true, RSHIFT = true, SHIFT = true,
    LCTRL = true, RCTRL = true, CTRL = true,
    LALT = true, RALT = true, ALT = true,
    UNKNOWN = true,
}

local function CreateOptions(frame)
    local panel = CreateFrame("Frame", nil, frame)
    panel:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -76)
    panel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING, 22)
    local title = Text(panel, "GameFontNormalLarge", "TOPLEFT", panel, "TOPLEFT", 0, 0, Colors.gold)
    title:SetText("Options")
    panel.checkboxes = {}

    local rows = {
        { name = "discovery", label = "Mode Découverte",
            description = "Masque les boss, leurs compétences et leur butin jusqu’à la rencontre." },
        { name = "tracker", label = "Afficher le mini-traqueur en instance",
            description = "Suit les boss restants et les quêtes de l’instance." },
        { name = "minimap", label = "Afficher le bouton de la minicarte",
            description = "Glisser pour déplacer le bouton. Clic droit pour le masquer." },
    }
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
    end

    local binding = CreateFrame("Frame", nil, panel)
    binding:SetPoint("TOPLEFT", panel, "TOPLEFT", 530, -34)
    binding:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -34)
    binding:SetHeight(130)
    Theme.ApplySurface(binding, Colors.panel, Colors.border)
    local bindingTitle = Text(binding, "GameFontNormal", "TOPLEFT", binding, "TOPLEFT", 16, -16, Colors.text)
    bindingTitle:SetText("Raccourci du journal")
    local capture = CreateFrame("Frame", nil, panel)
    capture:Hide()
    panel.capture = capture
    panel.bindingMessage = Text(binding, "GameFontHighlightSmall", "TOPLEFT", bindingTitle, "BOTTOMLEFT", 0, -48, Colors.gold)
    panel.bindingMessage:SetWidth(290)
    panel.bindingButton = Button(binding, "", 202, function()
        panel.bindingMessage:SetText("Appuyez sur les touches du raccourci. Échap pour annuler.")
        capture:Show()
        capture:EnableKeyboard(true)
        JD:RefreshMainFrame()
    end)
    panel.bindingButton:SetPoint("TOPLEFT", bindingTitle, "BOTTOMLEFT", 0, -10)
    local clear = Button(binding, "Effacer", 80, function()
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
    panel:SetScript("OnHide", function()
        capture:Hide()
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
        panel.bindingButton:SetText("En attente d’un raccourci")
    else
        panel.bindingButton:SetText(key and GetBindingText(key, "KEY_", 1) or "Assigner un raccourci")
    end
end

function JD:CreateMainFrame()
    if self.mainFrame then
        return self.mainFrame
    end

    local frame = CreateFrame("Frame", "JournalDeDonjonFrame", UIParent)
    frame:SetSize(WIDTH, HEIGHT)
    local scale = math.min(1, (UIParent:GetWidth() - 20) / WIDTH, (UIParent:GetHeight() - 20) / HEIGHT)
    if scale > 0 then
        frame:SetScale(scale)
    end
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    Theme.ApplySurface(frame, Colors.window, Colors.border)
    local position = self.CharDB.window
    if type(position) == "table" and position.point and position.relativePoint
        and type(position.x) == "number" and type(position.y) == "number" then
        frame:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER")
    end
    tinsert(UISpecialFrames, frame:GetName())

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -10)
    header:SetSize(716, 46)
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
    crest:SetPoint("LEFT", header, "LEFT", 0, 0)
    crest:SetSize(38, 38)
    Theme.ApplySurface(crest, Colors.raised, Colors.border)
    local icon = crest:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", crest, "TOPLEFT", 3, -3)
    icon:SetPoint("BOTTOMRIGHT", crest, "BOTTOMRIGHT", -3, 3)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Book_11")
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local title = Text(header, "GameFontNormalHuge", "LEFT", crest, "RIGHT", 12, 0, Colors.gold)
    title:SetText("Journal de Donjon")

    local headerRule = Theme.Rule(frame)
    headerRule:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -59)
    headerRule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PADDING, -59)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PADDING, -17)
    close:SetScript("OnClick", function()
        frame:Hide()
    end)
    frame.optionsButton = Button(frame, "Options", 94, function()
        frame.showOptions = not frame.showOptions
        self:RefreshMainFrame()
    end)
    frame.optionsButton:SetPoint("RIGHT", close, "LEFT", -8, 0)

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
    frame.filterBar:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -68)
    frame.filterBar:SetSize(CONTENT_WIDTH, 49)
    frame.expansionMenu = Dropdown(frame.filterBar, "JournalDeDonjonExpansionMenu", "Extension", 1,
        function() return expansions end, function() return filters.expansion end, function(value)
            filters.expansion = value
            frame.instance = nil
            ResetGridScroll(frame)
            self:RefreshMainFrame()
        end)
    frame.kindMenu = Dropdown(frame.filterBar, "JournalDeDonjonKindMenu", "Type", 2,
        function() return kinds end, function() return filters.kind end, function(value)
            filters.kind = value
            frame.instance = nil
            ResetGridScroll(frame)
            self:RefreshMainFrame()
        end)
    frame.difficultyMenu = Dropdown(frame.filterBar, "JournalDeDonjonDifficultyMenu", "Difficulté", 3,
        function() return frame.difficultyChoices end, function() return filters.difficulty end, function(value)
            filters.difficulty = value
            if frame.instance and not self:MatchesDifficulty(frame.instance, value) then
                frame.instance = nil
            end
            ResetGridScroll(frame)
            self:RefreshMainFrame()
        end)

    frame.grid = CreateFrame("ScrollFrame", "JournalDeDonjonGridScroll", frame, "UIPanelScrollFrameTemplate")
    frame.grid:EnableMouseWheel(true)
    frame.grid:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -154)
    frame.grid:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING - SCROLLBAR_SPACE, PADDING)
    frame.gridContent = CreateFrame("Frame", nil, frame.grid)
    frame.gridContent:SetSize(GRID_WIDTH, 1)
    frame.grid:SetScrollChild(frame.gridContent)
    frame.cards = {}
    frame.collectionTitle = Text(frame, "GameFontNormalLarge", "TOPLEFT", frame, "TOPLEFT", PADDING, -129, Colors.text)
    frame.empty = Text(frame, "GameFontHighlight", "TOPLEFT", frame.grid, "TOPLEFT", 0, -8, Colors.muted)

    frame.detail = CreateFrame("Frame", nil, frame)
    frame.detail:SetSize(CONTENT_WIDTH, 490)
    frame.detail:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -154)
    frame.back = Button(frame, "‹ Instances", 104, function()
        frame.instance = nil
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
    frame.optionsButton:SetText(frame.showOptions and "Retour" or "Options")
    Theme.SetButtonSelected(frame.optionsButton, frame.showOptions)
    if frame.showOptions then
        frame.filterBar:Hide()
        frame.grid:Hide()
        frame.collectionTitle:Hide()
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
    UIDropDownMenu_SetText(frame.expansionMenu, FindLabel(expansions, filters.expansion))
    UIDropDownMenu_SetText(frame.kindMenu, FindLabel(kinds, filters.kind))
    UIDropDownMenu_SetText(frame.difficultyMenu, self.DifficultyNames[filters.difficulty] or "—")
    if #frame.difficultyChoices == 0 then
        UIDropDownMenu_DisableDropDown(frame.difficultyMenu)
    else
        UIDropDownMenu_EnableDropDown(frame.difficultyMenu)
    end

    if frame.instance then
        frame.grid:Hide()
        frame.collectionTitle:Hide()
        frame.empty:Hide()
        frame.back:Show()
        frame.back:SetText("‹ " .. FindLabel(kinds, filters.kind))
        frame.instanceTitle:SetText(frame.instance.name)
        frame.instanceTitle:Show()
        frame.detail:Show()
        if not frame.tabs then
            frame.tabs = self:CreateTabs(frame.detail)
        end
        frame.tabs:Render(frame.instance, filters.difficulty)
    else
        frame.detail:Hide()
        frame.back:Hide()
        frame.instanceTitle:Hide()
        frame.collectionTitle:Show()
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
