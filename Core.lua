local addonName = ...
local JD = DungeonCodex
local L = JD.L
JD.VERSION = "1.3.0"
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
local questLogHidden = false
local dailyTurnIns, nativeDailies, rewardRequests = {}, {}, {}
local abandonSelection, nextDailyReset
local levelFromEvent
local questQueryAt, lastQuestQuery
local currentInstance, currentDifficulty, run
local instanceRuns = {}
local groupMembers, groupRevision = nil, 0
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

local classIDs = {
    WARRIOR = 1, PALADIN = 2, HUNTER = 3, ROGUE = 4, PRIEST = 5, DEATHKNIGHT = 6,
    SHAMAN = 7, MAGE = 8, WARLOCK = 9, DRUID = 11,
}
local raceIDs = {
    Human = 1, Orc = 2, Dwarf = 3, NightElf = 4, Scourge = 5, Tauren = 6,
    Gnome = 7, Troll = 8, BloodElf = 10, Draenei = 11,
}

local function eligibilityFor(questID)
    return JD.QuestEligibility and JD.QuestEligibility[questID]
end

local function repeatabilityFor(questID, eligibility)
    -- The client knows if an active quest is daily, even when a realm changes the template.
    if nativeDailies[questID] then
        return "daily"
    end
    return eligibility and eligibility.repeatability
end

local function maskAllows(mask, unit, identifiers)
    if not mask or mask == 0 then return true end
    local token = unit and select(2, unit("player"))
    local id = token and identifiers[token]
    if id then
        return math.floor(mask / 2 ^ (id - 1)) % 2 == 1
    end
end

local function skillAllows(skill)
    if not skill then return true end
    if skill.rankSpell then
        if IsSpellKnown and GetSpellInfo and GetSpellInfo(skill.spellID) then
            local known = IsSpellKnown(skill.spellID)
            return known == true or known == 1
        end
        return
    end
    local name = skill.spellID and GetSpellInfo and GetSpellInfo(skill.spellID)
    if not name or not GetNumSkillLines or not GetSkillLineInfo then return end
    local count = GetNumSkillLines()
    local incomplete = count == 0
    for index = 1, count do
        local skillName, header, expanded, rank = GetSkillLineInfo(index)
        if header then
            incomplete = incomplete or not expanded
        elseif skillName == name and type(rank) == "number" then
            return rank >= skill.rank
        end
    end
    if not incomplete then return false end
end

local function historyContains(questID)
    if completedQuests then
        return not not completedQuests[questID]
    end
    if activeQuests[questID] and repeatabilityFor(questID, eligibilityFor(questID)) == "once" then
        return false
    end
end

local function prerequisitesAllow(finished, active)
    local unknown = false
    for _, questID in ipairs(finished or {}) do
        local found = historyContains(questID)
        if found == false then return false end
        unknown = unknown or found == nil
    end
    for _, questID in ipairs(active or {}) do
        if not activeQuests[questID] then
            if not questLogHidden then return false end
            unknown = true
        end
    end
    if not unknown then return true end
end

local function alternativeAllows(branches)
    if not branches then return true end
    local unknown = false
    for _, branch in ipairs(branches) do
        local allowed = prerequisitesAllow(branch.finished, branch.active)
        if allowed then return true end
        unknown = unknown or allowed == nil
    end
    if not unknown then return false end
end

