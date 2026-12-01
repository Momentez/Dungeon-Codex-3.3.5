local addonName = ...
local JD = DungeonCodex
local L = JD.L
JD.VERSION = "1.2.0"
JD.Instances = {}
JD.BossInstanceMapIDs = {}

local accentedLetters = {}
for replacement, letters in pairs({
    a = "ÀÁÂÃÄÅàáâãäå", ae = "Ææ", c = "Çç", e = "ÈÉÊËèéêë",
    i = "ÌÍÎÏìíîï", n = "Ññ", o = "ÒÓÔÕÖØòóôõöø", oe = "Œœ",
    u = "ÙÚÛÜùúûü", y = "ÝŸýÿ", ss = "ẞß",
    [""] = "’‘ʼ＇",
    [" "] = "　·・•–—−、。，；：！？（）［］【】《》「」『』〈〉«»“”„…  ",
}) do
    for letter in letters:gmatch("[\194-\244][\128-\191]*") do
        accentedLetters[letter] = replacement
    end
end
local cyrillicUpper = "АБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯЁё"
local cyrillicLower = "абвгдежзийклмнопрстуфхцчшщъыьэюяее"
for index = 1, #cyrillicUpper, 2 do
    accentedLetters[cyrillicUpper:sub(index, index + 1)] = cyrillicLower:sub(index, index + 1)
end
for index = 1, 26 do
    accentedLetters[string.char(239, 188, 160 + index)] = string.char(96 + index)
    accentedLetters[string.char(239, 189, 128 + index)] = string.char(96 + index)
end
for index = 0, 9 do
    accentedLetters[string.char(239, 188, 144 + index)] = string.char(48 + index)
end

function JD.NormalizeSearch(text)
    text = (text or ""):gsub("[\204][\128-\191]", ""):gsub("[\205][\128-\175]", "")
    text = text:gsub("[\194-\244][\128-\191]*", accentedLetters)
    text = text:lower():gsub("'", ""):gsub("[^a-z0-9\128-\244]+", " ")
    return text:match("^%s*(.-)%s*$")
end

JD.Difficulties = {
    dungeon = { "n5", "h5" },
    raid = { "n10", "h10", "n20", "n25", "h25", "n40" },
}
local difficultyLabels = {
    n5 = "Normal (5)",
    h5 = "Heroic (5)",
    n10 = "Normal raid (10)",
    h10 = "Heroic raid (10)",
    n20 = "Raid 20",
    n25 = "Normal raid (25)",
    h25 = "Heroic raid (25)",
    n40 = "Raid 40",
}
local statusLabels = {
    available = "Available",
    active = "In progress",
    ready = "Ready to turn in",
    complete = "Completed",
    locked = "Locked",
    unknown = "Unknown",
}
JD.DifficultyNames, JD.QuestStatusNames = {}, {}
JD.VariantLimits = {
    ["violet-prisoner"] = 2,
    ["argent-challenge"] = 1,
    ["ring-of-law"] = 1,
    ["zul-gurub-madness"] = 1,
    ["karazhan-opera"] = 1,
    ["karazhan-basement"] = 1,
}

local defaults = { discovery = false, tracker = true, minimap = true }
local events = CreateFrame("Frame")
-- Keep the action ID referenced by existing account and character binding caches.
local binding = "JOURNALDEDONJON_TOGGLE"
local characterBindingSet = 2 -- Blizzard_BindingUI defines its own constant only when loaded.
local instancesByName, instancesByMap = { dungeon = {}, raid = {} }, {}
local bossByNPC, bossByCreditSpell, creditSpellsByBoss = {}, {}, {}
local activeQuests, completedQuests = {}, nil
local previousQuestCount
local questLogHidden = false
local levelFromEvent
local questQueryAt, lastQuestQuery
local currentInstance, currentDifficulty, run
local ready, loggedIn

function JD:Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff79c9ef" .. L["Dungeon Codex"] .. "|r " .. message)
end

function DungeonCodex_Toggle()
    if ready then
        JD:ToggleMainFrame()
    end
end

function JD:GetBindingKey()
    return GetBindingKey(binding)
end

function JD:SetBindingKey(key)
    if InCombatLockdown() then
        return nil, L["Change the key binding out of combat."]
    end

    local previous = { GetBindingKey(binding) }
    if key then
        key = key:upper()
        local action = GetBindingAction(key)
        if action and action ~= "" and action ~= binding then
            return nil, L["That key is already bound."]
        end
        if not SetBinding(key, binding) then
            return nil, L["That key cannot be bound."]
        end
    end

    for _, oldKey in ipairs(previous) do
        if oldKey ~= key then
            SetBinding(oldKey)
        end
    end
    SaveBindings(GetCurrentBindingSet())
    return true
