-- Run at the root of the source tree or of an extracted installation.
assert(_VERSION == "Lua 5.1", "Use Lua 5.1")
local coverage = arg[1] == "--coverage"
for line in io.lines("DungeonCodex.toc") do
    local path = line:gsub("\\", "/")
    if path == "Locales/Localization.lua" then
        dofile(path)
        DungeonCodex.Instances = {}
    elseif path:match("^Database/.-%.lua$") or coverage and path:match("^Locales/Data/.-%.lua$") then
        dofile(path)
    end
end
local journal = DungeonCodex
local function validID(id)
    return type(id) == "number" and id > 0 and id % 1 == 0
end

local function unique(set, key, context)
    assert(key and not set[key], ("%s: duplicate or missing key %s"):format(context, tostring(key)))
    set[key] = true
end

local function countKeys(values)
    local count = 0
    for _ in pairs(values) do count = count + 1 end
    return count
end

local function checkPoint(point, context)
    local visited = {}
    while point do
        unique(visited, point, context .. " map fallback")
        assert(validID(point.areaID) or validID(point.continent) and validID(point.zone), context .. " map area")
        assert(type(point.x) == "number" and point.x >= 0 and point.x <= 1, context .. " map x")
        assert(type(point.y) == "number" and point.y >= 0 and point.y <= 1, context .. " map y")
        assert(point.floor == nil or point.floor == 0 or validID(point.floor), context .. " map floor")
        assert(not point.precision or point.precision == "approximate" or point.precision == "spawn", context .. " precision")
        point = point.fallback
    end
end

local byMap, byID, coverageRows, quests = {}, {}, {}, {}
local reference = journal.QuestReference or {}
local details = journal.QuestDetails
local metadata = journal.ItemMetadata.items
local variants = journal.SpellModeVariants or {}
local counts = {classic = {dungeon = 0, raid = 0}, tbc = {dungeon = 0, raid = 0}, wotlk = {dungeon = 0, raid = 0}}

local function trackNote(row, text)
    if text and text ~= "" then row.notes[text] = true end
end

local function trackPoint(row, point)
    while point do
        if point.areaID then row.zones[point.areaID] = true end
        trackNote(row, point.label)
        point = point.fallback
    end
end

