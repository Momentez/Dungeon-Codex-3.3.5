local JD = JournalDeDonjon

-- Portraits propres aux personnages, relevés dans SpellIcon.dbc du client 3.3.5a.
local PORTRAIT_ICONS = {
    -- Classic
    [639] = "Achievement_Boss_EdwinVancleef",
    [1716] = "Achievement_Boss_Bazil_Thredd",
    [2748] = "Achievement_Boss_Archaedas",
    [3654] = "Achievement_Boss_Mutanus_the_Devourer",
    [4275] = "Achievement_Boss_ArchmageArugal",
    [4421] = "Achievement_Boss_CharlgaRazorflank",
    [4829] = "Achievement_Boss_Bazil_Akumai",
    [5709] = "Achievement_Boss_ShadeOfEranikus",
    [7267] = "Achievement_Boss_ChiefUkorzSandscalp",
    [7358] = "Achievement_Boss_Amnennar_the_Coldbringer",
    [7800] = "Achievement_Boss_Mekgineer_Thermaplugg",
    [9019] = "Achievement_Boss_EmperorDagranThaurissan",
    [9568] = "Achievement_Boss_Overlord_Wyrmthalak",
    [11502] = "Achievement_Boss_Ragnaros",
    [11583] = "Achievement_Boss_Nefarion",
    [12201] = "Achievement_Boss_PrincessTheradras",
    [14834] = "Achievement_Boss_Hakkar",
    [15339] = "Achievement_Boss_OssirianTheUnscarred",
    [15727] = "Achievement_Boss_CThun",
    -- The Burning Crusade
    [15690] = "Achievement_Boss_PrinceMalchezaar_02",
    [16808] = "Achievement_Boss_KargathBladefist_01",
    [17257] = "Achievement_Boss_Magtheridon",
    [17308] = "Achievement_Boss_OmarTheUnscarred_01",
    [17377] = "Achievement_Boss_KelidanTheBreaker",
    [17798] = "Achievement_Boss_Warlord_Kalithresh",
    [17881] = "Achievement_Boss_Aeonus_01",
    [17882] = "Achievement_Boss_theBlackStalker",
    [17942] = "Achievement_Boss_Quagmirran",
    [17968] = "Achievement_Boss_Archimonde",
    [17977] = "Achievement_Boss_WarpSplinter",
    [18096] = "Achievement_Boss_EpochHunter",
    [18344] = "Achievement_Boss_Nexus_Prince_Shaffar",
    [18373] = "Achievement_Boss_Exarch_Maladaar",
    [18473] = "Achievement_Boss_TalonKingIkiss",
    [18708] = "Achievement_Boss_Murmur",
    [19044] = "Achievement_Boss_GruulTheDragonkiller",
    [19220] = "Achievement_Boss_PathaleonTheCalculator",
    [19622] = "Achievement_Boss_Kael'thasSunstrider_01",
    [20912] = "Achievement_Boss_Harbinger_Skyriss",
    [21212] = "Achievement_Boss_LadyVashj",
    [22917] = "Achievement_Boss_Illidan",
    [23863] = "Achievement_Boss_Zuljin",
    [24664] = "Achievement_Boss_Kael'thasSunstrider_01",
    [25315] = "Achievement_Boss_Kiljaedan",
    -- Wrath of the Lich King
    [10184] = "Achievement_Boss_Onyxia",
    [15952] = "achievement_boss_maexxna",
    [15990] = "achievement_boss_kelthuzad_01",
    [26668] = "Achievement_Boss_SvalaSorrowgrave",
    [26861] = "ACHIEVEMENT_BOSS_KINGYMIRON_02",
    [29120] = "Achievement_Boss_Anubarak",
    [29308] = "achievement_boss_princetaldaram",
    [29311] = "Achievement_Boss_HeraldVolazj",
    [32845] = "Achievement_Boss_Hodir_01",
    [32865] = "Achievement_Boss_Thorim",
    [32871] = "Achievement_Boss_Algalon_01",
    [32906] = "Achievement_Boss_Freya_01",
    [32930] = "Achievement_Boss_Kologarn_01",
    [33113] = "Achievement_Boss_TheFlameLeviathan_01",
    [33118] = "Achievement_Boss_Ignis_01",
    [33186] = "Achievement_Boss_Razorscale_01",
    [33271] = "Achievement_Boss_GeneralVezax_01",
    [33288] = "Achievement_Boss_YoggSaron_01",
    [33293] = "achievement_boss_xt002deconstructor_01",
    [33350] = "Achievement_Boss_Mimiron_01",
    [33515] = "Achievement_Boss_Auriaya_01",
    [34564] = "Achievement_Boss_Anubarak",
    [36494] = "achievement_boss_forgemaster",
    [36497] = "achievement_boss_bronjahm",
    [36502] = "achievement_boss_devourerofsouls",
    [36597] = "achievement_boss_lichking",
    [36612] = "achievement_boss_lordmarrowgar",
    [36658] = "achievement_boss_scourgelordtyrannus",
    [36678] = "achievement_boss_profputricide",
    [36853] = "achievement_boss_sindragosa",
    [36855] = "achievement_boss_ladydeathwhisper",
    [37813] = "achievement_boss_saurfang",
    [37955] = "achievement_boss_lanathel",
    [37973] = "achievement_boss_princetaldaram",
}

