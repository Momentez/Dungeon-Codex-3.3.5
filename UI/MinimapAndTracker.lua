local JD = JournalDeDonjon
local minimapButton
local tracker

local DEFAULT_ANGLE = 185
local TRACKER_WIDTH = 288
local TRACKER_MAX_CONTENT_HEIGHT = 234
local TRACKER_HEADER_HEIGHT = 46

local variantNames = {
    ["violet-prisoner"] = "Prisonniers du fort Pourpre",
    ["argent-challenge"] = "Adversaire de la Croisade d’argent",
    ["ring-of-law"] = "Cercle de la Loi",
    ["zul-gurub-madness"] = "Lisière de la Folie",
    ["karazhan-opera"] = "Spectacle de l’opéra",
    ["karazhan-basement"] = "Quartiers des serviteurs",
}

local function PositionMinimapButton(angle)
    local radians = math.rad(angle)
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER",
        math.cos(radians) * (Minimap:GetWidth() / 2 + 5),
        math.sin(radians) * (Minimap:GetHeight() / 2 + 5))
end

local function HideMinimapTooltip(self)
    if GameTooltip:IsOwned(self) then
        GameTooltip:Hide()
    end
end

local function DragMinimapButton()
    local x, y = GetCursorPosition()
    local centerX, centerY = Minimap:GetCenter()
    if not centerX or not centerY then
        return
    end
    local scale = Minimap:GetEffectiveScale()
    local offsetX, offsetY = x / scale - centerX, y / scale - centerY
    if offsetX ~= 0 or offsetY ~= 0 then
        local angle = math.deg(math.atan2(offsetY, offsetX)) % 360
        JD.DB.minimapAngle = angle
        PositionMinimapButton(angle)
    end
end

local function CreateMinimapButton()
    local button = CreateFrame("Button", "JournalDeDonjonMinimapButton", Minimap)
    button:SetWidth(32)
    button:SetHeight(32)
    button:SetFrameStrata("MEDIUM")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetWidth(18)
    icon:SetHeight(18)
    icon:SetPoint("CENTER", button, "CENTER", -2, 1)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Book_11")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetWidth(52)
    border:SetHeight(52)
    border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    button:SetScript("OnEnter", function(self)
        if self:GetScript("OnUpdate") then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Journal de Donjon")
        GameTooltip:AddLine("Clic gauche pour ouvrir le journal.", 1, 1, 1)
        GameTooltip:AddLine("Clic droit pour masquer le bouton.", 1, 1, 1)
        GameTooltip:AddLine("Glisser pour le déplacer autour de la minimap.", 1, 1, 1)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", HideMinimapTooltip)
    button:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then
            JD:SetOption("minimap", false)
        elseif not self:GetScript("OnUpdate") then
            JD:ToggleMainFrame()
        end
    end)
    button:SetScript("OnDragStart", function(self)
        HideMinimapTooltip(self)
        self:SetScript("OnUpdate", DragMinimapButton)
        DragMinimapButton()
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    button:SetScript("OnHide", function(self)
        self:SetScript("OnUpdate", nil)
        HideMinimapTooltip(self)
    end)

    return button
end

function JD:RefreshMinimap()
    if not minimapButton then
        return
    end
    if self.DB.options.minimap then
        PositionMinimapButton(tonumber(self.DB.minimapAngle) or DEFAULT_ANGLE)
        minimapButton:Show()
    else
        minimapButton:Hide()
    end
end

local function CollectRemainingBosses(instance, difficulty)
    local rows, groups, groupOrder = {}, {}, {}
    local total, remaining = 0, 0
    local limits = instance.variantLimits or JD.VariantLimits or {}
    for _, boss in ipairs(instance.bosses or {}) do
        if JD:MatchesDifficulty(boss, difficulty) then
            local defeated = JD:IsBossDefeated(instance, boss)
            local limit = limits[boss.variantGroup]
            if limit then
                local group = groups[boss.variantGroup]
                if not group then
                    group = { key = boss.variantGroup, limit = limit, defeated = 0, optional = boss.optional }
                    groups[boss.variantGroup] = group
                    groupOrder[#groupOrder + 1] = group
                end
                group.optional = group.optional and boss.optional
                if defeated then
                    group.defeated = group.defeated + 1
                end
            else
                if not boss.optional then
                    total = total + 1
                    if not defeated then
                        remaining = remaining + 1
                    end
                end
                if not defeated then
                    rows[#rows + 1] = {
                        name = JD:IsBossDiscovered(instance, boss) and boss.name or "??? – Non découvert",
                        status = boss.optional and "Facultatif" or nil,
                    }
                end
            end
        end
    end
    for _, group in ipairs(groupOrder) do
        local count = math.max(0, group.limit - group.defeated)
        if not group.optional then
            total, remaining = total + group.limit, remaining + count
        end
        if count > 0 then
            rows[#rows + 1] = {
                name = variantNames[group.key] or "Rencontre variable",
                status = group.optional and "Facultatif"
                    or ("%d/%d restant%s"):format(count, group.limit, count > 1 and "s" or ""),
            }
        end
    end
    return rows, remaining, total
end

local function CreateTracker()
    local panel = CreateFrame("Frame", "JournalDeDonjonTracker", UIParent)
    panel:SetWidth(TRACKER_WIDTH)
    panel:SetHeight(100)
    panel:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 18, -176)
    panel:SetClampedToScreen(true)
    panel:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    panel:SetBackdropColor(0.07, 0.08, 0.11, 0.92)
    panel:SetBackdropBorderColor(0.65, 0.51, 0.30, 0.95)

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    title:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -12, -9)
    title:SetJustifyH("LEFT")
    panel.title = title

    local difficulty = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    difficulty:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    difficulty:SetTextColor(0.76, 0.76, 0.76)
    panel.difficulty = difficulty

    local scroll = CreateFrame("ScrollFrame", "JournalDeDonjonTrackerScroll", panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -TRACKER_HEADER_HEIGHT)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -28, 8)
    scroll.scrollBarHideable = true
    local content = CreateFrame("Frame", nil, scroll)
    content:SetWidth(TRACKER_WIDTH - 40)
    content:SetHeight(1)
    scroll:SetScrollChild(content)
    panel.scroll = scroll
    panel.content = content
    panel.rows = {}
    panel:Hide()
    return panel