local function checkRows(rows, seen, inheritedModes, modeSet, context, onRow)
    for _, row in ipairs(rows or {}) do
        assert(validID(row.id), context .. " invalid ID")
        local modes = row.difficulties or inheritedModes
        assert(#modes > 0, context .. " missing difficulty")
        for _, mode in ipairs(modes) do
            assert(modeSet[mode], context .. " invalid mode " .. mode)
            unique(seen, mode .. ":" .. row.id, context)
        end
        onRow(row)
    end
end

for _, instance in ipairs(journal.Instances) do
    local map, id = instance.mapID, instance.id
    assert(validID(map) and type(id) == "string", "Invalid catalogue key")
    unique(byMap, map, id)
    unique(byID, id, id)
    local modes, bosses, entrances = {}, {}, {}
    local group = counts[instance.expansion]
    group[instance.kind] = group[instance.kind] + 1
    for _, mode in ipairs(instance.difficulties) do unique(modes, mode, id) end
    local row = {encounters = 0, skills = 0, loot = 0, quests = 0, modes = #instance.difficulties,
        noSkills = 0, noLoot = 0, pins = 0, approximate = 0, startPins = 0, endPins = 0,
        items = {}, spells = {}, notes = {}, zones = {}, titles = {}, npcIDs = {}, locales = {}}
    coverageRows[map] = row
    local function onLoot(item)
        assert(metadata[item.id], id .. " missing item metadata " .. item.id)
        assert(not item.faction or item.faction == "Alliance" or item.faction == "Horde", id .. " invalid faction")
        row.items[item.id] = true
        row.loot = row.loot + 1
        trackNote(row, item.note)
        for _, note in pairs(item.difficultyNotes or {}) do trackNote(row, note) end
    end
    checkRows(instance.loot, {}, {}, modes, id .. " instance loot", onLoot)
    for _, entry in ipairs(instance.entrances or {instance.entrance}) do
        unique(entrances, table.concat({entry.areaID, entry.x, entry.y, entry.floor or 0}, ":"), id .. " portal")
        checkPoint(entry, id)
        trackPoint(row, entry)
        row.pins = row.pins + 1
        if entry.precision then row.approximate = row.approximate + 1 end
    end
    for _, boss in ipairs(instance.bosses) do
        local npcID = boss.npcIDs[1]
        local context = id .. " boss " .. tostring(npcID)
        assert(validID(npcID), context)
        unique(bosses, npcID, context)
        for _, npc in ipairs(boss.npcIDs) do assert(validID(npc), context .. " invalid NPC ID") end
        assert(not boss.encounterType or boss.encounterType == "rare" or boss.encounterType == "event"
            or boss.encounterType == "summoned", context .. " encounter type")
        local bossModes = {}
        for _, mode in ipairs(boss.difficulties or instance.difficulties) do
            assert(modes[mode], context .. " mode")
            unique(bossModes, mode, context)
        end
        row.npcIDs[npcID] = true
        row.encounters = row.encounters + 1
        row.noSkills = row.noSkills + (#(boss.spells or {}) == 0 and 1 or 0)
        row.noLoot = row.noLoot + (#(boss.loot or {}) == 0 and 1 or 0)
        trackNote(row, boss.description)
        if not boss.wingID then trackNote(row, boss.wing) end
        for _, phase in ipairs(boss.phases or {}) do trackNote(row, phase) end
        checkRows(boss.loot, {}, {}, bossModes, context .. " loot", onLoot)
        checkRows(boss.spells, {}, boss.difficulties or instance.difficulties, bossModes, context .. " spell", function(spell)
            row.skills = row.skills + 1
            row.spells[spell.id] = true
            trackNote(row, spell.description)
        end)
    end
    for baseID, spellModes in pairs(variants[map] or {}) do
        assert(row.spells[baseID], id .. " variant without a matching ability " .. baseID)
        for mode, variantID in pairs(spellModes) do
            assert(modes[mode] and validID(variantID) and variantID ~= baseID, id .. " incorrect ability variant")
        end
    end
    checkRows(instance.quests, {}, instance.difficulties, modes, id .. " quests", function(quest)
        quests[quest.id] = true
        row.titles[quest.id] = true
        row.quests = row.quests + 1
        local detail, fact = details[quest.id], reference[quest.id]
        checkPoint(quest.map, id)
        trackPoint(row, quest.map)
        trackNote(row, quest.description)
        trackNote(row, quest.rewardText)
        trackNote(row, quest.requirementText)
        for _, objective in ipairs(detail and detail.objectives or {}) do trackNote(row, objective) end
        for _, reward in ipairs(quest.rewards or {}) do
            assert(validID(reward.id) and metadata[reward.id], id .. " quest reward")
            row.items[reward.id] = true
        end
        for _, reward in ipairs(fact and fact.items or {}) do
            assert(validID(reward.id) and validID(reward.count), id .. " reference reward")
            row.items[reward.id] = true
        end
        local function hasPin(actors)
            local found = false
            for _, actor in ipairs(actors or {}) do
                assert(validID(actor.id), id .. " actor")
                checkPoint(actor.map, id)
                trackPoint(row, actor.map)
                found = found or actor.map ~= nil
            end
            return found
        end
        local starts = hasPin(fact and fact.starts) or quest.map ~= nil
        local ends = hasPin(fact and fact.ends)
        row.startPins = row.startPins + (starts and 1 or 0)
        row.endPins = row.endPins + (ends and 1 or 0)
    end)
end

for name, group in pairs(counts) do
    local expected = name == "classic" and {19, 5} or {16, 9}
    assert(group.dungeon == expected[1] and group.raid == expected[2], "Catalogue size changed in " .. name)
end
for map in pairs(variants) do assert(byMap[map], "Unknown map in spell variants " .. map) end

if journal.QuestReference then
    local instances = {}
    for _, instance in ipairs(journal.Instances) do instances[instance.mapID] = instance end
    local gundrak = instances[604].entrances
    assert(#gundrak == 2 and gundrak[1].triggerID == 5206 and gundrak[2].triggerID == 5205)
    assert(gundrak[2].areaID == 496 and gundrak[2].x == 0.81422 and gundrak[2].y == 0.29084)
    local naxxramas = instances[533].entrances
    assert(#naxxramas == 4)
    for index, portal in ipairs(naxxramas) do
        assert(portal.triggerID == 5190 + index and portal.areaID == 488)
    end
    local moltenCore = instances[409].entrances
    assert(moltenCore[2].accessQuest == 7848 and moltenCore[2].precision == "approximate")
    assert(moltenCore[3].routeMapID == 230 and moltenCore[3].routeTriggerID == 2886)
    local blackwingLair = instances[469].entrances
    assert(blackwingLair[1].accessQuest == 7761 and blackwingLair[1].precision == "approximate")
    assert(blackwingLair[2].routeWingID == "upper" and blackwingLair[2].routeTriggerID == 3726)
end

local visited, visiting = {}, {}
local function checkChain(id)
    assert(validID(id), "Invalid prerequisite ID")
    assert(not visiting[id], "Quest prerequisite cycle at " .. id)
    if visited[id] then return end
    visiting[id] = true
    local eligibility = (journal.QuestEligibility or {})[id]
    local prerequisites = eligibility and eligibility.prerequisites
    if not eligibility then prerequisites = journal.QuestRequirements[id] end
    for _, parent in ipairs(prerequisites or {}) do checkChain(parent) end
    for _, branch in ipairs(eligibility and eligibility.previousAny or {}) do
        for _, parent in ipairs(branch.finished or {}) do checkChain(parent) end
        for _, parent in ipairs(branch.active or {}) do checkChain(parent) end
    end
    visiting[id], visited[id] = nil, true
end
for id in pairs(journal.QuestRequirements) do checkChain(id) end
for id in pairs(journal.QuestEligibility or {}) do checkChain(id) end

if not coverage then
    print(("Catalogue: %d maps and %d distinct instance quests validated."):format(countKeys(byMap), countKeys(quests)))
    return
end

-- Counts are shipped names and notes before native lookup or English fallback.
local function localizedCount(ids, names)
    local have, total = 0, 0
    for id in pairs(ids) do
        total = total + 1
        if names and names[id] then have = have + 1 end
    end
    return have, total
end
for _, locale in ipairs(journal.LocaleChoices) do
    local lang = locale.id
    local world = journal.PublishedWorldLocales[lang] or {}
    local itemNames, questNames = journal.PublishedItemLocales[lang], journal.PublishedQuestLocales[lang]
    local notes = journal.NarrativeLocales[lang]
    for map, row in pairs(coverageRows) do
        local current, total = world.instanceNames and world.instanceNames[map] and 1 or 0, 1
        local function add(ids, labels)
            local have, possible = localizedCount(ids, labels)
            current, total = current + have, total + possible
        end
        add(row.npcIDs, world.encounterNames and world.encounterNames[map])
        add(row.zones, world.zoneNames)
        add(row.items, itemNames)
        add(row.spells, world.spellNames)
        add(row.titles, questNames)
        local named = current
        for text in pairs(row.notes) do
            if lang == "frFR" or (notes and notes[text]) or (journal.CatalogueText and journal.CatalogueText[lang]
                and journal.CatalogueText[lang][text]) then current = current + 1 end
        end
        row.locales[#row.locales + 1] = ("%d/%d;%d/%d"):format(named, total, current - named, countKeys(row.notes))
    end
end
for _, instance in ipairs(journal.Instances) do
    local row = coverageRows[instance.mapID]
    print(table.concat({instance.expansion, instance.kind, instance.mapID, instance.id, instance.name,
        row.modes, row.encounters, row.skills, row.quests, row.loot, row.pins, row.approximate,
        row.startPins, row.endPins, row.noSkills, row.noLoot, unpack(row.locales)}, "\t"))
end
