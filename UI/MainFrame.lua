local JD = JournalDeDonjon

local WIDTH, HEIGHT = 800, 588
local CARD_WIDTH, CARD_HEIGHT, CARD_GAP = 356, 102, 12

local expansions = {
    { value = "wotlk", label = "Wrath of the Lich King" },
    { value = "tbc", label = "Burning Crusade" },
    { value = "classic", label = "Classic" },
}
local kinds = {
    { value = "dungeon", label = "Donjons" },
    { value = "raid", label = "Raids" },
}

local cardBackdrop = {
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 10,
    insets = { left = 2, right = 2, top = 2, bottom = 2 },
}

local function Button(parent, label, width, script)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, 24)
    button:SetText(label)
    button:SetScript("OnClick", script)
    return button
end

local function Text(parent, font, point, relative, relativePoint, x, y)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint(point, relative, relativePoint, x, y)
    text:SetJustifyH("LEFT")
    return text
end

local function FindLabel(options, value)
    for _, option in ipairs(options) do
        if option.value == value then
            return option.label
        end
    end
end

local function Dropdown(parent, name, label, x, width, choices, current, select)
    local text = Text(parent, "GameFontNormalSmall", "TOPLEFT", parent, "TOPLEFT", x + 17, 0)
    text:SetText(label)
    local menu = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
    menu:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -12)
    UIDropDownMenu_SetWidth(menu, width)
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
    card:SetBackdrop(cardBackdrop)
    card:SetBackdropColor(0.13, 0.13, 0.15, 0.88)
    card:SetBackdropBorderColor(0.43, 0.4, 0.33, 1)

    card.icon = card:CreateTexture(nil, "ARTWORK")
    card.icon:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -13)
    card.icon:SetSize(46, 46)
    card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    card.title = Text(card, "GameFontNormal", "TOPLEFT", card.icon, "TOPRIGHT", 12, 0)
    card.title:SetWidth(CARD_WIDTH - 85)
    card.level = Text(card, "GameFontHighlightSmall", "TOPLEFT", card.title, "BOTTOMLEFT", 0, -4)
    card.quests = Text(card, "GameFontHighlightSmall", "TOPLEFT", card.level, "BOTTOMLEFT", 0, -5)
    card.quests:SetWidth(CARD_WIDTH - 85)

    local open = CreateFrame("Button", nil, card)
    open:SetAllPoints(card)
    open:SetFrameLevel(card:GetFrameLevel() + 1)
    open:SetScript("OnEnter", function()
        card:SetBackdropBorderColor(0.86, 0.71, 0.41, 1)
    end)
    open:SetScript("OnLeave", function()
        card:SetBackdropBorderColor(0.43, 0.4, 0.33, 1)
    end)
    open:SetScript("OnClick", function()
        frame.instance = card.instance
        JD:RefreshMainFrame()
    end)

    card.map = Button(card, "Voir sur la carte", 113, function()
        local success, message = JD:ShowMapPin(card.instance.entrance, card.instance.name)
        if not success then
            JD:Print(message)
        end
    end)
    card.map:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -10, 8)
    card.map:SetFrameLevel(card:GetFrameLevel() + 2)
    return card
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
        local status = string.format("%d à prendre · %d en cours · %d terminées", available, active, complete)
        if unknown > 0 then
            status = status .. string.format(" · %d inconnues", unknown)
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
    panel:SetPoint("TOPLEFT", frame, "TOPLEFT", 26, -76)
    panel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -26, 22)
    local title = Text(panel, "GameFontNormalLarge", "TOPLEFT", panel, "TOPLEFT", 0, 0)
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
        local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        check:SetSize(28, 28)
        check:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -30 - (index - 1) * 55)
        check:SetScript("OnClick", function(button)
            JD:SetOption(name, button:GetChecked() and true or false)
        end)
        local label = Text(panel, "GameFontNormal", "LEFT", check, "RIGHT", 4, 0)
        label:SetText(row.label)
        local description = Text(panel, "GameFontHighlightSmall", "TOPLEFT", label, "BOTTOMLEFT", 0, -4)
        description:SetText(row.description)
        panel.checkboxes[name] = check
    end

    local bindingTitle = Text(panel, "GameFontNormal", "TOPLEFT", panel, "TOPLEFT", 0, -211)
    bindingTitle:SetText("Raccourci du journal")
    local capture = CreateFrame("Frame", nil, panel)
    capture:Hide()
    panel.capture = capture
    panel.bindingMessage = Text(panel, "GameFontHighlightSmall", "TOPLEFT", bindingTitle, "BOTTOMLEFT", 0, -42)
    panel.bindingMessage:SetTextColor(1, 0.69, 0.48)
    panel.bindingButton = Button(panel, "", 250, function()
        panel.bindingMessage:SetText("Appuyez sur les touches du raccourci. Échap pour annuler.")
        capture:Show()
        capture:EnableKeyboard(true)
        JD:RefreshMainFrame()
    end)
    panel.bindingButton:SetPoint("TOPLEFT", bindingTitle, "BOTTOMLEFT", 0, -10)
    local clear = Button(panel, "Effacer", 78, function()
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
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
    })
    frame:SetBackdropColor(0.75, 0.75, 0.8, 1)
    local position = self.CharDB.window
    if type(position) == "table" and position.point and position.relativePoint
        and type(position.x) == "number" and type(position.y) == "number" then
        frame:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER")
    end
    tinsert(UISpecialFrames, frame:GetName())

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -13)
    header:SetSize(540, 31)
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
    local icon = header:CreateTexture(nil, "ARTWORK")
    icon:SetSize(24, 24)
    icon:SetPoint("LEFT", header, "LEFT", 2, 0)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Book_11")
    local title = Text(header, "GameFontNormalLarge", "LEFT", icon, "RIGHT", 8, 0)
    title:SetText("Journal de Donjon")

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -10, -10)
    close:SetScript("OnClick", function()
        frame:Hide()
    end)
    frame.optionsButton = Button(frame, "Options", 88, function()
        frame.showOptions = not frame.showOptions
        self:RefreshMainFrame()
    end)
    frame.optionsButton:SetPoint("RIGHT", close, "LEFT", -3, 0)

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
    frame.filterBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 15, -47)
    frame.filterBar:SetSize(740, 44)
    frame.expansionMenu = Dropdown(frame.filterBar, "JournalDeDonjonExpansionMenu", "Extension", 0, 181,
        function() return expansions end, function() return filters.expansion end, function(value)
            filters.expansion = value
            frame.instance = nil
            ResetGridScroll(frame)
            self:RefreshMainFrame()
        end)
    frame.kindMenu = Dropdown(frame.filterBar, "JournalDeDonjonKindMenu", "Type", 217, 101,
        function() return kinds end, function() return filters.kind end, function(value)
            filters.kind = value
            frame.instance = nil
            ResetGridScroll(frame)
            self:RefreshMainFrame()
        end)
    frame.difficultyMenu = Dropdown(frame.filterBar, "JournalDeDonjonDifficultyMenu", "Difficulté", 355, 167,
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
    frame.grid:SetPoint("TOPLEFT", frame, "TOPLEFT", 25, -101)
    frame.grid:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -48, 23)
    frame.gridContent = CreateFrame("Frame", nil, frame.grid)
    frame.gridContent:SetSize(CARD_WIDTH * 2 + CARD_GAP, 1)
    frame.grid:SetScrollChild(frame.gridContent)
    frame.cards = {}
    frame.empty = Text(frame, "GameFontHighlight", "TOPLEFT", frame.grid, "TOPLEFT", 3, -8)

    frame.detail = CreateFrame("Frame", nil, frame)
    frame.detail:SetSize(760, 450)
    frame.detail:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -120)
    frame.back = Button(frame, "‹ Instances", 96, function()
        frame.instance = nil
        self:RefreshMainFrame()
    end)
    frame.back:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -89)
    frame.instanceTitle = Text(frame, "GameFontNormalLarge", "LEFT", frame.back, "RIGHT", 12, 0)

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
    if frame.showOptions then
        frame.filterBar:Hide()
        frame.grid:Hide()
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
        frame.empty:Hide()
        frame.back:Show()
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
