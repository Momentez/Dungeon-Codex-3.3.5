local journal = JournalDeDonjon

local roleKeys = { "tank", "heal", "dps" }

-- Les difficultés suivent l’ordre déclaré pour l’instance.
local function hasFlag(mask, index)
    return math.floor(mask / 2 ^ (index - 1)) % 2 == 1
end

local function assembleLoot(rows, items, difficulties, equipmentByDifficulty)
    local loot = {}
    for _, row in ipairs(rows or {}) do
        local id, mask, notes = row[1], row[2], row[3]
        local item = items[id]
        local roles, available = {}, {}
        for index, role in ipairs(roleKeys) do
            if hasFlag(item[3], index) then
                roles[#roles + 1] = role
            end
        end
        for index, difficulty in ipairs(difficulties) do
            if hasFlag(mask, index) then
                available[#available + 1] = difficulty
                if item[4] > 0 then
                    equipmentByDifficulty[difficulty][id] = item[4]
                end
            end
        end
        loot[#loot + 1] = {
            id = id, name = item[1], slot = item[2], roles = roles, itemLevel = item[4],
            difficulties = available,
            note = type(notes) == "string" and notes or nil,
            difficultyNotes = type(notes) == "table" and notes or nil,
        }
    end
    return loot
end

local function averageItemLevel(equipment)
    local total, count = 0, 0
    for _, level in pairs(equipment) do
        total = total + level
        count = count + 1
    end
    if count > 0 then
        return math.floor(total / count + 0.5)
    end
end

local function addNpcAliases(boss, aliases)
    if aliases then
        boss.npcAliases = boss.npcAliases or {}
        for alias, npcID in pairs(aliases) do
            boss.npcAliases[alias] = boss.npcAliases[alias] or npcID
        end
    end
    if not boss.npcAliases then
        return
    end

    local registered = {}
    for _, npcID in ipairs(boss.npcIDs) do
        registered[npcID] = true
    end
    for alias in pairs(boss.npcAliases) do
        if not registered[alias] then
            boss.npcIDs[#boss.npcIDs + 1] = alias
        end
    end
end

local function appendInstances(instances, reference, expansion)
    for _, instance in ipairs(instances) do
        local equipmentByDifficulty = {}
        local encounterReference = reference.encounters[instance.mapID]
        for _, difficulty in ipairs(instance.difficulties) do
            equipmentByDifficulty[difficulty] = {}
        end

        instance.expansion = instance.expansion or expansion
        instance.bosses = journal.BossData[instance.mapID]
        instance.quests = reference.quests[instance.mapID] or {}
        instance.loot = assembleLoot(reference.instanceLoot[instance.mapID], reference.items,
            instance.difficulties, equipmentByDifficulty)
        for _, boss in ipairs(instance.bosses) do
            local bossReference = encounterReference[boss.npcIDs[1]]
            boss.displayID = boss.displayID or bossReference.displayID
            addNpcAliases(boss, bossReference.aliases)
            boss.loot = assembleLoot(bossReference.loot, reference.items, instance.difficulties, equipmentByDifficulty)
        end

        instance.itemLevels = {}
        for _, difficulty in ipairs(instance.difficulties) do
            instance.itemLevels[difficulty] = averageItemLevel(equipmentByDifficulty[difficulty])
        end
        instance.itemLevel = instance.itemLevels[instance.difficulties[1]]
        journal.Instances[#journal.Instances + 1] = instance
    end
end

appendInstances(journal.WotLKInstances, journal.WotLKReference, "wotlk")
appendInstances(journal.LegacyReference.instances, journal.LegacyReference)
appendInstances(journal.RaidReference.instances, journal.RaidReference)

journal.WotLKInstances = nil
journal.WotLKReference = nil
journal.LegacyReference = nil
journal.RaidReference = nil
journal.BossData = nil