local function evaluateEligibility(questID, eligibility, level, faction)
    local minLevel = eligibility and eligibility.minLevel
    local maxLevel = eligibility and eligibility.maxLevel
    if not eligibility then minLevel = level end
    local playerLevel = levelFromEvent or (UnitLevel and UnitLevel("player"))
    local unknown = not eligibility or eligibility.unverified
    if minLevel or maxLevel then
        if not playerLevel or playerLevel <= 0 then
            unknown = true
        elseif (minLevel and playerLevel < minLevel) or (maxLevel and playerLevel > maxLevel) then
            return false
        end
    end
    faction = (eligibility and eligibility.faction) or faction
    if faction then
        local playerFaction = UnitFactionGroup("player")
        if playerFaction and playerFaction ~= faction then return false end
        unknown = unknown or not playerFaction
    end
    if eligibility then
        local allowedClass = maskAllows(eligibility.classMask, UnitClass, classIDs)
        local allowedRace = maskAllows(eligibility.raceMask, UnitRace, raceIDs)
        local allowedSkill = skillAllows(eligibility.skill)
        if allowedClass == false or allowedRace == false or allowedSkill == false then return false end
        unknown = unknown or not (allowedClass and allowedRace and allowedSkill)
        for _, requirement in ipairs(eligibility.reputation or {}) do
            local standing = GetFactionInfoByID and select(5, GetFactionInfoByID(requirement.id))
            if type(standing) ~= "number" then
                unknown = true
            elseif (requirement.min and standing < requirement.min) or (requirement.max and standing >= requirement.max) then
                return false
            end
        end
    end
    local required = eligibility and eligibility.prerequisites
    if not eligibility then required = JD.QuestRequirements and JD.QuestRequirements[questID] end
    local common = prerequisitesAllow(required)
    local alternative = alternativeAllows(eligibility and eligibility.previousAny)
    if common == false or alternative == false then return false end
    if not unknown and common and alternative then return true end
end

local function automaticQuestStatus(questID, level, faction)
    local entry = activeQuests[questID]
    if entry then
        return entry.ready and "ready" or "active"
    end
    local eligibility = eligibilityFor(questID)
    local repeatability = repeatabilityFor(questID, eligibility)
    if (repeatability == "once" and historyContains(questID))
        or (repeatability == "daily" and dailyTurnIns[questID] and GetTime() < dailyTurnIns[questID]) then
        return "complete"
    end
    local allowed = evaluateEligibility(questID, eligibility, level, faction)
    if allowed == false then return "locked" end
    if not questLogHidden and allowed and ((repeatability == "once" and completedQuests) or repeatability == "repeatable") then
        return "available"
    end
    return "unknown"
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
    local faction = (record and record.faction) or (details and details.faction)
    return automaticQuestStatus(questID, level, faction), false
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

local function onQuestUpdate(self)
    local now = GetTime()
    if questQueryAt and now >= questQueryAt then
        questQueryAt = nil
        lastQuestQuery = now
        QueryQuestsCompleted()
    end
    if nextDailyReset and now >= nextDailyReset then
        nextDailyReset = nil
        for questID, resetAt in pairs(dailyTurnIns) do
            if now >= resetAt then
                dailyTurnIns[questID] = nil
            else
                nextDailyReset = math.min(nextDailyReset or resetAt, resetAt)
            end
        end
        JD:Refresh()
    end
    if not questQueryAt and not nextDailyReset then
        self:SetScript("OnUpdate", nil)
    end
end

local function queueQuestQuery()
    if type(QueryQuestsCompleted) == "function" and type(GetQuestsCompleted) == "function" then
        questQueryAt = math.max(GetTime(), (lastQuestQuery or -10) + 3)
        events:SetScript("OnUpdate", onQuestUpdate)
    end
end

local function confirmDailyReward(questID, request)
    rewardRequests[questID] = nil
    if GetTime() < request.resetAt then
        dailyTurnIns[questID] = request.resetAt
        nextDailyReset = math.min(nextDailyReset or request.resetAt, request.resetAt)
        events:SetScript("OnUpdate", onQuestUpdate)
    end
end

