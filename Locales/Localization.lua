local JD = {}
DungeonCodex = JD

local clientLocale = GetLocale and GetLocale() or "enUS"
local activeLocale = "enUS"
local dictionaries = {}
JD.LocaleChoices = {
    { id = "frFR", label = "Français" },
    { id = "enUS", label = "English" },
    { id = "esES", label = "Español" },
    { id = "deDE", label = "Deutsch" },
    { id = "ruRU", label = "Русский" },
    { id = "zhCN", label = "简体中文" },
    { id = "zhTW", label = "繁體中文" },
    { id = "koKR", label = "한국어" },
    { id = "ptBR", label = "Português (Brasil)" },
}
local supported = { esMX = true, enGB = true }
for _, choice in ipairs(JD.LocaleChoices) do
    supported[choice.id] = true
end
local aliases = { esMX = "esES", enGB = "enUS" }

function JD:RegisterLocale(locale, strings)
    dictionaries[locale] = strings
end

local function translated(tables, locale, key)
    local strings = tables and tables[locale]
    local value = strings and strings[key]
    if value == nil and aliases[locale] then
        strings = tables and tables[aliases[locale]]
        value = strings and strings[key]
    end
    return value
end

local function withEnglish(tables, key)
    return translated(tables, activeLocale, key) or translated(tables, "enUS", key)
end

JD.L = setmetatable({}, {
    __index = function(_, key)
        return withEnglish(dictionaries, key) or key
    end,
})

function JD:GetLocale()
    return activeLocale
end

function JD:GetClientLocale()
    return clientLocale
end

function JD:UsesClientLocale()
    return activeLocale == clientLocale or (aliases[activeLocale] or activeLocale) == "enUS" and clientLocale == "enGB"
end

function JD:GetLocaleSetting()
    local setting = self.DB and self.DB.options and self.DB.options.locale
    return supported[setting] and setting or "auto"
end

function JD:SetLocaleSetting(value)
    if not self.DB or (value ~= "auto" and not supported[value]) or self:GetLocaleSetting() == value then
        return false
    end
    self.DB.options.locale = value
    return true
end

function JD:InitializeLocale()
    local setting = self:GetLocaleSetting()
    activeLocale = setting == "auto" and (supported[clientLocale] and clientLocale or "enUS") or setting
    BINDING_HEADER_DUNGEONCODEX = self.L["Dungeon Codex"]
    BINDING_NAME_JOURNALDEDONJON_TOGGLE = self.L["Open or close the journal"]
end

function JD:LocalizedText(original)
    if original == nil or activeLocale == "frFR" then return original end
    return translated(self.CatalogueText, activeLocale, original)
        or translated(self.NarrativeLocales, activeLocale, original)
        or translated(self.CatalogueText, "enUS", original)
        or translated(self.NarrativeLocales, "enUS", original) or original
end

local function worldName(journal, locale, field, id)
    local world = journal.PublishedWorldLocales and journal.PublishedWorldLocales[locale]
    local names = world and world[field]
    return names and names[id]
end

local function localizedWorldName(journal, locale, field, id)
    if id then
        return worldName(journal, locale, field, id)
            or (aliases[locale] and worldName(journal, aliases[locale], field, id))
    end
end

function JD:GetInstanceLocaleName(instance, locale)
    local names = instance.names or {}
    return localizedWorldName(self, locale, "instanceNames", instance.mapID)
        or names[locale] or names[aliases[locale]] or (locale == "frFR" and instance.name)
end

function JD:GetInstanceName(instance)
    return self:GetInstanceLocaleName(instance, activeLocale) or self:GetInstanceLocaleName(instance, "enUS")
        or self:LocalizedText(instance.name)
end

function JD:GetLocalizedZoneName(id, fallback)
    return localizedWorldName(self, activeLocale, "zoneNames", id)
        or (activeLocale == "frFR" and fallback) or localizedWorldName(self, "enUS", "zoneNames", id)
        or self:LocalizedText(fallback)
end

local wingKeys = { lower = "Lower Blackrock Spire", upper = "Upper Blackrock Spire" }

function JD:GetWingName(record)
    local key = wingKeys[record.wingID or record.id]
    return key and self.L[key] or self:LocalizedText(record.wing or record.name)
