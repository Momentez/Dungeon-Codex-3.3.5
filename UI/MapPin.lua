local JD = DungeonCodex
local L = JD.L
local pin
local mapEvents
local hiddenJournal

function JD:FormatMapCoordinates(point, approximate)
    local coordinates = ("%.1f, %.1f"):format(point.x * 100, point.y * 100)
    if approximate or point.precision == "approximate" then
        return L["Approx. %s"]:format(coordinates)
    elseif point.precision == "spawn" then
        return L["Reference: %s"]:format(coordinates)
    end
    return coordinates
end

local function PinTooltip()
    local tooltip = JD.Theme.Tooltip()
    return tooltip == GameTooltip and WorldMapTooltip or tooltip
end

local function HidePinTooltip()
    local tooltip = PinTooltip()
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
    pin = CreateFrame("Frame", "DungeonCodexMapPin", WorldMapButton)
    pin:SetWidth(22)
    pin:SetHeight(22)
    pin:EnableMouse(true)
    pin:Hide()

    local icon = pin:CreateTexture(nil, "OVERLAY")
    icon:SetAllPoints()
    icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")

    pin:SetScript("OnEnter", function(self)
        local tooltip = PinTooltip()
        tooltip:SetOwner(self, "ANCHOR_RIGHT")
        tooltip:SetText(self.point.label, 1, 0.82, 0)
        tooltip:AddLine(JD:FormatMapCoordinates(self.point), 1, 1, 1)
        JD.Theme.ShowTooltip(tooltip)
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
        return nil, L["Coordinates are unavailable for this location."]
    end
    local areaID = location.areaID
    local continent, zone = location.continent, location.zone
    if not areaID and not (continent and zone) then
        return nil, L["The zone for this location is unknown."]
    end

    if areaID then
        -- SetMapByID lit l’ID de WorldMapArea.dbc. GetCurrentMapAreaID renvoie cet ID augmenté de 1.
        SetMapByID(areaID)
        if GetCurrentMapAreaID() ~= areaID + 1 then
            return nil, L["This zone is unavailable on the world map."]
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
        return nil, L["This zone does not appear on a continent map."]
    end

    if (areaID and GetCurrentMapAreaID() ~= areaID + 1)
        or (not areaID and (GetCurrentMapContinent() ~= continent or GetCurrentMapZone() ~= zone)) then
        return nil, L["This zone is unavailable on the world map."]
    end
    if location.floor then
        SetDungeonMapLevel(location.floor)
        if GetCurrentMapDungeonLevel() ~= location.floor then
            return nil, L["This floor of the world map is unavailable."]
        end
    end
    return true
end

function JD:ShowMapPin(location, label, approximate)
    if not WorldMapFrame or not WorldMapButton then
        return nil, L["The world map is unavailable."]
    end
    if not location then
        return nil, L["Coordinates are unavailable for this location."]
    end

    ShowUIPanel(WorldMapFrame)
    if not WorldMapFrame:IsShown() then
        return nil, L["The world map could not open."]
    end

    local pinLabel = label or self:LocalizedText(location.label)
    local selected, failure = SelectMap(location)
    if not selected and location.fallback then
        location = location.fallback
        approximate = true
        pinLabel = self:LocalizedText(location.label) or pinLabel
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
        precision = approximate and "approximate" or location.precision,
        x = location.x, y = location.y, label = pinLabel or L["Dungeon Codex"],
    }
    if self.mainFrame and self.mainFrame:IsShown() then
        hiddenJournal = self.mainFrame
        hiddenJournal:Hide()
    end
    RefreshPin()
    return true
end
