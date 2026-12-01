local addonName = (...) or "DungeonCodex"
local JD = DungeonCodex
local Theme = {}
JD.Theme = Theme

local function color(r, g, b, a)
    return { r / 255, g / 255, b / 255, a or 1 }
end

local colors = {
    window = color(8, 15, 27),
    panel = color(16, 28, 44),
    inset = color(10, 19, 32),
    raised = color(22, 40, 62),
    border = color(128, 96, 46),
    divider = color(153, 113, 51),
    gold = color(245, 207, 117),
    brightGold = color(255, 224, 142),
    metal = color(212, 175, 55),
    text = color(234, 230, 220),
    muted = color(165, 175, 189),
    selected = color(83, 55, 24),
    hover = color(245, 207, 117, 0.13),
    danger = color(98, 31, 25),
    status = {
        available = color(245, 207, 117),
        active = color(114, 195, 249),
        ready = color(255, 224, 142),
        complete = color(139, 223, 152),
        locked = color(157, 168, 186),
        unknown = color(165, 175, 189),
    },
}
Theme.colors = colors

local ASSETS = "Interface\\AddOns\\" .. addonName .. "\\Assets\\"
Theme.Branding = {
    icon64 = ASSETS .. "Branding\\DungeonCodex_Icon_64.tga",
    icon128 = ASSETS .. "Branding\\DungeonCodex_Icon_128.tga",
    logo = ASSETS .. "Branding\\DungeonCodex_Logo_512.tga",
}
local FONT_ROOT = ASSETS .. "Fonts\\"
local fallbackFaces = { ruRU = "JournalSans", zhCN = "JournalSans", zhTW = "JournalSansTC", koKR = "JournalSans" }
local fontObjects = {}

function Theme.FontObject(template, forceUnicode)
    local native = _G[template]
    local fallback = forceUnicode and "JournalSans" or (not JD:UsesClientLocale() and fallbackFaces[JD:GetLocale()])
    if not fallback or not native or not native.GetFont or not CreateFont then return native end
    local key = fallback .. template
    if not fontObjects[key] then
        local _, size, flags = native:GetFont()
        local font = CreateFont("DungeonCodex" .. key)
        font:SetFontObject(native)
        fontObjects[key] = font:SetFont(FONT_ROOT .. fallback .. ".ttf", size or 12, flags) and font or native
    end
    return fontObjects[key]
end

function Theme.FontString(parent, layer, template)
    local label = parent:CreateFontString(nil, layer, template)
    local font = Theme.FontObject(template)
    if font and font ~= _G[template] then label:SetFontObject(font) end
    return label
end

function Theme.Tooltip()
    if not fallbackFaces[JD:GetLocale()] or JD:UsesClientLocale() or not CreateFont then return GameTooltip end
    if not Theme.localizedTooltip then
        Theme.localizedTooltip = CreateFrame("GameTooltip", "DungeonCodexLocalizedTooltip", UIParent, "GameTooltipTemplate")
    end
    return Theme.localizedTooltip
end

function Theme.ShowTooltip(tooltip)
    if tooltip == Theme.localizedTooltip then
        local prefix = tooltip:GetName()
        for index = 1, tooltip:NumLines() do
            local label = _G[prefix .. "TextLeft" .. index]
            local font = Theme.FontObject(index == 1 and "GameTooltipHeaderText" or "GameTooltipText")
            if label and font then label:SetFont(font:GetFont()) end
        end
    end
    tooltip:Show()
end

local WHITE = "Interface\\Buttons\\WHITE8X8"
local surfaceBackdrop = { bgFile = ASSETS .. "Panneau.tga", edgeFile = WHITE, edgeSize = 1 }
local bannerBackdrop = { bgFile = ASSETS .. "Banniere.tga", edgeFile = WHITE, edgeSize = 1 }
local buttonBackdrop = { bgFile = ASSETS .. "Bouton.tga", edgeFile = WHITE, edgeSize = 1 }
local white = { 1, 1, 1, 1 }

local cornerAnchors = {
    { "TOPLEFT", 0, 1, 0, 1 },
    { "TOPRIGHT", 1, 0, 0, 1 },
    { "BOTTOMLEFT", 0, 1, 1, 0 },
    { "BOTTOMRIGHT", 1, 0, 1, 0 },
}

function Theme.ApplySurface(frame, fill, border, style)
    local backdrop = style == "banner" and bannerBackdrop or style == "button" and buttonBackdrop or surfaceBackdrop
    frame:SetBackdrop(backdrop)
    frame:SetBackdropColor(unpack(style == "banner" and white or fill or colors.panel))
    frame:SetBackdropBorderColor(unpack(border or colors.border))

    local cornerSize = style == "ornate" and 27 or style == "icon" and 14
    if cornerSize then
        local corners = frame.jdCorners or {}
        frame.jdCorners = corners
        for index, anchor in ipairs(cornerAnchors) do
            local corner = corners[index]
            if not corner then
                corner = frame:CreateTexture(nil, "OVERLAY")
                corner:SetTexture(ASSETS .. "Angle.tga")
                corner:SetPoint(anchor[1], frame, anchor[1])
                corner:SetTexCoord(anchor[2], anchor[3], anchor[4], anchor[5])
                corners[index] = corner
            end
            corner:SetWidth(cornerSize)
            corner:SetHeight(cornerSize)
            corner:Show()
        end
    elseif frame.jdCorners then
        for _, corner in ipairs(frame.jdCorners) do
            corner:Hide()
        end
    end

    if style == "banner" then
        if not frame.jdBannerMark then
            local mark = frame:CreateTexture(nil, "ARTWORK")
            mark:SetTexture(ASSETS .. "Rose.tga")
            mark:SetPoint("CENTER", frame, "CENTER", 24, 0)
            frame.jdBannerMark = mark
        end
        local height = frame:GetHeight() or 0
        local size = height > 0 and math.max(1, math.min(58, height - 2)) or 36
        frame.jdBannerMark:SetWidth(size)
        frame.jdBannerMark:SetHeight(size)
        frame.jdBannerMark:Show()
    elseif frame.jdBannerMark then
        frame.jdBannerMark:Hide()
    end