end

function JD:GetCreatureName(id, fallback)
    return localizedWorldName(self, activeLocale, "npcNames", id)
        or (activeLocale == "frFR" and fallback) or localizedWorldName(self, "enUS", "npcNames", id)
        or self:LocalizedText(fallback)
end

function JD:GetWorldObjectName(id, fallback)
    return localizedWorldName(self, activeLocale, "objectNames", id)
        or localizedWorldName(self, "enUS", "objectNames", id) or fallback
end

function JD:GetBossName(boss)
    if activeLocale == "frFR" then return boss.name end
    local id = boss.npcIDs and boss.npcIDs[1]
    local mapID = self.BossInstanceMapIDs and self.BossInstanceMapIDs[boss]
    if id and mapID then
        local encounters = localizedWorldName(self, activeLocale, "encounterNames", mapID)
        local english = localizedWorldName(self, "enUS", "encounterNames", mapID)
        local title = (encounters and encounters[id]) or (english and english[id])
        if title then return title end
    end
    local french = localizedWorldName(self, "frFR", "npcNames", id)
    local english = localizedWorldName(self, "enUS", "npcNames", id)
    -- An encounter can include multiple NPCs and have a separate title.
    if (french or english) and (self.NormalizeSearch(boss.name) == self.NormalizeSearch(french)
        or self.NormalizeSearch(boss.name) == self.NormalizeSearch(english)) then
        return self:GetCreatureName(id, boss.name)
    end
    return self:LocalizedText(boss.name)
end

function JD:GetLocalizedSpell(id, fallback, baseID)
    local native = id and GetSpellInfo and self:UsesClientLocale() and GetSpellInfo(id)
    return native or localizedWorldName(self, activeLocale, "spellNames", id)
        or localizedWorldName(self, activeLocale, "spellNames", baseID)
        or (activeLocale == "frFR" and fallback) or localizedWorldName(self, "enUS", "spellNames", id)
        or localizedWorldName(self, "enUS", "spellNames", baseID)
        or self:LocalizedText(fallback) or self.L["Spell %d"]:format(id)
end

function JD:GetLocalizedItem(id, fallback, knownClientName)
    local native
    if self:UsesClientLocale() then
        native = knownClientName
        if native == nil and id and GetItemInfo then native = GetItemInfo(id) end
    end
    local name = native or translated(self.PublishedItemLocales, activeLocale, id)
        or (activeLocale == "frFR" and fallback) or translated(self.PublishedItemLocales, "enUS", id)
        or self:LocalizedText(fallback)
    if name and name ~= "" then return name, true end
    return self.L["Item %d"]:format(id), false
end

function JD:GetQuestName(quest)
    local isRecord = type(quest) == "table"
    local id = isRecord and quest.id or quest
    local details = self.QuestDetails and self.QuestDetails[id]
    local fallback = (isRecord and quest.name) or (details and details.name)
    local native = self:UsesClientLocale() and self.ClientQuestNames and self.ClientQuestNames[id]
    if native then return native end
    local record = translated(self.PublishedQuestLocales, activeLocale, id)
    local english = translated(self.PublishedQuestLocales, "enUS", id)
    return native or (record and record.name) or (activeLocale == "frFR" and fallback)
        or (english and english.name) or self:LocalizedText(fallback) or self.L["Quest %d"]:format(id)
end

function JD:GetQuestGiver(id, fallback)
    if not fallback or activeLocale == "frFR" then return fallback end
    local record = translated(self.PublishedQuestLocales, activeLocale, id)
    local english = translated(self.PublishedQuestLocales, "enUS", id)
    return (record and record.giver) or (english and english.giver) or self:LocalizedText(fallback)
end

function JD:GetQuestObjectives(id, original)
    if activeLocale == "frFR" then return original end
    if original and #original > 0 then
        local result = {}
        for index, text in ipairs(original) do
            result[index] = self:LocalizedText(text)
        end
        return result
    end
    local record = translated(self.PublishedQuestLocales, activeLocale, id)
    local english = translated(self.PublishedQuestLocales, "enUS", id)
    return (record and record.objectives) or (english and english.objectives) or original
end
