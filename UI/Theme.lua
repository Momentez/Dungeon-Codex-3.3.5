local Theme = {}
JournalDeDonjon.Theme = Theme

local colors = {
    window = { 0.075, 0.063, 0.053, 1 },
    panel = { 0.104, 0.089, 0.075, 1 },
    inset = { 0.066, 0.057, 0.049, 1 },
    raised = { 0.148, 0.122, 0.096, 1 },
    border = { 0.365, 0.283, 0.196, 1 },
    divider = { 0.300, 0.237, 0.164, 1 },
    gold = { 1.000, 0.808, 0.470, 1 },
    text = { 0.952, 0.912, 0.842, 1 },
    muted = { 0.746, 0.705, 0.637, 1 },
    selected = { 0.252, 0.184, 0.108, 1 },
    hover = { 0.940, 0.772, 0.478, 0.13 },
    status = {
        available = { 1.000, 0.808, 0.470, 1 },
        active = { 0.584, 0.802, 0.961, 1 },
        complete = { 0.592, 0.859, 0.674, 1 },
        unknown = { 0.746, 0.705, 0.637, 1 },
    },
}
Theme.colors = colors

local WHITE = "Interface\\Buttons\\WHITE8X8"
local surfaceBackdrop = { bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 }

function Theme.ApplySurface(frame, fill, border)
    frame:SetBackdrop(surfaceBackdrop)
    frame:SetBackdropColor(unpack(fill or colors.panel))
    frame:SetBackdropBorderColor(unpack(border or colors.border))
end

function Theme.Rule(parent)
    local rule = parent:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetTexture(unpack(colors.divider))
    return rule
end

function Theme.SetButtonSelected(button, selected)
    local emphasized = selected or button.jdPrimary
    button:SetBackdropColor(unpack(emphasized and colors.selected or colors.raised))
    button:SetBackdropBorderColor(unpack(emphasized and colors.gold or colors.border))
    button:GetFontString():SetTextColor(unpack(emphasized and colors.gold or colors.text))
end

function Theme.Button(parent, label, width, height, style)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(width)
    button:SetHeight(height)
    Theme.ApplySurface(button, colors.raised)

    local title = button:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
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
    Theme.SetButtonSelected(button, false)
    return button
end
