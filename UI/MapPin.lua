local JD = JournalDeDonjon
local pin
local mapEvents
local hiddenJournal

local function HidePinTooltip()
    local tooltip = WorldMapTooltip or GameTooltip
    if tooltip:IsOwned(pin) then
        tooltip:Hide()
    end
end

local function RefreshPin()
    local point = pin.point
    if not point or not WorldMapFrame:IsShown()
        or GetCurrentMapContinent() ~= point.continent
        or GetCurrentMapZone() ~= point.zone
        or GetCurrentMapDungeonLevel() ~= point.floor
        or (point.areaID and GetCurrentMapAreaID() ~= point.areaID + 1) then
        pin:Hide()
        return
    end

    pin:ClearAllPoints()
    pin:SetPoint("CENTER", WorldMapButton, "TOPLEFT",
        point.x * WorldMapButton:GetWidth(), -point.y * WorldMapButton:GetHeight())
    pin:SetFrameLevel(WorldMapButton:GetFrameLevel() + 20)
    pin:Show()
end

local function CreatePin()
    pin = CreateFrame("Frame", "JournalDeDonjonMapPin", WorldMapButton)
    pin:SetWidth(22)
    pin:SetHeight(22)
    pin:EnableMouse(true)
    pin:Hide()

    local icon = pin:CreateTexture(nil, "OVERLAY")
    icon:SetAllPoints()
    icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")

    pin:SetScript("OnEnter", function(self)
        local tooltip = WorldMapTooltip or GameTooltip
        tooltip:SetOwner(self, "ANCHOR_RIGHT")
        tooltip:SetText(self.point.label, 1, 0.82, 0)
        tooltip:AddLine(("%.1f, %.1f"):format(self.point.x * 100, self.point.y * 100), 1, 1, 1)
        tooltip:Show()
    end)
    pin:SetScript("OnLeave", HidePinTooltip)
    pin:SetScript("OnHide", HidePinTooltip)

    mapEvents = CreateFrame("Frame")
    mapEvents:RegisterEvent("WORLD_MAP_UPDATE")
    mapEvents:SetScript("OnEvent", RefreshPin)
    WorldMapButton:HookScript("OnSizeChanged", RefreshPin)
    WorldMapFrame:HookScript("OnHide", function()
        -- Le changement de taille de la carte ferme et rouvre le panneau dans le même appel.
        mapEvents:SetScript("OnUpdate", function(self)
            self:SetScript("OnUpdate", nil)
            if not WorldMapFrame:IsShown() then
                pin.point = nil
                pin:Hide()
                if hiddenJournal then
                    hiddenJournal:Show()
                    JD:RefreshMainFrame()
                    hiddenJournal = nil
                end
            else
                RefreshPin()
            end
        end)
    end)
end

local function IsCoordinate(value)
    return type(value) == "number" and value >= 0 and value <= 1
end

local function SelectMap(location)
    if not location or not IsCoordinate(location.x) or not IsCoordinate(location.y) then
        return nil, "Coordonnées indisponibles pour ce lieu."
    end
    local areaID = location.areaID
    local continent, zone = location.continent, location.zone
    if not areaID and not (continent and zone) then
        return nil, "La zone de ce lieu est inconnue."
    end

    if areaID then
        -- SetMapByID lit l’ID de WorldMapArea.dbc. GetCurrentMapAreaID renvoie cet ID augmenté de 1.
        SetMapByID(areaID)
        if GetCurrentMapAreaID() ~= areaID + 1 then
            return nil, "Cette zone est indisponible sur la carte du monde."
        end
        continent, zone = GetCurrentMapContinent(), GetCurrentMapZone()
    end

    if continent and continent > 0 and zone and zone > 0 then
        SetMapZoom(continent, zone)
        if areaID and GetCurrentMapAreaID() ~= areaID + 1 then
            -- Certains plans intérieurs partagent l’index de leur zone extérieure.
            SetMapByID(areaID)
        end
    elseif not areaID then
        return nil, "Cette zone ne figure pas sur la carte d’un continent."
    end

    if (areaID and GetCurrentMapAreaID() ~= areaID + 1)
        or (not areaID and (GetCurrentMapContinent() ~= continent or GetCurrentMapZone() ~= zone)) then
        return nil, "Cette zone est indisponible sur la carte du monde."
    end
    if location.floor then
        SetDungeonMapLevel(location.floor)
        if GetCurrentMapDungeonLevel() ~= location.floor then
            return nil, "Cet étage de la carte du monde est indisponible."
        end
    end
    return true
end

function JD:ShowMapPin(location, label)
    if not WorldMapFrame or not WorldMapButton then
        return nil, "La carte du monde est indisponible."
    end
    if not location then
        return nil, "Coordonnées indisponibles pour ce lieu."
    end

    ShowUIPanel(WorldMapFrame)
    if not WorldMapFrame:IsShown() then
        return nil, "La carte du monde n’a pas pu s’ouvrir."
    end

    local selected, failure = SelectMap(location)
    if not selected and location.fallback then
        location = location.fallback
        selected, failure = SelectMap(location)
    end
    if not selected then
        return nil, failure
    end

    if not pin then
        CreatePin()
    end
    pin.point = {
        areaID = location.areaID, continent = GetCurrentMapContinent(), zone = GetCurrentMapZone(),
        floor = GetCurrentMapDungeonLevel(),
        x = location.x, y = location.y, label = location.label or label or "Journal de Donjon",
    }
    if self.mainFrame and self.mainFrame:IsShown() then
        hiddenJournal = self.mainFrame
        hiddenJournal:Hide()
    end
    RefreshPin()
    return true
end