local function scanQuests()
    local snapshot, visible = {}, 0
    local category, collapsedCategories = nil, {}
    local entries, numQuests = GetNumQuestLogEntries()
    local names = JD.ClientQuestNames or {}
    JD.ClientQuestNames = names
    for i = 1, entries do
        local title, _, _, _, isHeader, isCollapsed, isComplete, isDaily, questID = GetQuestLogTitle(i)
        if isHeader then
            category = title
            if category and isCollapsed then collapsedCategories[category] = true end
        elseif questID and questID > 0 then
            visible = visible + 1
            if eligibilityFor(questID) or (JD.QuestDetails and JD.QuestDetails[questID]) then
                names[questID] = title
                if isDaily == true or isDaily == 1 then nativeDailies[questID] = true end
            end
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
                    if completed == true or completed == 1 then
                        done = done + 1
                    end
                end
                if total > 0 then
                    progress = L["%d/%d objectives"]:format(done, total)
                end
            end
            snapshot[questID] = { progress = progress, ready = readyToTurnIn, title = title, category = category }
        end
    end

    local hidden = numQuests and math.max(0, numQuests - visible)
    local concealed, concealedCount = {}, 0
    if hidden ~= 0 then
        for questID, state in pairs(activeQuests) do
            if not snapshot[questID] and collapsedCategories[state.category] then
                local repeatability = repeatabilityFor(questID, eligibilityFor(questID))
                if not (repeatability == "once" and historyContains(questID)) then
                    concealed[questID] = state
                    concealedCount = concealedCount + 1
                end
            end
        end
    end
    -- Another category can gain or lose quests while these quests stay hidden.
    -- If the cache exceeds the available slots, the identities of the remaining entries are ambiguous.
    if not hidden or concealedCount <= hidden then
        for questID, state in pairs(concealed) do snapshot[questID] = state end
    else
        concealedCount = 0
    end
    questLogHidden = (hidden == nil and next(collapsedCategories) ~= nil) or (hidden or 0) > concealedCount

    local now = GetTime()
    for questID, request in pairs(rewardRequests) do
        if now > request.expires or now >= request.resetAt then
            rewardRequests[questID] = nil
        elseif request.wasReady and not snapshot[questID]
            and (hidden == 0 or not collapsedCategories[request.category]) then
            -- The reward button was used for this ready quest and its open category now omits it.
            confirmDailyReward(questID, request)
        end
    end
    for questID in pairs(activeQuests) do
        if not snapshot[questID] then
            queueQuestQuery()
            break
        end
    end
    activeQuests = snapshot
end

local function recordRewardRequest()
    local title = GetTitleText and GetTitleText()
    local questID = GetQuestID and GetQuestID()
    if type(questID) ~= "number" or questID <= 0 then
        questID = nil
        if not title or title == "" then return end
        for id, entry in pairs(activeQuests) do
            if entry.title == title then
                if questID then return end -- A title alone cannot distinguish the two quests.
                questID = id
            end
        end
    end
    if not questID or repeatabilityFor(questID, eligibilityFor(questID)) ~= "daily" then return end
    local remaining = GetQuestResetTime and GetQuestResetTime()
    if type(remaining) ~= "number" or remaining <= 0 or remaining >= math.huge then return end
    local now, entry = GetTime(), activeQuests[questID]
    if entry and title and title ~= entry.title then return end
    rewardRequests[questID] = {
        title = title or (entry and entry.title), wasReady = entry and entry.ready,
        category = entry and entry.category, resetAt = now + remaining, expires = now + 30,
    }
end

local function confirmQuestRewardMessage(message)
    if not ERR_QUEST_COMPLETE_S then return end
    local now = GetTime()
    for questID, request in pairs(rewardRequests) do
        if now <= request.expires and request.title and message == ERR_QUEST_COMPLETE_S:format(request.title) then
            confirmDailyReward(questID, request)
            activeQuests[questID] = nil
            scanQuests()
            JD:Refresh()
            return
        end
    end
end

local function hookQuestActions()
    if type(hooksecurefunc) ~= "function" then return end
    if type(GetQuestReward) == "function" then
        hooksecurefunc("GetQuestReward", recordRewardRequest)
    end
    if type(SetAbandonQuest) == "function" and type(AbandonQuest) == "function" and GetQuestLogSelection then
        hooksecurefunc("SetAbandonQuest", function()
            local index = GetQuestLogSelection()
            abandonSelection = index and index > 0 and select(9, GetQuestLogTitle(index)) or nil
        end)
        hooksecurefunc("AbandonQuest", function()
            local questID = abandonSelection
            abandonSelection = nil
            if questID then
                activeQuests[questID] = nil
                rewardRequests[questID] = nil
                dailyTurnIns[questID] = nil
                scanQuests()
                queueQuestQuery()
                JD:Refresh()
            end
        end)
    end