end

function Theme.Rule(parent, ornate)
    local rule = parent:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetTexture(unpack(colors.divider))
    if ornate then
        local diamond = parent:CreateTexture(nil, "OVERLAY")
        diamond:SetTexture(ASSETS .. "Losange.tga")
        diamond:SetWidth(12)
        diamond:SetHeight(12)
        diamond:SetPoint("CENTER", rule, "CENTER")
    end
    return rule
end

local glyphTokens = {
    "expansion", "type", "difficulty", "search", "gear", "pin", "close", "quest",
    "objective", "reward", "entrance", "map", "available", "active", "ready", "complete",
    "locked", "unknown", "plus", "minus", "arrow", "up", "shield",
}
local glyphs = {}
for index, token in ipairs(glyphTokens) do
    glyphs[token] = index - 1
end
glyphs.options = glyphs.gear

function Theme.SetIcon(texture, token)
    local index = glyphs[token]
    if index then
        local x, y = index % 8 * 32, math.floor(index / 8) * 32
        texture:SetTexture(ASSETS .. "Symboles.tga")
        texture:SetTexCoord((x + 0.5) / 256, (x + 31.5) / 256, (y + 0.5) / 128, (y + 31.5) / 128)
    elseif token == Theme.Branding.icon64 or token == Theme.Branding.icon128 then
        texture:SetTexture(token)
        texture:SetTexCoord(0, 1, 0, 1)
    else
        local path = token
        if path and not path:find("\\", 1, true) then
            path = "Interface\\Icons\\" .. path
        end
        texture:SetTexture(path)
        texture:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    end
end

function Theme.Icon(parent, token, size)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetWidth(size)
    icon:SetHeight(size)
    Theme.SetIcon(icon, token)
    return icon
end

function Theme.SetButtonSelected(button, selected)
    local emphasized = selected or button.jdPrimary
    local fill = button.jdDanger and colors.danger or selected and colors.selected or colors.raised
    button:SetBackdropColor(unpack(fill))
    button:SetBackdropBorderColor(unpack(emphasized and colors.metal or colors.border))
    button:GetFontString():SetTextColor(unpack(emphasized and colors.gold or colors.text))
end

function Theme.Button(parent, label, width, height, style)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(width)
    button:SetHeight(height)
    Theme.ApplySurface(button, colors.raised, colors.border, "button")

    local title = Theme.FontString(button, "ARTWORK", "GameFontHighlight")
    title:SetPoint("TOPLEFT", button, "TOPLEFT", 5, 0)
    title:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -5, 0)
    title:SetJustifyH("CENTER")
    title:SetJustifyV("MIDDLE")
    button:SetFontString(title)
    button:SetText(label)

    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetTexture(unpack(colors.hover))
    button.jdPrimary = style == "primary"
    button.jdDanger = style == "danger"
    Theme.SetButtonSelected(button, false)
    return button
end

local function dim(texture)
    if texture and texture.SetVertexColor then
        texture:SetVertexColor(0.52, 0.57, 0.65)
    end
end

function Theme.SkinDropdown(menu)
    Theme.ApplySurface(menu, colors.raised, colors.border, "button")
    local name = menu:GetName()
    if not name then
        return
    end
    for _, suffix in ipairs({ "Left", "Middle", "Right" }) do
        local texture = _G[name .. suffix]
        if texture then
            texture:Hide()
        end
    end
    for _, suffix in ipairs({ "NormalTexture", "PushedTexture", "DisabledTexture" }) do
        local texture = _G[name .. "Button" .. suffix]
        if texture then
            texture:SetTexture(ASSETS .. "FlecheBas.tga")
            if suffix == "DisabledTexture" then
                dim(texture)
            end
        end
    end
    local button = _G[name .. "Button"]
    if button and button.HookScript then
        button:HookScript("OnEnter", function()
            menu:SetBackdropBorderColor(unpack(colors.metal))
        end)
        button:HookScript("OnLeave", function()
            menu:SetBackdropBorderColor(unpack(colors.border))
        end)
    end
end

local function skinScrollArrow(button, file)
    if not button or not button.SetNormalTexture then
        return
    end
    Theme.ApplySurface(button, colors.raised, colors.border, "button")
    button:SetNormalTexture(file)
    button:SetPushedTexture(file)
    button:SetDisabledTexture(file)
    if button.GetDisabledTexture then
        dim(button:GetDisabledTexture())
    end
end

function Theme.SkinScroll(scroll)
    local name = scroll:GetName()
    local bar = scroll.ScrollBar or (name and _G[name .. "ScrollBar"])
    if not bar then
        return
    end
    Theme.ApplySurface(bar, colors.inset, colors.border)
    if bar.SetThumbTexture then
        bar:SetThumbTexture(ASSETS .. "Curseur.tga")
        local thumb = bar:GetThumbTexture()
        if thumb then
            thumb:SetWidth(13)
            thumb:SetHeight(36)
        end
    end
    local scrollbarName = bar:GetName()
    if scrollbarName then
        skinScrollArrow(_G[scrollbarName .. "ScrollUpButton"], ASSETS .. "FlecheHaut.tga")
        skinScrollArrow(_G[scrollbarName .. "ScrollDownButton"], ASSETS .. "FlecheBas.tga")
    end
end
