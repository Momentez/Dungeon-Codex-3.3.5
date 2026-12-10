-- Depuis la racine du dépôt : lua5.1 tools/locales/smoke_locale.lua
-- Charge le TOC à chaque démarrage simulé. Le calcul des glyphes est approximatif.
assert(_VERSION == "Lua 5.1", "Exécuter ce test avec Lua 5.1")

local addonName = "DungeonCodex"
local function noop() end
local assetRoot = "Interface\\AddOns\\DungeonCodex\\Assets\\Branding\\"
local brandingFiles = {
    icon64 = {name = "DungeonCodex_Icon_64.tga", pixels = 64},
    icon128 = {name = "DungeonCodex_Icon_128.tga", pixels = 128},
    logo = {name = "DungeonCodex_Logo_512.tga", pixels = 512},
}
local projectURL = "https://github.com/Momentez/Dungeon-Codex-3.3.5"

local objects = {}
local function fontSize(widget)
    return widget.font and widget.font[2] or 12
end

function objects:GetStringWidth()
    local width = 0
    local text = (self.text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    for glyph in text:gmatch("[^\128-\191][\128-\191]*") do
        width = width + (glyph:byte() >= 227 and 1 or 0.55) * fontSize(self)
    end
    return width
end

local function anchorFraction(anchor, axis)
    if axis == 1 then
        if anchor:find("LEFT", 1, true) then return 0 end
        if anchor:find("RIGHT", 1, true) then return 1 end
    else
        if anchor:find("BOTTOM", 1, true) then return 0 end
        if anchor:find("TOP", 1, true) then return 1 end
    end
    return 0.5
end

local function measure(widget, axis)
    if widget.allPoints then return measure(widget.allPoints, axis) end
    local start, fraction, extent = 0, nil, widget.size[axis]
    for _, point in ipairs(widget.points) do
        local origin, size = measure(point.target, axis)
        local relative = origin + size * anchorFraction(point.relative, axis) + point[axis]
        local factor = anchorFraction(point.anchor, axis)
        if not fraction then
            start, fraction = relative, factor
        elseif not extent and factor ~= fraction then
            extent = (relative - start) / (factor - fraction)
        end
    end
    if not extent and widget.kind == "FontString" then
        extent = axis == 1 and widget:GetStringWidth() or widget:GetStringHeight()
    end
    extent = extent or 0
    return start - (fraction or 0) * extent, extent
end

function objects:GetStringHeight()
    if not self.text or self.text == "" then return 0 end
    local _, width = measure(self, 1)
    local lines = math.max(1, math.ceil(self:GetStringWidth() / math.max(1, width)))
    return lines * (fontSize(self) + 1)
end

function objects:GetName() return self.name end
function objects:GetWidth() return select(2, measure(self, 1)) end
function objects:GetHeight() return select(2, measure(self, 2)) end
function objects:GetCenter()
    local x, width = measure(self, 1)
    local y, height = measure(self, 2)
    return x + width / 2, y + height / 2
end
function objects:GetEffectiveScale()
    return (self.scale or 1) * (self.parent and self.parent:GetEffectiveScale() or 1)
end
function objects:SetWidth(width) self.size[1] = width end
function objects:SetHeight(height) self.size[2] = height end
function objects:SetSize(width, height) self.size = {width, height} end
function objects:SetAllPoints(target) self.allPoints = target or self.parent end
function objects:ClearAllPoints() self.points, self.allPoints = {}, nil end
function objects:SetPoint(anchor, target, relative, x, y)
    local point = {anchor = anchor, target = target or self.parent, relative = relative or anchor, x or 0, y or 0}
    for index, previous in ipairs(self.points) do
        if previous.anchor == anchor then self.points[index] = point; return end
    end
    self.points[#self.points + 1] = point
end
function objects:GetPoint(index)
    local point = self.points[index or 1]
    if point then return point.anchor, point.target, point.relative, point[1], point[2] end
end
function objects:StartMoving() self.moving = true end
function objects:StopMovingOrSizing() self.moving = false end

function objects:GetText() return self.text end
function objects:SetText(text)
    local previous = self.text
    self.text = text
    if self.fontString then self.fontString:SetText(text) end
    if self.kind == "GameTooltip" then self.lines = {text} end
    if self.kind == "EditBox" and previous ~= text and self.OnTextChanged then self:OnTextChanged(false) end
end
function objects:SetFocus()
    if self.focused then return end
    self.focused = true
    if self.OnEditFocusGained then self:OnEditFocusGained() end
end
function objects:ClearFocus()
    if not self.focused then return end
    self.focused = false
    if self.OnEditFocusLost then self:OnEditFocusLost() end
end
function objects:HasFocus() return self.focused == true end
function objects:HighlightText(first, last)
    self.highlighted = {first or 0, last or #self:GetText()}
end
function objects:SetOwner(owner, anchor)
    self.owner, self.tooltipAnchor = owner, anchor
    self:ClearLines()
end
function objects:IsOwned(owner) return self.owner == owner end
function objects:ClearLines() self.lines = {} end
function objects:AddLine(text) self.lines[#self.lines + 1] = text end
function objects:NumLines() return #(self.lines or {}) end

function objects:SetTexture(texture)
    self.texture = texture
    if type(texture) == "string" and texture:find("Interface\\AddOns\\", 1, true) == 1 then return true end
end
function objects:GetTexture() return self.texture end
function objects:SetTexCoord(...) self.texCoord = {...} end
function objects:GetTexCoord() return unpack(self.texCoord or {0, 1, 0, 1}) end
function objects:SetBlendMode(mode) self.blendMode = mode end
function objects:GetBlendMode() return self.blendMode or "BLEND" end
function objects:SetAlpha(alpha) self.alpha = alpha end
function objects:GetAlpha() return self.alpha or 1 end
function objects:SetHighlightTexture(texture) self.highlightTexture = texture end
function objects:SetChecked(value) self.checked = value == true end
function objects:GetChecked() return self.checked end
function objects:RegisterForClicks(...) self.registeredClicks = {...} end
function objects:RegisterForDrag(...) self.registeredDrags = {...} end

function objects:SetFont(path, size, flags) self.font = {path, size, flags}; return true end
function objects:GetFont() return unpack(self.font or {"native.ttf", 12, ""}) end
function objects:SetFontObject(font) if font then self.font = {font:GetFont()} end end
function objects:SetFontString(fontString) self.fontString = fontString end
function objects:GetFontString() return self.fontString end
function objects:SetScale(scale) self.scale = scale end
function objects:SetFrameLevel(level) self.frameLevel = level end
function objects:GetFrameLevel() return self.frameLevel or 1 end
function objects:SetScrollChild(child) self.scrollChild = child end
function objects:GetVerticalScroll() return self.verticalScroll or 0 end
function objects:GetVerticalScrollRange()
    return self.scrollChild and math.max(0, self.scrollChild:GetHeight() - self:GetHeight()) or 0
end
function objects:SetVerticalScroll(offset)
    self.verticalScroll = math.max(0, math.min(offset, self:GetVerticalScrollRange()))
end
function objects:SetScript(script, handler) self[script] = handler end
function objects:GetScript(script) return self[script] end
function objects:HookScript(script, handler)
    local previous = self[script] or noop
    self[script] = function(...) previous(...); handler(...) end
end

function objects:Show()
    local wasShown = self.shown
    self.shown = true
    if not wasShown and self.OnShow then self:OnShow() end
end

function objects:Hide()
    local wasShown = self.shown
    self.shown = false
    if wasShown and self.OnHide then self:OnHide() end
end

function objects:IsShown() return self.shown end
function objects:RegisterEvent(event) self.events[event] = true end
function objects:UnregisterEvent(event) self.events[event] = nil end

for method in ([[
    Disable Enable EnableKeyboard EnableMouse EnableMouseWheel
    SetAutoFocus SetBackdrop SetBackdropBorderColor
    SetBackdropColor SetClampedToScreen SetFrameStrata
    SetJustifyH SetJustifyV SetMovable SetNormalTexture SetPushedTexture SetDisabledTexture
    SetTextColor SetTextInsets SetThumbTexture
    SetVertexColor UpdateScrollChildRect
]]):gmatch("%S+") do
    objects[method] = noop
end

local function boot(clientLocale, account, character)
    local metadata = {}
    local env = setmetatable({
        JournalDeDonjonDB = account, JournalDeDonjonCharDB = character,
        UISpecialFrames = {}, SlashCmdList = {}, DEFAULT_CHAT_FRAME = {AddMessage = noop},
        COMBATLOG_OBJECT_AFFILIATION_MINE = 1, COMBATLOG_OBJECT_AFFILIATION_PARTY = 2,
        COMBATLOG_OBJECT_AFFILIATION_RAID = 4, bit = {bor = function() return 7 end},
        GetLocale = function() return clientLocale end,
        GetAddOnMetadata = function(name, key) return name == addonName and metadata[key] or nil end,
        GetTime = function() return 0 end,
        UnitFactionGroup = function() return "Alliance" end,
        UnitLevel = function() return 80 end,
        GetNumQuestLogEntries = function() return 0, 0 end,
        GetItemInfo = noop,
        GetSpellInfo = noop,
        GetItemQualityColor = function() return 1, 1, 1 end,
        InCombatLockdown = function() return false end,
        IsInInstance = function() return false end,
        GetBindingKey = function(action)
            if action == "JOURNALDEDONJON_TOGGLE" then return "CTRL-K" end
        end,
        GetBindingAction = function(key) return key == "CTRL-K" and "JOURNALDEDONJON_TOGGLE" or "" end,
        GetBindingText = function(key) return key end,
        GetCurrentBindingSet = function() return 1 end,
        tinsert = table.insert,
        reloads = 0,
        bindingWrites = 0,
        bindingSaves = 0,
    }, {__index = _G})
    env._G = env
    env.ReloadUI = function() env.reloads = env.reloads + 1 end
    env.GetCursorPosition = function() return env.cursorX or 0, env.cursorY or 0 end
    env.IsShiftKeyDown = function() return env.shiftKey == true end
    env.IsControlKeyDown = function() return false end
    env.GetSpellLink = function(id) return ("|Hspell:%d|h[%d]|h"):format(id, id) end
    env.ChatEdit_InsertLink = function(link) env.lastChatLink = link; return true end
    env.SetBinding = function()
        env.bindingWrites = env.bindingWrites + 1
        return true
    end
    env.SaveBindings = function() env.bindingSaves = env.bindingSaves + 1 end
    local frames = {}
    local function create(kind, name, parent, template)
        local widget = setmetatable({
            kind = kind, name = name, parent = parent, children = {}, events = {}, points = {}, size = {}, shown = true,
        }, {__index = objects})
        if name then env[name] = widget end
        if parent then parent.children[#parent.children + 1] = widget end
        frames[#frames + 1] = widget
        function widget:CreateTexture(name, layer)
            local texture = create("Texture", name, self)
            texture.layer = layer
            return texture
        end
        function widget:CreateFontString(name, _, font)
            local label = create("FontString", name, self)
            label:SetFontObject(env[font])
            return label
        end
        if template == "UIDropDownMenuTemplate" then
            widget:SetHeight(32)
            for _, suffix in ipairs({"Left", "Middle", "Right", "Text"}) do
                create(suffix == "Text" and "FontString" or "Texture", name .. suffix, widget)
            end
            local trigger = create("Button", name .. "Button", widget)
            for _, suffix in ipairs({"NormalTexture", "PushedTexture", "DisabledTexture", "HighlightTexture"}) do
                create("Texture", trigger.name .. suffix, trigger)
            end
        end
        return widget
    end
    env.CreateFrame = create
    env.CreateFont = function(name) return create("Font", name) end
    for template, size in pairs({
        GameFontHighlight = 12, GameFontHighlightSmall = 10, GameFontHighlightSmallLeft = 10,
        GameFontNormal = 12, GameFontNormalLarge = 16, GameFontNormalHuge = 20,
    }) do
        env.CreateFont(template):SetFont("native.ttf", size, "")
    end
    env.UIParent = create("Frame", "UIParent")
    env.UIParent:SetSize(800, 600)
    env.Minimap = create("Frame", "Minimap", env.UIParent)
    env.Minimap:SetSize(140, 140)
    env.GameTooltip = create("GameTooltip", "GameTooltip", env.UIParent)
    function env.GameTooltip:SetSpellByID(id) self.spellID = id end
    function env.GameTooltip:SetHyperlink(link) self.itemLink = link end
    env.GameTooltip:Hide()
    env.UIDropDownMenu_Initialize = function(menu, populate) menu.populate = populate end
    env.UIDropDownMenu_SetWidth = objects.SetWidth
    env.UIDropDownMenu_SetAnchor = noop
    env.UIDropDownMenu_SetText = objects.SetText
    env.UIDropDownMenu_EnableDropDown = function(menu) menu.disabled = false end
    env.UIDropDownMenu_DisableDropDown = function(menu) menu.disabled = true end
    env.UIDropDownMenu_CreateInfo = function() return {} end
    local entries = {}
    env.UIDropDownMenu_AddButton = function(entry) entries[#entries + 1] = entry end

    for line in io.lines(addonName .. ".toc") do
        local key, value = line:match("^##%s*([^:]+):%s*(.-)%s*$")
        if key then
            metadata[key] = value
        elseif line:match("%.lua%s*$") then
            local path = line:gsub("\\", "/"):gsub("%s+$", "")
            setfenv(assert(loadfile(path)), env)(addonName)
        end
    end
    local function fire(event, ...)
        local count = #frames
        for index = 1, count do
            local widget = frames[index]
            if widget.events[event] and widget.OnEvent then widget:OnEvent(event, ...) end
        end
    end
    fire("ADDON_LOADED", addonName)
    fire("PLAYER_LOGIN")

    local function choose(menu, value)
        assert(not menu.disabled, "Sélecteur désactivé")
        entries = {}
        menu.populate()
        for _, entry in ipairs(entries) do
            if entry.value == value then
                entry.func(entry)
                return
            end
        end
        error("Choix de langue absent : " .. value)
    end
    return env, choose, fire
end

local function checkOptions(parent, locale)
    for _, child in ipairs(parent.children) do
        if child:IsShown() and child.kind ~= "Texture" then
            if #child.points > 0 and not child.allPoints then
                local x, width = measure(child, 1)
                local y, height = measure(child, 2)
                local px, pw = measure(parent, 1)
                local py, ph = measure(parent, 2)
                local seam = 0.1
                assert(x >= px - seam and y >= py - seam and x + width <= px + pw + seam and y + height <= py + ph + seam,
                    ("Débordement des options (%s) : %s"):format(locale, tostring(child:GetText() or child:GetName() or child.kind)))
                if child.kind == "FontString" then
                    assert(child:GetStringHeight() <= height + seam,
                        ("Texte trop haut (%s) : %s"):format(locale, child:GetText() or ""))
                end
            end
            checkOptions(child, locale)
        end
    end
end

local function runSlash(client, command, argument)
    for action, handler in pairs(client.SlashCmdList) do
        local aliasPrefix = "SLASH_" .. action
        local index = 1
        while client[aliasPrefix .. index] do
            if client[aliasPrefix .. index] == command then
                assert(action == "DUNGEONCODEX")
                handler(argument or "")
                return
            end
            index = index + 1
        end
    end
    error("Commande de journal absente " .. command)
end

local function checkBrandingFiles()
    for _, asset in pairs(brandingFiles) do
        local path = "Assets/Branding/" .. asset.name
        local file = assert(io.open(path, "rb"), path)
        local header = assert(file:read(18), path)
        file:close()
        assert(#header == 18, "En-tête TGA tronqué : " .. path)
        local widthLow, widthHigh, heightLow, heightHigh = header:byte(13, 16)
        assert(widthLow and widthLow + widthHigh * 256 == asset.pixels
            and heightLow + heightHigh * 256 == asset.pixels, "Dimensions de texture incorrectes : " .. path)
    end
end

local function checkBrandTexture(texture, asset, size)
    assert(texture:IsShown() and texture:GetTexture() == assetRoot .. asset.name, asset.name)
    assert(texture:GetWidth() == size and texture:GetHeight() == size, "Proportions incorrectes : " .. asset.name)
    local left, right, top, bottom = texture:GetTexCoord()
    assert(left == 0 and right == 1 and top == 0 and bottom == 1, "Texture recadrée : " .. asset.name)
    assert(texture:GetBlendMode() == "BLEND" and texture:GetAlpha() == 1, "Effet ajouté : " .. asset.name)
end

local function findTexture(widget, path)
    for _, child in ipairs(widget.children) do
        if child.kind == "Texture" and child:GetTexture() == path then return child end
        local found = findTexture(child, path)
        if found then return found end
    end
end

local function checkBrandHeader(journal, frame)
    local header = frame.optionsButton.parent
    local icon = assert(frame.brandIcon, "Icône du journal absente")
    checkBrandTexture(icon, brandingFiles.icon128, 41)
    assert(icon:GetHeight() < header:GetHeight(), "Icône plus haute que l’en-tête")
    assert(not findTexture(header, assetRoot .. brandingFiles.logo.name), "Grand logo dans l’en-tête")
    assert(not findTexture(header, assetRoot .. brandingFiles.icon64.name), "Icône 64 px dans l’en-tête")

    local savedPosition = journal.CharDB.window
    local point, parent, relativePoint, x, y = frame:GetPoint()
    header:OnDragStart()
    assert(frame.moving)
    frame:SetPoint(point, parent, relativePoint, x + 8, y - 7)
    header:OnDragStop()
    local position = journal.CharDB.window
    assert(not frame.moving and position.point == point and position.relativePoint == relativePoint
        and position.x == x + 8 and position.y == y - 7, "Déplacement du journal non enregistré")
    frame:SetPoint(point, parent, relativePoint, x, y)
    journal.CharDB.window = savedPosition
end

local function checkBrandMinimap(client, journal, frame)
    local button = assert(client.DungeonCodexMinimapButton, "Bouton de minicarte absent")
    local path = assetRoot .. brandingFiles.icon64.name
    local normal = assert(findTexture(button, path), "Icône de minicarte absente")
    checkBrandTexture(normal, brandingFiles.icon64, 18)
    assert(normal.layer == "ARTWORK")
    assert(findTexture(button, "Interface\\Minimap\\MiniMap-TrackingBorder"), "Contour natif absent")
    assert(button.highlightTexture == "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    assert(button.registeredClicks[1] == "LeftButtonUp" and button.registeredClicks[2] == "RightButtonUp")
    assert(button.registeredDrags[1] == "LeftButton")

    local savedAngle = journal.DB.minimapAngle
    runSlash(client, "/dc", "minimap")
    assert(button:IsShown() and frame:IsShown())
    button:OnClick("LeftButton")
    assert(not frame:IsShown(), "Le clic sur la minicarte ne ferme pas le journal")
    button:OnClick("LeftButton")
    assert(frame:IsShown(), "Le clic sur la minicarte n’ouvre pas le journal")

    button:OnEnter()
    local tooltip = journal.Theme.Tooltip()
    assert(tooltip:IsShown() and tooltip:IsOwned(button) and tooltip.tooltipAnchor == "ANCHOR_LEFT")
    assert(tooltip.lines[1] == "|T" .. path .. ":14:14:0:0|t " .. journal.L["Dungeon Codex"])
    assert(tooltip.lines[2] == journal.L["Left-click to open the journal."])
    assert(tooltip.lines[3] == journal.L["Right-click to hide the button."])
    assert(tooltip.lines[4] == journal.L["Drag to move around the minimap."] and tooltip:NumLines() == 4)
    button:OnLeave()
    assert(not tooltip:IsShown(), "Infobulle de minicarte persistante")

    local centerX, centerY = client.Minimap:GetCenter()
    local scale = client.Minimap:GetEffectiveScale()
    client.cursorX, client.cursorY = centerX * scale, (centerY + 40) * scale
    button:OnDragStart()
    assert(button:GetScript("OnUpdate") and math.abs(journal.DB.minimapAngle - 90) < 0.001)
    local point, parent, relativePoint, x, y = button:GetPoint()
    assert(point == "CENTER" and parent == client.Minimap and relativePoint == "CENTER"
        and math.abs(x) < 0.001 and math.abs(y - (client.Minimap:GetHeight() / 2 + 5)) < 0.001)
    button:OnEnter()
    assert(not tooltip:IsShown(), "Infobulle de minicarte affichée pendant le glissement")
    button:OnClick("LeftButton")
    assert(frame:IsShown(), "Le glissement déclenche un clic sur le journal")
    button:OnDragStop()
    assert(not button:GetScript("OnUpdate"))
    button:OnClick("RightButton")
    assert(not button:IsShown() and not journal.DB.options.minimap, "Le clic droit ne masque pas la minicarte")
    journal.DB.minimapAngle = savedAngle
end

local function checkBrandAbout(client, journal, frame)
    local options = frame.options
    local about = assert(options.about, "Panneau À propos absent")
    assert(options:IsShown() and about:IsShown())
    local version = client.GetAddOnMetadata(addonName, "Version")
    local author = client.GetAddOnMetadata(addonName, "Author")
    assert(version == journal.VERSION and author == "Momentez")
    checkBrandTexture(about.logo, brandingFiles.logo, 68)
    assert(about.name:GetText() == journal.L["Dungeon Codex"])
    assert(about.version:GetText() == journal.L["Version %s"]:format(version))
    assert(about.author:GetText() == journal.L["Created by %s"]:format(author))

    local box = about.url
    assert(box.kind == "EditBox" and box:GetText() == projectURL, "URL officielle absente")
    box:SetFocus()
    assert(box:HasFocus() and box.highlighted[1] == 0 and box.highlighted[2] == #projectURL)
    box:HighlightText(1, 2)
    box:OnMouseUp("LeftButton")
    assert(box.highlighted[1] == 0 and box.highlighted[2] == #projectURL, "Le lien entier doit rester sélectionnable")
    box.text = projectURL .. "/edited"
    box:OnTextChanged(true)
    assert(box:GetText() == projectURL, "La saisie a modifié l’URL officielle")
    box:OnEnterPressed()
    assert(not box:HasFocus())
    box:SetFocus()
    box:OnEscapePressed()
    assert(not box:HasFocus())
    box:SetFocus()
    frame.optionsButton:OnClick()
    assert(not options:IsShown() and not box:HasFocus(), "Le champ URL garde le focus hors des options")
    frame.optionsButton:OnClick()
    assert(options:IsShown())
end

local function findCard(frame, id)
    for _, card in ipairs(frame.cards) do
        if card:IsShown() and card.instance.id == id then return card end
    end
end

local function checkQuestCounts(frame, locale)
    for _, card in ipairs(frame.cards) do
        if card:IsShown() then
            local questBottom = measure(card.quests, 2)
            local buttonBottom, buttonHeight = measure(card.open, 2)
            assert(questBottom >= buttonBottom + buttonHeight,
                ("Compteurs de quêtes sur les boutons (%s) : %s"):format(locale, card.title:GetText()))
        end
    end
end

local function search(frame, query)
    frame.searchInput:SetText(query)
    return assert(findCard(frame, "deadmines"), "Aucun résultat pour les Mortemines avec « " .. query .. " »")
end

local function newSave()
    return {
        options = {locale = "auto", discovery = true, minimap = false},
        discovered = {deadmines = {[639] = true}}, minimapAngle = 91, bindingInitialized = true,
    },
        {filters = {expansion = "wotlk", kind = "dungeon", difficulty = "n5"}, questStatusOverrides = {[373] = "complete"}}
end

local function positiveInteger(value)
    return type(value) == "number" and value > 0 and value % 1 == 0
end

local function unique(set, value, context)
    assert(value ~= nil and not set[value], ("%s · identifiant répété ou absent %s"):format(context, tostring(value)))
    set[value] = true
end

local function checkPoint(point, context)
    if not point then return end
    assert(positiveInteger(point.areaID) or (positiveInteger(point.continent) and positiveInteger(point.zone)),
        context .. " · référence de carte absente")
    assert(type(point.x) == "number" and point.x >= 0 and point.x <= 1
        and type(point.y) == "number" and point.y >= 0 and point.y <= 1, context .. " · coordonnées invalides")
    assert(point.floor == nil or point.floor == 0 or positiveInteger(point.floor), context .. " · étage invalide")
    checkPoint(point.fallback, context)
end

local function checkDifficulties(record, supported, context)
    local seen = {}
    for _, difficulty in ipairs(record.difficulties or {}) do
        assert(supported[difficulty], context .. " · difficulté incompatible " .. difficulty)
        unique(seen, difficulty, context)
    end
end

local function checkLoot(loot, supported, context)
    for _, item in ipairs(loot or {}) do
        assert(positiveInteger(item.id) and type(item.name) == "string" and item.name ~= "", context .. " · objet incomplet")
        assert(type(item.difficulties) == "table" and #item.difficulties > 0, context .. " · butin sans difficulté")
        checkDifficulties(item, supported, context)
        for _, role in ipairs(item.roles or {}) do
            assert(role == "tank" or role == "heal" or role == "dps", context .. " · rôle invalide " .. role)
        end
    end
end

local function checkCatalogue(journal)
    local ids, mapIDs, contexts = {}, {}, 0
    for _, instance in ipairs(journal.Instances) do
        local context = instance.id
        unique(ids, context, "Catalogue")
        assert(positiveInteger(instance.mapID), context .. " · ID de carte invalide")
        unique(mapIDs, instance.mapID, context)
        local allowed, supported = {}, {}
        for _, difficulty in ipairs(journal.Difficulties[instance.kind]) do
            allowed[difficulty] = true
        end
        checkDifficulties(instance, allowed, context)
        assert(#instance.difficulties > 0 and #instance.bosses > 0, context .. " · catalogue incomplet")
        for _, difficulty in ipairs(instance.difficulties) do
            assert(journal.DifficultyNames[difficulty], context .. " · libellé de difficulté absent")
            supported[difficulty] = true
            contexts = contexts + 1
        end
        assert(instance.entrance, context .. " · entrée non renseignée")
        checkPoint(instance.entrance, context)
        for _, entrance in ipairs(instance.entrances or {}) do
            checkPoint(entrance, context)
        end
        checkLoot(instance.loot, supported, context)

        local bossIDs = {}
        for _, boss in ipairs(instance.bosses) do
            local bossContext = context .. " · " .. boss.name
            assert(positiveInteger(boss.npcIDs[1]), bossContext .. " · ID de PNJ absent")
            unique(bossIDs, boss.npcIDs[1], bossContext)
            for _, npcID in ipairs(boss.npcIDs) do
                assert(positiveInteger(npcID), bossContext .. " · ID de PNJ invalide")
            end
            checkDifficulties(boss, supported, bossContext)
            for _, spell in ipairs(boss.spells or {}) do
                assert(positiveInteger(spell.id), bossContext .. " · ID de sort invalide")
                checkDifficulties(spell, supported, bossContext)
            end
            checkLoot(boss.loot, supported, bossContext)
        end

        local questIDs = {}
        for _, quest in ipairs(instance.quests) do
            assert(positiveInteger(quest.id), context .. " · ID de quête invalide")
            unique(questIDs, quest.id, context)
            checkPoint(quest.map, context)
            checkDifficulties(quest, supported, context)
        end
    end
    assert(#journal.Instances == 74 and contexts == 121, "Couverture du catalogue différente de 74 instances et 121 difficultés")
end

local function visibleRows(scroll, kind)
    local count = 0
    for _, row in ipairs(scroll.pool[kind] or {}) do
        if row:IsShown() then
            count = count + 1
        end
    end
    return count
end

local function countDifficulty(journal, records, difficulty, faction)
    local count = 0
    for _, record in ipairs(records or {}) do
        if journal:MatchesDifficulty(record, difficulty) and (not faction or not record.faction or record.faction == faction) then
            count = count + 1
        end
    end
    return count
end

local function checkInstanceTabs(client, journal, view, instance, difficulty)
    local context = ("%s · %s · %s"):format(journal:GetLocale(), instance.id, difficulty)
    assert(view.instance == instance and view.difficulty == difficulty, context .. " · mauvaise instance ouverte")

    view.tabButtons.boss:OnClick()
    local boss = view.boss
    assert(boss and journal:MatchesDifficulty(boss, difficulty), context .. " · boss sélectionné absent")
    local overview = view.detail.pool.bossOverview[1]
    assert(overview:IsShown() and overview.label:GetText() == journal:GetBossName(boss), context .. " · aperçu du boss")
    assert(visibleRows(view.list, "list") == countDifficulty(journal, instance.bosses, difficulty),
        context .. " · liste des boss")
    assert(visibleRows(view.detail, "link") == countDifficulty(journal, boss.spells, difficulty),
        context .. " · liste des sorts")
    if instance.mapID == 533 and boss.npcIDs[1] == 15956 then
        local expectedID = difficulty == "n25" and 56090 or 28783
        local impale
        for _, row in ipairs(view.detail.pool.link) do
            if row:IsShown() then
                if row.id == expectedID then impale = row end
                assert(row.id ~= (difficulty == "n25" and 28783 or 56090), context .. " · variante d’Empaler incorrecte")
            end
        end
        assert(impale, context .. " · variante d’Empaler absente")
        client.GameTooltip.spellID = nil
        impale:OnEnter()
        assert(client.GameTooltip.spellID == expectedID, context .. " · sort d’Empaler dans l’infobulle")
        impale:OnLeave()
        client.shiftKey, client.lastChatLink = true, nil
        impale:OnClick()
        client.shiftKey = false
        assert(client.lastChatLink == client.GetSpellLink(expectedID), context .. " · lien d’Empaler dans le canal")
    end

    view.tabButtons.loot:OnClick()
    assert(view.filterBar:IsShown(), context .. " · filtres de butin")
    local wholeInstance, firstBoss = unpack(view.list.pool.list, 1, 2)
    firstBoss:OnClick()
    assert(view.lootBoss == firstBoss.value, context .. " · boss choisi pour le butin")
    local faction = "Alliance" -- The simulated character defined above.
    assert(visibleRows(view.detail, "link") == countDifficulty(journal, view.lootBoss.loot, difficulty, faction),
        context .. " · liste des objets")
    wholeInstance:OnClick()
    local allLoot = countDifficulty(journal, instance.loot, difficulty, faction)
    for _, encounter in ipairs(instance.bosses) do
        if journal:MatchesDifficulty(encounter, difficulty) then
            allLoot = allLoot + countDifficulty(journal, encounter.loot, difficulty, faction)
        end
    end
    assert(view.lootAll and visibleRows(view.detail, "link") == allLoot, context .. " · butin de toute l’instance")

    view.tabButtons.quests:OnClick()
    local quests = journal:GetQuests(instance, difficulty)
    assert(visibleRows(view.list, "quest") == #quests, context .. " · liste des quêtes")
    if quests[1] then
        view.list.pool.quest[1]:OnClick()
        local summary = view.detail.pool.questSummary[1]
        assert(view.questID == quests[1].id and summary:IsShown(), context .. " · quête sélectionnée")
        assert(summary.label:GetText() == journal:GetQuestName(quests[1]), context .. " · titre de la quête")
    else
        assert(view.detail.pool.text[1].label:GetText() == journal.L["No quests are listed for your faction and this difficulty."],
            context .. " · liste des quêtes vide")
    end
    if instance.mapID == 36 then
        assert(view:OpenQuest(373), context .. " · quête de l’objet 2874")
        local turnIn
        for _, row in ipairs(view.detail.pool.section) do
            if row:IsShown() and row.label:GetText() == journal.L["Quest turn-in"] then turnIn = row end
        end
        assert(turnIn, context .. " · section de remise")
        local pin = journal.QuestReference[373].ends[1].map
        local foundPin
        for _, row in ipairs(view.detail.pool.map) do
            if row:IsShown() and row.button.location == pin then
                assert(row.description:GetText():find(journal.L["Reference: %s"]:format("57.7, 47.9"), 1, true))
                assert(not row.button.approximate)
                foundPin = true
            end
        end
        assert(foundPin, context .. " · position de remise qualifiée")
    end

    view.tabButtons.map:OnClick()
    local entrances = instance.entrances and #instance.entrances > 1 and instance.entrances or {instance.entrance}
    assert(visibleRows(view.detail, "entrance") == #entrances, context .. " · entrées")
    for index, entrance in ipairs(entrances) do
        local row = view.detail.pool.entrance[index]
        assert(row.button.location == entrance and row.zoom.location == entrance, context .. " · cible de la carte")
        assert(row.preview.mapCanvas:IsShown(), context .. " · aperçu de la carte")
    end
end

local function checkAllInstances(client, journal, choose)
    local frame = journal.mainFrame
    frame.optionsButton:OnClick()
    frame.searchInput:SetText("")
    journal:SetOption("discovery", false)

    local checked = 0
    for _, instance in ipairs(journal.Instances) do
        if frame.filters.expansion ~= instance.expansion then
            choose(frame.expansionMenu, instance.expansion)
        end
        if frame.filters.kind ~= instance.kind then
            choose(frame.kindMenu, instance.kind)
        end
        for _, difficulty in ipairs(instance.difficulties) do
            if frame.filters.difficulty ~= difficulty then
                choose(frame.difficultyMenu, difficulty)
            end
            local card = assert(findCard(frame, instance.id), ("%s · %s absent en %s"):format(
                journal:GetLocale(), instance.id, difficulty))
            assert(card.title:GetText() == journal:GetInstanceName(instance))
            card.open:OnClick()
            checkInstanceTabs(client, journal, frame.tabs, instance, difficulty)
            frame.back:OnClick()
            assert(frame.grid:IsShown() and not frame.detail:IsShown())
            checked = checked + 1
        end
    end
    return checked
end

local function checkLootTransitions()
    local client = boot("enUS", newSave())
    local journal = client.DungeonCodex
    journal:SetOption("discovery", false)
    runSlash(client, "/dc")
    search(journal.mainFrame, "The Deadmines").open:OnClick()
    local view = journal.mainFrame.tabs
    local deadmines = journal:GetInstanceByMapID(36)
    local forge = journal:GetInstanceByMapID(632)
    local cached, queries = false, 0
    client.GetItemInfo = function(id)
        if id ~= 5191 then return end
        queries = queries + 1
        if cached then
            return "Cached Cruel Barb", "|Hitem:5191|h[Cruel Barb]|h", 3, 24, 19, "Weapon", "One-Handed Sword",
                1, "INVTYPE_WEAPON", "NativeWeaponIcon"
        end
    end
    client.UnitClass = function() return "Druid", "DRUID" end
    client.EasyMenu = function(entries) client.lootMenu = entries end

    local function filter(button, text)
        button:OnClick()
        for _, entry in ipairs(client.lootMenu) do
            if entry.text == text then entry.func(); return end
        end
        error("Missing loot filter " .. text)
    end
    local function item(id)
        for _, row in ipairs(view.detail.pool.link or {}) do
            if row:IsShown() and row.id == id then return row end
        end
    end
    local function boss(npcID)
        for _, row in ipairs(view.list.pool.list) do
            if row:IsShown() and row.value and row.value.npcIDs[1] == npcID then row:OnClick(); return end
        end
        error("Missing loot boss " .. npcID)
    end

    view:Render(deadmines, "n5")
    view.tabButtons.loot:OnClick()
    queries = 0
    boss(639)
    assert(view.pendingItems[5191] and queries == 1, "One native item lookup at cold cache")
    local sword = assert(item(5191))
    assert(sword.label:GetText() == "Cruel Barb" and sword.level:GetText() == "Item level 24")
    assert(not item(5197), "Loot leaked from another encounter")
    sword:OnEnter()
    assert(client.GameTooltip.itemLink == "item:5191")
    sword:OnLeave()

    filter(view.roleButton, "DPS")
    assert(item(5191))
    filter(view.slotButton, "Melee weapon")
    assert(item(5191))
    filter(view.slotButton, "Head")
    assert(not item(5191))
    filter(view.slotButton, "All slots")
    filter(view.qualityButton, "Rare")
    assert(item(5191))
    filter(view.qualityButton, "All qualities")
    filter(view.armorButton, "Cloth")
    assert(not item(5191))
    filter(view.armorButton, "All types")
    view.classButton:OnClick()
    assert(not item(5191), "Druids cannot use swords")
    client.UnitClass = function() return "Rogue", "ROGUE" end
    view:Render(deadmines, "n5")
    assert(item(5191))
    view.classButton:OnClick()
    filter(view.roleButton, "All roles")

    view.lootSearch:SetText("cruel barb")
    view:OnUpdate(0.13)
    assert(item(5191) and not item(5197))
    cached = true
    view:OnUpdate(1)
    sword = assert(item(5191))
    assert(sword.label:GetText() == "Cached Cruel Barb" and sword.icon:GetTexture() == "NativeWeaponIcon")
    assert(not view.pendingItems[5191])
    client.shiftKey = true
    sword:OnClick()
    assert(client.lastChatLink == "|Hitem:5191|h[Cruel Barb]|h")
    client.shiftKey = false
    view.lootSearch:SetText("")
    view.list.pool.list[1]:OnClick()
    assert(view.lootAll and item(5191) and item(5197) and not view.searchDelay)

    view:Render(forge, "h5")
    assert(view.lootBoss and not item(5191) and not item(5197))
    view.list.pool.list[1]:OnClick()
    assert(item(50379) and not item(50380))
    client.UnitFactionGroup = function() return "Horde" end
    view:Render(forge, "h5")
    assert(not item(50379) and item(50380))
    view:Render(forge, "n5")
    assert(view.lootAll and not item(50379) and not item(50380))
end

local function checkSavedTrackerOverride()
    local account = {options = {minimap = false, tracker = true}}
    local character = {questStatusOverrides = {[373] = "locked"}}
    local client, _, fire = boot("enUS", account, character)
    local journal = client.DungeonCodex
    client.IsInInstance = function() return true, "party" end
    client.GetInstanceInfo = function() return "The Deadmines", "party", 1, "Normal", 5, 0, false, 36 end
    fire("PLAYER_ENTERING_WORLD")

    local tracker = client.DungeonCodexTracker
    assert(tracker:IsShown(), "Traqueur absent dans les Mortemines")
    local questName = journal:GetQuestName(373)
    for _, row in ipairs(tracker.rows) do
        if row:IsShown() and row.label:GetText() == questName then
            assert(row.status:GetText() == "Locked", ("Traqueur · %s · état %s"):format(questName, row.status:GetText()))
            return
        end
    end
    error("Traqueur · quête 373 absente")
end

checkBrandingFiles()
checkSavedTrackerOverride()
checkLootTransitions()
local account, character = newSave()
local client, choose = boot("frFR", account, character)
local journal = client.DungeonCodex
checkCatalogue(journal)
assert(journal:GetLocale() == "frFR" and journal:GetLocaleSetting() == "auto")
assert(journal:GetBindingKey() == "CTRL-K" and account.bindingInitialized)
assert(client.bindingWrites == 0 and client.bindingSaves == 0)
runSlash(client, "/jd", "options")
assert(journal.mainFrame.options.languageMenu:GetText() == "Langue du jeu")
choose(journal.mainFrame.options.languageMenu, "auto")
assert(client.reloads == 0)
choose(journal.mainFrame.options.languageMenu, "ruRU")
assert(client.reloads == 1 and journal:GetLocale() == "frFR")
assert(account.options.locale == "ruRU")

client, choose = boot("frFR", account, character)
journal = client.DungeonCodex
assert(journal:GetLocale() == "ruRU" and journal.DB == account and journal.CharDB == character)
assert(journal:GetBindingKey() == "CTRL-K" and client.bindingWrites == 0 and client.bindingSaves == 0)
assert(account.discovered.deadmines[639] and account.minimapAngle == 91 and account.options.discovery and not account.options.minimap)
assert(character.questStatusOverrides[373] == "complete" and character.filters.expansion == "wotlk"
    and character.filters.kind == "dungeon" and character.filters.difficulty == "n5")
runSlash(client, "/journaldedonjon")
local frame = journal.mainFrame
assert(journal.Theme.Tooltip() ~= client.GameTooltip, "Infobulle localisée absente")
checkBrandMinimap(client, journal, frame)
assert(search(frame, "МЁРТВЫЕ КОПИ").title:GetText() == "Мертвые копи")
assert(search(frame, "НЕОТПРАВЛЕННОЕ ПИСЬМО").searchResult.quest.id == 373)
assert(search(frame, "THE DEADMINES").instance.mapID == 36)
journal:ShowOptions()
choose(frame.options.languageMenu, "ruRU")
assert(client.reloads == 0)
choose(frame.options.languageMenu, "auto")
assert(client.reloads == 1 and account.options.locale == "auto")
client = boot("frFR", account, character)
assert(client.DungeonCodex:GetLocale() == "frFR" and client.DungeonCodex.CharDB.questStatusOverrides[373] == "complete")
runSlash(client, "/dc")
assert(client.DungeonCodex.mainFrame:IsShown())
runSlash(client, "/dungeoncodex")
assert(not client.DungeonCodex.mainFrame:IsShown())

local checks = {
    {"enUS", "The Deadmines", "The Deadmines"},
    {"esES", "Minas de la Muerte", "Minas de la Muerte"},
    {"deDE", "Todesminen", "Todesminen"},
    {"ruRU", "МЁРТВЫЕ КОПИ", "Мертвые копи"},
    {"frFR", "Mortemines", "Les Mortemines"},
    {"ptBR", "The Deadmines"}, -- Le libellé de carte peut provenir du repli en anglais.
    {"zhCN", "死亡矿井", "死亡矿井", "未寄出的信"},
    {"zhTW", "死亡礦坑", "死亡礦坑", "未寄出的信"},
    {"koKR", "죽음의　폐광", "죽음의 폐광"},
}
local contexts = 0
for _, check in ipairs(checks) do
    local locale, query, title, quest = unpack(check)
    client, choose = boot(locale, newSave())
    journal = client.DungeonCodex
    assert(journal:GetLocale() == locale and journal:GetLocaleSetting() == "auto")
    runSlash(client, "/dc")
    frame = journal.mainFrame
    checkBrandHeader(journal, frame)
    checkBrandMinimap(client, journal, frame)
    checkQuestCounts(frame, locale)
    local card = search(frame, query)
    local openIcon = assert(findTexture(card.open, assetRoot .. brandingFiles.icon64.name), "Icône du bouton Consulter absente")
    checkBrandTexture(openIcon, brandingFiles.icon64, 14)
    assert(card.title:GetText():find(title or journal:GetInstanceName(card.instance), 1, true), card.title:GetText())
    if quest then assert(search(frame, quest).searchResult.quest.id == 373) end
    frame.searchInput:SetText("e")
    checkQuestCounts(frame, locale)
    journal:ShowOptions()
    local options = frame.options
    assert(frame:GetWidth() * frame.scale <= 800 and frame:GetHeight() * frame.scale <= 600)
    assert(#options.languageChoices == 10 and options.languageMenu:GetText() == journal.L["Use game language"])
    checkOptions(options, locale)
    checkBrandAbout(client, journal, frame)
    local checked = checkAllInstances(client, journal, choose)
    assert(checked == 121, ("Couverture inattendue des difficultés en %s · %d"):format(locale, checked))
    contexts = contexts + checked
end

print("9 langues : sélection, rechargement, sauvegardes, recherche et géométrie des options.")
print("Identité visuelle vérifiée dans les neuf langues : en-tête, cartes, minicarte, infobulle et panneau À propos.")
print(("Catalogue de 74 instances testé sur %d parcours instance/difficulté/langue et %d affichages d’onglets."):format(
    contexts, contexts * 4))