local ICON_PATH = "Interface\\Icons\\"
local UNITS = {"target", "focus", "mouseover"}
local trackedUnits = {target = true, focus = true, mouseover = true}
local MODEL_TIMEOUT = 0.65

local function liveUnit(ids)
    if not UnitGUID or not SetPortraitTexture then
        return nil
    end
    for _, unit in ipairs(UNITS) do
        local guid = UnitGUID(unit)
        local hex = guid and guid:upper():match("^0XF1[35]0(%x%x%x%x%x%x)")
        local id = hex and tonumber(hex, 16)
        if id and (not UnitIsVisible or UnitIsVisible(unit)) then
            for _, npcID in ipairs(ids) do
                if id == npcID then
                    return unit
                end
            end
        end
    end
end

local function nativeTexture(ids)
    for _, id in ipairs(ids) do
        if PORTRAIT_ICONS[id] then
            return ICON_PATH .. PORTRAIT_ICONS[id]
        end
    end
end

local function modelReady(model)
    if not model.GetModel then
        return false
    end
    local path = model:GetModel()
    return type(path) == "string" and path ~= "" and not path:lower():find("invisib", 1, true)
end

local function displayProbe(portrait)
    portrait.texture:Hide()
    portrait.model:Show()
    portrait:SetAlpha(0)
    portrait:Show()
end

local function display(portrait, kind)
    if kind == "model" then
        portrait.texture:Hide()
        portrait.model:Show()
    else
        portrait.model:Hide()
        portrait.texture:Show()
    end
    portrait:SetAlpha(1)
    portrait:Show()
end

local function prepare(portrait, boss, onReady)
    local ids = boss.npcIDs or {}
    local model = portrait.model
    local isNewBoss = portrait.boss ~= boss
    portrait.boss = boss
    portrait.onReady = onReady

    if not isNewBoss and portrait.kind == "native" then
        display(portrait, "native")
        return true
    end

    local unit = liveUnit(ids)
    local path = nativeTexture(ids)
    if unit or path then
        portrait.texture:SetTexture(nil)
        if unit then
            SetPortraitTexture(portrait.texture, unit)
        elseif not portrait.texture:SetTexture(path) and portrait.texture.GetTexture
                and not portrait.texture:GetTexture() then
            path = nil
        end
        if unit or path then
            portrait.kind = unit and "unit" or "native"
            display(portrait, portrait.kind)
            return true
        end
    end

    if isNewBoss or portrait.kind == "unit" then
        portrait.kind = "missing"
        if ids[1] and model.SetCreature and model.GetModel then
            model:ClearModel()
            displayProbe(portrait)
            if pcall(model.SetCreature, model, ids[1]) then
                portrait.kind = "pending"
                portrait.modelTime = 0
            end
        end
    end

    if (portrait.kind == "pending" or portrait.kind == "model") and modelReady(model) then
        portrait.kind = "model"
        display(portrait, "model")
        return true
    end
    if portrait.kind == "pending" then
        displayProbe(portrait)
    else
        model:Hide()
        portrait:Hide()
    end
    return false
end

function JD:CreateBossPortrait(parent, size)
    local portrait = CreateFrame("Frame", nil, parent)
    self.Theme.ApplySurface(portrait, self.Theme.colors.inset, nil, "icon")
    portrait:SetWidth(size)
    portrait:SetHeight(size)
    portrait:Hide()

    local texture = portrait:CreateTexture(nil, "ARTWORK")
    texture:SetPoint("TOPLEFT", portrait, "TOPLEFT", 2, -2)
    texture:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", -2, 2)
    texture:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    texture:Hide()
    portrait.texture = texture

    local model = CreateFrame("DressUpModel", nil, portrait)
    model:SetPoint("TOPLEFT", portrait, "TOPLEFT", 2, -2)
    model:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", -2, 2)
    model:Hide()
    portrait.model = model
    portrait.Prepare = prepare
    portrait:RegisterEvent("PLAYER_TARGET_CHANGED")
    portrait:RegisterEvent("PLAYER_FOCUS_CHANGED")
    portrait:RegisterEvent("UNIT_PORTRAIT_UPDATE")
    portrait:SetScript("OnEvent", function(self, event, unit)
        if event == "UNIT_PORTRAIT_UPDATE" and not trackedUnits[unit] then
            return
        end
        if self.boss and self.kind ~= "native" and parent:IsVisible() and self.onReady
                and (self.kind == "unit" or liveUnit(self.boss.npcIDs or {})) then
            self.onReady()
        end
    end)
    portrait:SetScript("OnUpdate", function(self, elapsed)
        if self.kind ~= "pending" then
            return
        end
        if modelReady(self.model) then
            self.kind = "model"
            if self.onReady then
                self.onReady()
            end
        else
            self.modelTime = self.modelTime + elapsed
            if self.modelTime >= MODEL_TIMEOUT then
                self.kind = "missing"
                self.model:Hide()
                self:Hide()
            end
        end
    end)
    return portrait
end