end

local function initializeBinding()
    local store = GetCurrentBindingSet() == characterBindingSet and JD.CharDB or JD.DB
    if store.bindingInitialized or InCombatLockdown() then
        return
    end
    store.bindingInitialized = true
    local action = GetBindingAction("SHIFT-J")
    if not JD:GetBindingKey() and (not action or action == "") then
        JD:SetBindingKey("SHIFT-J")
    end
end

function JD:MatchesDifficulty(record, difficulty)
    if not difficulty or not record.difficulties then
        return true
    end
    for _, supported in ipairs(record.difficulties) do
        if supported == difficulty then
            return true
        end
    end
    return false
end

function JD:GetQuests(instance, difficulty)
    local matches = {}
    local faction = UnitFactionGroup("player")
    for _, quest in ipairs(instance.quests or {}) do
        if (not quest.faction or quest.faction == faction) and self:MatchesDifficulty(quest, difficulty) then
            matches[#matches + 1] = quest
        end
    end
    return matches
end

local function automaticQuestStatus(journal, questID, level)
    local entry = activeQuests[questID]
    if entry then
        return entry.ready and "ready" or "active"
    end
    if completedQuests and completedQuests[questID] then
        return "complete"
    end
    if questLogHidden then
        return "unknown"
    end

    local playerLevel = levelFromEvent or (UnitLevel and UnitLevel("player"))
    if type(level) == "number" and playerLevel and playerLevel > 0 and playerLevel < level then
        return "locked"
    end

    -- This table contains completion requirements common to every known route.
    -- The displayed quest chain may also contain optional or alternative steps.
    local required = journal.QuestRequirements and journal.QuestRequirements[questID]
    for _, prerequisiteID in ipairs(required or {}) do
        if completedQuests then
            if not completedQuests[prerequisiteID] then
                return "locked"
            end
        elseif activeQuests[prerequisiteID] then
            return "locked"
        end
    end
    return completedQuests and "available" or "unknown"
end

function JD:GetQuestStatusOverride(questID)
    local overrides = self.CharDB and self.CharDB.questStatusOverrides
    local status = overrides and overrides[questID]
    if statusLabels[status] then
        return status
    end
end

function JD:SetQuestStatusOverride(questID, status)
    if not self.CharDB or type(questID) ~= "number" or questID <= 0 or questID % 1 ~= 0
        or (status ~= nil and not statusLabels[status]) then
        return nil
    end

    local overrides = self.CharDB.questStatusOverrides
    if overrides[questID] ~= status then
        overrides[questID] = status
        self:Refresh()
    end
    return true
end

function JD:GetQuestDisplayStatus(quest, details)
    local record = type(quest) == "table" and quest
    local questID = record and record.id or quest
    local override = self:GetQuestStatusOverride(questID)
    if override then
        return override, true
    end
    details = details or (self.QuestDetails and self.QuestDetails[questID])
    local level = (record and record.level) or (details and details.level)
    return automaticQuestStatus(self, questID, level), false
end

local function aggregateQuestStatus(status)
    if status == "ready" then
        return "active"
    elseif status == "locked" then
        return "unknown"
    end
    return status
end

function JD:GetQuestStatus(questID)
    return aggregateQuestStatus(self:GetQuestDisplayStatus(questID))
end

function JD:GetQuestProgress(questID)
    local entry = activeQuests[questID]
    local override = self:GetQuestStatusOverride(questID)
    if override == "ready" then
        return self.QuestStatusNames.ready
    end
    if entry and (not override or (override == "active" and not entry.ready)) then
        return entry.progress
    end
end

function JD:GetQuestCounts(instance, difficulty)
    local counts = { available = 0, active = 0, complete = 0, unknown = 0 }
    for _, quest in ipairs(self:GetQuests(instance, difficulty)) do
        local status = aggregateQuestStatus(self:GetQuestDisplayStatus(quest))
        counts[status] = counts[status] + 1
    end
    return counts.available, counts.active, counts.complete, counts.unknown
end

local function tableField(owner, key)
    if type(owner[key]) ~= "table" then
        owner[key] = {}
    end
    return owner[key]
end

local function bossKey(boss)
    return tostring(boss.npcIDs[1])
end

function JD:IsBossDiscovered(instance, boss)
    local discovered = self.DB.discovered[instance.id]
    return not self.DB.options.discovery or not not (discovered and discovered[bossKey(boss)])
end

function JD:GetCurrentInstance()
    return currentInstance, currentDifficulty
end

function JD:IsBossDefeated(instance, boss)
    return not not (currentInstance == instance and run and run.defeated[bossKey(boss)])
end

function JD:Refresh()
    if ready then
        self:RefreshMainFrame()
        self:RefreshMinimap()
        self:RefreshTracker()
    end
end

function JD:SetOption(name, value)
    if defaults[name] ~= nil then
        self.DB.options[name] = not not value
        self:Refresh()
    end
end

local function queueQuestQuery()
    if type(QueryQuestsCompleted) == "function" and type(GetQuestsCompleted) == "function" then
        questQueryAt = math.max(GetTime(), (lastQuestQuery or -10) + 3)
        events:SetScript("OnUpdate", function(self)
            if GetTime() >= questQueryAt then
                self:SetScript("OnUpdate", nil)
                questQueryAt = nil
                lastQuestQuery = GetTime()
                QueryQuestsCompleted()
            end
        end)
    end
end

local function scanQuests()
    local snapshot, visible = {}, 0
    local entries, numQuests = GetNumQuestLogEntries()
    local names = JD.ClientQuestNames or {}
    JD.ClientQuestNames = names
    for i = 1, entries do
        local title, _, _, _, isHeader, _, isComplete, _, questID = GetQuestLogTitle(i)
        if not isHeader and questID and questID > 0 then
            visible = visible + 1
            names[questID] = title
            local progress
            local readyToTurnIn = isComplete == 1 or isComplete == true
            if readyToTurnIn then
                progress = JD.QuestStatusNames.ready
            elseif isComplete == -1 then
                progress = L["Failed"]
            else
                local total = GetNumQuestLeaderBoards(i) or 0
                local done = 0
                for objective = 1, total do
                    local _, _, completed = GetQuestLogLeaderBoard(objective, i)
                    if completed then
                        done = done + 1
                    end
                end
                if total > 0 then
                    progress = L["%d/%d objectives"]:format(done, total)
                end
            end
            snapshot[questID] = { progress = progress, ready = readyToTurnIn }
        end
    end
    questLogHidden = numQuests ~= nil and visible < numQuests
    if questLogHidden and previousQuestCount == numQuests then
        -- Collapsed categories hide their entries without removing the quests.
        for questID, state in pairs(activeQuests) do
            snapshot[questID] = snapshot[questID] or state
        end
    elseif not questLogHidden or (previousQuestCount and previousQuestCount > numQuests) then
        for questID in pairs(activeQuests) do
            if not snapshot[questID] then
                queueQuestQuery()
                break
            end
        end
    end
    previousQuestCount = numQuests
    activeQuests = snapshot
end

local function instanceNameKey(name)
    return name:lower():gsub("’", "'"):gsub("^%s+", ""):gsub("%s+$", "")
end

local function findInstanceByName(name, kind)
    local names = instancesByName[kind]
    return names and name and names[instanceNameKey(name)]
end

local function indexDatabase()
    for _, instance in ipairs(JD.Instances) do
        instancesByMap[instance.mapID] = instance
        local names = instancesByName[instance.kind]
        names[instanceNameKey(instance.name)] = instance
        for _, name in pairs(instance.names or {}) do
            names[instanceNameKey(name)] = instance
        end
        local localizedName = JD:GetInstanceLocaleName(instance, JD:GetClientLocale())
        if localizedName then
            names[instanceNameKey(localizedName)] = instance
        end
        local byNPC, bySpell = {}, {}
        bossByNPC[instance] = byNPC
        bossByCreditSpell[instance] = bySpell
        for _, boss in ipairs(instance.bosses) do
            JD.BossInstanceMapIDs[boss] = instance.mapID
            for _, npcID in ipairs(boss.npcIDs) do
                byNPC[npcID] = boss
            end
            for _, spellID in ipairs(boss.killSpellIDs or {}) do
                bySpell[spellID] = boss
            end
            for _, spellID in ipairs(boss.killSourceSpellIDs or {}) do
                local spells = creditSpellsByBoss[boss] or {}
                spells[spellID] = true
                creditSpellsByBoss[boss] = spells
            end
        end
    end
end

local raidDifficulty = { "n10", "n25", "h10", "h25" }

local function getInstanceContext()
    local inside, category = IsInInstance()
    if not inside or (category ~= "party" and category ~= "raid") then
        return
    end
    local name, _, difficulty, _, _, playerDifficulty, isDynamic, mapID = GetInstanceInfo()
    local kind = category == "party" and "dungeon" or "raid"
    local instance = (mapID and instancesByMap[mapID]) or findInstanceByName(name, kind)
    if not instance then
        return
    end
    if category == "party" then
        local heroic = difficulty == 2 and JD:MatchesDifficulty(instance, "h5")
        return instance, heroic and "h5" or "n5"
    end
    if instance.expansion == "classic" or instance.expansion == "tbc" then
        return instance, instance.difficulties[1]
    end
    if isDynamic and playerDifficulty == 1 and difficulty and difficulty <= 2 then
        difficulty = difficulty + 2
    end
    return instance, raidDifficulty[difficulty]
end

local function updateInstance()
    currentInstance, currentDifficulty = getInstanceContext()
    if currentInstance then
        if not run or run.instance ~= currentInstance or
                (currentInstance.kind == "dungeon" and run.difficulty ~= currentDifficulty) then
            run = { instance = currentInstance, difficulty = currentDifficulty, defeated = {}, fought = {}, deaths = {} }
        end
        events:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    else
        events:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end
end

local function npcIDFromGUID(guid)
    if type(guid) ~= "string" then
        return
    end
    local prefix = guid:sub(1, 6):upper()
    if prefix == "0XF130" or prefix == "0XF150" then
        return tonumber(guid:sub(7, 12), 16)
    end
end

local groupFlags = bit.bor(COMBATLOG_OBJECT_AFFILIATION_MINE,
    COMBATLOG_OBJECT_AFFILIATION_PARTY, COMBATLOG_OBJECT_AFFILIATION_RAID)

local function isGroupMember(flags)
    return flags and bit.band(flags, groupFlags) ~= 0
end

local function observeBoss(boss)
    local key = bossKey(boss)
    run.fought[key] = true
    local discovered = tableField(JD.DB.discovered, currentInstance.id)
    if not discovered[key] then
        discovered[key] = true
        return JD.DB.options.discovery
    end
    return false
end

local function defeatBoss(boss)
    local changed = observeBoss(boss)
    local key = bossKey(boss)
    if not run.defeated[key] then
        run.defeated[key] = true
        return true
    end
    return changed
end

local function recordDeath(boss, npcID)
    local required = boss.killNPCIDs
    if boss.killNPCIDsByFaction then
        required = boss.killNPCIDsByFaction[UnitFactionGroup("player")] or required
    end
    if not required then
        return defeatBoss(boss)
    end
    if #required == 0 then
        return false
    end
    local aliases = boss.npcAliases
    run.deaths[aliases and aliases[npcID] or npcID] = true
    for _, requiredID in ipairs(required) do
        if not run.deaths[requiredID] then
            return observeBoss(boss)
        end
    end
    return defeatBoss(boss)
end

local function onCombatLog(_, eventName, sourceGUID, _, sourceFlags, targetGUID, _, targetFlags, spellID)
    if not currentInstance or not run then
        return
    end
    local byNPC = bossByNPC[currentInstance]
    local changed
    if eventName == "SPELL_CAST_SUCCESS" and bossByCreditSpell[currentInstance][spellID] then
        changed = defeatBoss(bossByCreditSpell[currentInstance][spellID])
    else
        local sourceID, targetID = npcIDFromGUID(sourceGUID), npcIDFromGUID(targetGUID)
        local sourceBoss, targetBoss = byNPC[sourceID], byNPC[targetID]
        local sourceCredits = creditSpellsByBoss[sourceBoss]
        if eventName == "SPELL_CAST_SUCCESS" and sourceCredits and sourceCredits[spellID] then
            changed = defeatBoss(sourceBoss)
        elseif targetBoss and (eventName == "UNIT_DIED" or eventName == "PARTY_KILL") then
            if run.fought[bossKey(targetBoss)] or (eventName == "PARTY_KILL" and isGroupMember(sourceFlags)) then
                changed = recordDeath(targetBoss, targetID)
            end
        elseif sourceBoss and isGroupMember(targetFlags) then
            changed = observeBoss(sourceBoss)
        elseif targetBoss and isGroupMember(sourceFlags) then
            changed = observeBoss(targetBoss)
        end
    end
    if changed then
        JD:Refresh()
    end
end

local function resetTrackedInstance(message)
    if not run or not INSTANCE_RESET_SUCCESS then
        return
    end
    local instanceName = message:match("^" .. INSTANCE_RESET_SUCCESS
        :gsub("([^%w%%])", "%%%1"):gsub("%%s", "(.+)") .. "$")
    if findInstanceByName(instanceName, run.instance.kind) == run.instance then
        run = nil
        updateInstance()
        JD:RefreshTracker()
    end
end

local function loadSettings()
    -- The client loads the renamed addon's SavedVariables file. Keep its Lua keys so a copy of the previous file is readable as-is.
    if type(JournalDeDonjonDB) ~= "table" then
        JournalDeDonjonDB = {}
    end
    if type(JournalDeDonjonCharDB) ~= "table" then
        JournalDeDonjonCharDB = {}
    end
    JD.DB, JD.CharDB = JournalDeDonjonDB, JournalDeDonjonCharDB
    local options = tableField(JD.DB, "options")
    tableField(JD.DB, "discovered")
    tableField(JD.CharDB, "filters")
    tableField(JD.CharDB, "questStatusOverrides")
    for name, value in pairs(defaults) do
        if type(options[name]) ~= "boolean" then
            options[name] = value
        end
    end
    JD:InitializeLocale()
    for key, label in pairs(difficultyLabels) do JD.DifficultyNames[key] = L[label] end
    for key, label in pairs(statusLabels) do JD.QuestStatusNames[key] = L[label] end
end

local function slashHandler(message)
    local command = message:lower():match("^%s*(.-)%s*$")
    if command == "" then
        DungeonCodex_Toggle()
    elseif command == "options" then
        JD:ShowOptions()
    elseif command == "minimap" or command == "tracker" then
        JD:SetOption(command, not JD.DB.options[command])
        local label = command == "minimap" and L["Minimap button"] or L["Instance tracker"]
        JD:Print(L[JD.DB.options[command] and "%s enabled." or "%s disabled."]:format(label))
    else
        JD:Print(L["Commands: /dc, /dc options, /dc minimap, /dc tracker."])
    end
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" and ... == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        loadSettings()
        indexDatabase()
        SLASH_DUNGEONCODEX1 = "/dc"
        SLASH_DUNGEONCODEX2 = "/dungeoncodex"
        SLASH_DUNGEONCODEX3 = "/jd"
        SLASH_DUNGEONCODEX4 = "/journaldedonjon"
        SlashCmdList.DUNGEONCODEX = slashHandler
        JD:CreateMinimapAndTracker()
        ready = true
    elseif event == "PLAYER_LOGIN" and ready then
        self:UnregisterEvent(event)
        loggedIn = true
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        self:RegisterEvent("PLAYER_LEVEL_UP")
        self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
        self:RegisterEvent("PLAYER_DIFFICULTY_CHANGED")
        self:RegisterEvent("QUEST_LOG_UPDATE")
        self:RegisterEvent("QUEST_FINISHED")
        self:RegisterEvent("QUEST_QUERY_COMPLETE")
        self:RegisterEvent("UPDATE_BINDINGS")
        self:RegisterEvent("PLAYER_REGEN_ENABLED")
        self:RegisterEvent("CHAT_MSG_SYSTEM")
        initializeBinding()
        scanQuests()
        queueQuestQuery()
        updateInstance()
        JD:Refresh()
    elseif event == "PLAYER_LEVEL_UP" then
        -- UnitLevel may still report the previous level during this event.
        levelFromEvent = tonumber(...)
        JD:Refresh()
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_DIFFICULTY_CHANGED" then
        if event == "PLAYER_ENTERING_WORLD" then
            levelFromEvent = nil
        end
        updateInstance()
        if event == "PLAYER_ENTERING_WORLD" and not completedQuests then
            queueQuestQuery()
        end
        JD:RefreshTracker()
    elseif event == "QUEST_LOG_UPDATE" then
        scanQuests()
        JD:Refresh()
    elseif event == "QUEST_FINISHED" then
        queueQuestQuery()
    elseif event == "QUEST_QUERY_COMPLETE" and type(GetQuestsCompleted) == "function" then
        local results = {}
        local returned = GetQuestsCompleted(results)
        completedQuests = type(returned) == "table" and returned or results
        scanQuests()
        JD:Refresh()
    elseif (event == "UPDATE_BINDINGS" or event == "PLAYER_REGEN_ENABLED") and loggedIn then
        initializeBinding()
    elseif event == "CHAT_MSG_SYSTEM" then
        resetTrackedInstance(...)
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        onCombatLog(...)
    end
end)