end

local function instanceNameKey(name)
    return name:lower():gsub("’", "'"):gsub("^%s+", ""):gsub("%s+$", "")
end

local function findInstanceByName(name, kind)
    local names = instancesByName[kind]
    return names and name and names[instanceNameKey(name)]
end

function JD:GetInstanceByMapID(mapID)
    return instancesByMap[mapID]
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
local sharedRaidModes = { h10 = "n10", h25 = "n25" }

local function raidRunMode(difficulty, isDynamic)
    return (isDynamic and sharedRaidModes[difficulty]) or difficulty
end

local function getInstanceContext()
    local inside, category = IsInInstance()
    if not inside or (category ~= "party" and category ~= "raid") then
        return
    end
    local name, _, difficulty, _, _, playerDifficulty, isDynamic, mapID = GetInstanceInfo()
    local kind = category == "party" and "dungeon" or "raid"
    local instance = mapID and instancesByMap[mapID]
    if not instance or instance.kind ~= kind then
        instance = findInstanceByName(name, kind)
    end
    if not instance then
        return
    end
    if category == "party" then
        local heroic = difficulty == 2 and JD:MatchesDifficulty(instance, "h5")
        local mode = heroic and "h5" or "n5"
        return instance, mode, mode
    end
    if instance.expansion == "classic" or instance.expansion == "tbc" then
        return instance, instance.difficulties[1], instance.difficulties[1]
    end
    -- In 3.3.5 the sixth value is the heroic toggle for a dynamic (seventh value) raid.
    if isDynamic and playerDifficulty == 1 and difficulty and difficulty <= 2 then
        difficulty = difficulty + 2
    end
    local mode = raidDifficulty[difficulty]
    if not mode or not JD:MatchesDifficulty(instance, mode) then
        return instance, mode
    end
    return instance, mode, raidRunMode(mode, isDynamic), isDynamic
end

local function updateGroup(fromRosterEvent)
    if not (GetNumPartyMembers and GetNumRaidMembers and UnitGUID) then
        return
    end
    local raidCount = GetNumRaidMembers()
    local prefix, count = "party", GetNumPartyMembers()
    if raidCount > 0 then
        prefix, count = "raid", raidCount
    end
    local player = UnitGUID("player")
    local roster = {}
    if count > 0 and not player then return end
    for index = 1, count do
        local member = UnitGUID(prefix .. index)
        if not member then return end
        if member ~= player then roster[member] = true end
    end
    -- An empty snapshot during a zone transition need not mean the group disbanded.
    if groupMembers and next(groupMembers) and not next(roster) and not fromRosterEvent then
        return
    end
    if groupMembers and (next(groupMembers) or next(roster)) then
        local shared = false
        for member in pairs(roster) do
            if groupMembers[member] then
                shared = true
                break
            end
        end
        if not shared then groupRevision = groupRevision + 1 end
    end
    groupMembers = roster
end

local function savedRaidLockout(instance, mode, isDynamic)
    if instance.kind ~= "raid" or not (GetNumSavedInstances and GetSavedInstanceInfo) then
        return
    end
    local size = tonumber(mode:sub(2))
    local lockout, expiresAt
    for index = 1, GetNumSavedInstances() do
        local name, id, remaining, difficulty, locked, _, idHigh, isRaid, maxPlayers = GetSavedInstanceInfo(index)
        if isRaid and locked and id and remaining and remaining > 0 and findInstanceByName(name, "raid") == instance then
            local savedMode = raidDifficulty[difficulty]
            if instance.expansion == "classic" or instance.expansion == "tbc" then
                savedMode = instance.difficulties[1]
            end
            if (not maxPlayers or maxPlayers == size) and raidRunMode(savedMode, isDynamic) == mode then
                local key = tostring(idHigh or 0) .. ":" .. tostring(id)
                if lockout and lockout ~= key then return end
                lockout, expiresAt = key, GetTime() + remaining
            end
        end
    end
    return lockout, expiresAt
end

