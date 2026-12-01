-- Depuis la racine du dépôt : lua5.1 tools/locales/smoke_locale.lua
-- Charge le TOC à chaque démarrage simulé. Le calcul des glyphes est approximatif.
assert(_VERSION == "Lua 5.1", "Exécuter ce test avec Lua 5.1")

local addonName = "DungeonCodex"
local function noop() end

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

function objects:GetText() return self.text end
function objects:SetText(text)
    local previous = self.text
    self.text = text
    if self.fontString then self.fontString:SetText(text) end
    if self.kind == "EditBox" and previous ~= text and self.OnTextChanged then self:OnTextChanged() end
end

function objects:SetFont(path, size, flags) self.font = {path, size, flags}; return true end
function objects:GetFont() return unpack(self.font or {"native.ttf", 12, ""}) end
function objects:SetFontObject(font) if font then self.font = {font:GetFont()} end end
function objects:SetFontString(fontString) self.fontString = fontString end
function objects:GetFontString() return self.fontString end
function objects:SetScale(scale) self.scale = scale end
function objects:SetFrameLevel(level) self.frameLevel = level end
function objects:GetFrameLevel() return self.frameLevel or 1 end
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
    AddLine ClearFocus Disable Enable EnableKeyboard EnableMouse EnableMouseWheel
    RegisterForClicks RegisterForDrag SetAutoFocus SetBackdrop SetBackdropBorderColor
    SetBackdropColor SetChecked SetClampedToScreen SetFrameStrata SetHighlightTexture
    SetJustifyH SetJustifyV SetMovable SetNormalTexture SetPushedTexture SetDisabledTexture
    SetScrollChild SetTexCoord SetTextColor SetTextInsets SetTexture SetThumbTexture
    SetVertexColor SetVerticalScroll UpdateScrollChildRect
]]):gmatch("%S+") do
    objects[method] = noop
end
function objects:IsOwned() return false end

local function boot(clientLocale, account, character)
    local env = setmetatable({
        JournalDeDonjonDB = account, JournalDeDonjonCharDB = character,
        UISpecialFrames = {}, SlashCmdList = {}, DEFAULT_CHAT_FRAME = {AddMessage = noop},
        COMBATLOG_OBJECT_AFFILIATION_MINE = 1, COMBATLOG_OBJECT_AFFILIATION_PARTY = 2,
        COMBATLOG_OBJECT_AFFILIATION_RAID = 4, bit = {bor = function() return 7 end},
        GetLocale = function() return clientLocale end,
        UnitFactionGroup = function() return "Alliance" end,
        UnitLevel = function() return 80 end,
        GetNumQuestLogEntries = function() return 0, 0 end,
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
        function widget:CreateTexture(name) return create("Texture", name, self) end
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
        if line:match("%.lua%s*$") then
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
    return env, choose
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

local account, character = newSave()
local client, choose = boot("frFR", account, character)
local journal = client.DungeonCodex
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
for _, check in ipairs(checks) do
    local locale, query, title, quest = unpack(check)
    client = boot(locale, newSave())
    journal = client.DungeonCodex
    assert(journal:GetLocale() == locale and journal:GetLocaleSetting() == "auto")
    runSlash(client, "/dc")
    frame = journal.mainFrame
    checkQuestCounts(frame, locale)
    local card = search(frame, query)
    assert(card.title:GetText():find(title or journal:GetInstanceName(card.instance), 1, true), card.title:GetText())
    if quest then assert(search(frame, quest).searchResult.quest.id == 373) end
    frame.searchInput:SetText("e")
    checkQuestCounts(frame, locale)
    journal:ShowOptions()
    local options = frame.options
    assert(frame:GetWidth() * frame.scale <= 800 and frame:GetHeight() * frame.scale <= 600)
    assert(#options.languageChoices == 10 and options.languageMenu:GetText() == journal.L["Use game language"])
    checkOptions(options, locale)
end

print("9 langues : sélection, rechargement, sauvegardes, recherche et géométrie des options.")