end

local function GetTrackerRow(index)
    local row = tracker.rows[index]
    if not row then
        row = CreateFrame("Frame", nil, tracker.content)
        local status = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        status:SetPoint("TOPRIGHT", row, "TOPRIGHT")
        status:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT")
        status:SetWidth(82)
        status:SetJustifyH("RIGHT")
        row.status = status

        local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("TOPLEFT", row, "TOPLEFT")
        label:SetJustifyH("LEFT")
        row.label = label
        tracker.rows[index] = row
    end
    return row
end

local function SetTrackerRows(entries)
    local offset = 0
    for index, entry in ipairs(entries) do
        local row = GetTrackerRow(index)
        local height = entry.heading and 21 or 27
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", tracker.content, "TOPLEFT", 0, -offset)
        row:SetPoint("TOPRIGHT", tracker.content, "TOPRIGHT", 0, -offset)
        row:SetHeight(height)
        row.label:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", entry.status and -89 or 0, 0)
        row.label:SetText(entry.name)
        if entry.heading then
            row.label:SetTextColor(1, 0.82, 0)
        else
            row.label:SetTextColor(1, 1, 1)
        end
        row.status:SetText(entry.status or "")
        if entry.complete then
            row.status:SetTextColor(0.40, 0.85, 0.50)
        else
            row.status:SetTextColor(0.81, 0.80, 0.78)
        end
        row:Show()
        offset = offset + height
    end
    for index = #entries + 1, #tracker.rows do
        tracker.rows[index]:Hide()
    end
    tracker.content:SetHeight(offset)
    tracker:SetHeight(TRACKER_HEADER_HEIGHT + math.min(offset, TRACKER_MAX_CONTENT_HEIGHT) + 8)
    tracker.scroll:UpdateScrollChildRect()
end

function JD:RefreshTracker()
    if not tracker then
        return
    end
    local instance, difficulty
    if self.DB.options.tracker then
        instance, difficulty = self:GetCurrentInstance()
    end
    if not instance then
        tracker.instance = nil
        tracker:Hide()
        return
    end

    local bossRows, remaining, total = CollectRemainingBosses(instance, difficulty)
    local rows = { { name = ("Boss restants (%d/%d)"):format(remaining, total), heading = true } }
    if #bossRows == 0 then
        rows[#rows + 1] = { name = "Aucun boss restant." }
    else
        for _, entry in ipairs(bossRows) do
            rows[#rows + 1] = entry
        end
    end

    local quests = self:GetQuests(instance, difficulty)
    local questHeading = { heading = true }
    rows[#rows + 1] = questHeading
    local completed = 0
    for _, quest in ipairs(quests) do
        local state = self:GetQuestStatus(quest.id)
        local complete = state == "complete"
        if complete then
            completed = completed + 1
        end
        rows[#rows + 1] = {
            name = quest.name or ("Quête %d"):format(quest.id),
            status = self:GetQuestProgress(quest.id) or self.QuestStatusNames[state],
            complete = complete,
        }
    end
    questHeading.name = ("Quêtes d’instance (%d/%d)"):format(completed, #quests)
    if #quests == 0 then
        rows[#rows + 1] = { name = "Aucune quête répertoriée." }
    end

    tracker.title:SetText(instance.name)
    tracker.difficulty:SetText(self.DifficultyNames[difficulty] or "")
    SetTrackerRows(rows)
    if tracker.instance ~= instance or tracker.lastDifficulty ~= difficulty then
        tracker.scroll:SetVerticalScroll(0)
    end
    tracker.instance, tracker.lastDifficulty = instance, difficulty
    tracker:Show()
end

function JD:CreateMinimapAndTracker()
    if minimapButton then
        return
    end
    minimapButton = CreateMinimapButton()
    tracker = CreateTracker()
    Minimap:HookScript("OnSizeChanged", function()
        JD:RefreshMinimap()
    end)
    self:RefreshMinimap()
    self:RefreshTracker()
end