local function updateInstance(enteredWorld)
    updateGroup()
    local previous = run
    local instance, difficulty, mode, isDynamic = getInstanceContext()
    currentInstance, currentDifficulty = instance, difficulty
    if not mode then
        run = nil
        events:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
        return
    end
    local modes = tableField(instanceRuns, instance)
    local tracked = modes[mode]
    local lockout, expiresAt = savedRaidLockout(instance, mode, isDynamic)
    local entering = enteredWorld or previous ~= tracked
    local sameLockout = lockout and tracked and lockout == tracked.lockout
    local validCachedLockout = not lockout and tracked and tracked.expiresAt and GetTime() < tracked.expiresAt
    if not tracked or (lockout and tracked.lockout and not sameLockout)
            or (entering and not sameLockout and not validCachedLockout and (tracked.groupRevision ~= groupRevision
                or (tracked.expiresAt and GetTime() >= tracked.expiresAt))) then
        tracked = { groupRevision = groupRevision, defeated = {}, fought = {}, deaths = {} }
        modes[mode] = tracked
    end
    if lockout then
        tracked.lockout, tracked.expiresAt = lockout, expiresAt
        if sameLockout then tracked.groupRevision = groupRevision end
    end
    run = tracked
    events:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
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
    if type(message) ~= "string" or not INSTANCE_RESET_SUCCESS then
        return
    end
    local instanceName = message:match("^" .. INSTANCE_RESET_SUCCESS:gsub("%%1%$s", "%%s")
        :gsub("([^%w%%])", "%%%1"):gsub("%%s", "(.+)") .. "$")
    local instance = findInstanceByName(instanceName, "dungeon")
    local modes = instance and instanceRuns[instance]
    -- The stock reset message names the normal dungeon but has no difficulty or lockout ID.
    local reset = modes and modes.n5
    if reset and reset.groupRevision == groupRevision then
        modes.n5 = nil
        if reset == run then
            updateInstance()
            JD:RefreshTracker()
        end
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
        self:RegisterEvent("PARTY_MEMBERS_CHANGED")
        self:RegisterEvent("RAID_ROSTER_UPDATE")
        self:RegisterEvent("UPDATE_INSTANCE_INFO")
        self:RegisterEvent("QUEST_LOG_UPDATE")
        self:RegisterEvent("UNIT_QUEST_LOG_CHANGED")
        self:RegisterEvent("QUEST_FINISHED")
        self:RegisterEvent("QUEST_QUERY_COMPLETE")
        self:RegisterEvent("UPDATE_FACTION")
        self:RegisterEvent("SKILL_LINES_CHANGED")
        self:RegisterEvent("UPDATE_BINDINGS")
        self:RegisterEvent("PLAYER_REGEN_ENABLED")
        self:RegisterEvent("CHAT_MSG_SYSTEM")
        initializeBinding()
        hookQuestActions()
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
        updateInstance(event == "PLAYER_ENTERING_WORLD")
        if event == "PLAYER_ENTERING_WORLD" and currentInstance and currentInstance.kind == "raid" and RequestRaidInfo then
            RequestRaidInfo()
        end
        if event == "PLAYER_ENTERING_WORLD" and not completedQuests then
            queueQuestQuery()
        end
        JD:RefreshTracker()
    elseif event == "PARTY_MEMBERS_CHANGED" or event == "RAID_ROSTER_UPDATE" then
        updateGroup(true)
    elseif event == "UPDATE_INSTANCE_INFO" and currentInstance and currentInstance.kind == "raid" then
        updateInstance()
        JD:RefreshTracker()
    elseif event == "QUEST_LOG_UPDATE" or (event == "UNIT_QUEST_LOG_CHANGED" and ... == "player") then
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
    elseif event == "UPDATE_FACTION" or event == "SKILL_LINES_CHANGED" then
        JD:Refresh()
    elseif (event == "UPDATE_BINDINGS" or event == "PLAYER_REGEN_ENABLED") and loggedIn then
        initializeBinding()
    elseif event == "CHAT_MSG_SYSTEM" then
        confirmQuestRewardMessage(...)
        resetTrackedInstance(...)
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        onCombatLog(...)
    end
end)
