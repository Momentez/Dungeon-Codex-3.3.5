-- Charge les tables du manifeste avec Lua 5.1, sans interface ni client.
assert(_VERSION == "Lua 5.1", "Exécuter ce test avec Lua 5.1")

DungeonCodex = { Instances = {} }
for path in io.lines("DungeonCodex.toc") do
    if path:match("^Database[\\/]") then
        dofile((path:gsub("\\", "/")))
    end
end

local journal = DungeonCodex
local details, eligibility, reference = journal.QuestDetails, journal.QuestEligibility, journal.QuestReference
local actorKinds = { npc = true, object = true, item = true }
local inspectedActors = {}

local function inspectRoutes(actors, questID)
    local seen = {}
    for _, actor in ipairs(actors or {}) do
        assert(actorKinds[actor.kind] and actor.id > 0 and actor.name ~= "", questID)
        local identity = actor.kind .. ":" .. actor.id
        assert(not seen[identity], questID .. " · duplicate actor " .. identity)
        seen[identity] = true
        if not inspectedActors[actor] then
            for _, name in pairs(actor.names or {}) do assert(name ~= "", identity) end
            if actor.map then
                local point = actor.map
                assert(actor.kind ~= "item" and point.precision == "spawn" and point.areaID > 0, identity)
                assert(point.x >= 0 and point.x <= 1 and point.y >= 0 and point.y <= 1, identity)
                assert(not point.floor or point.floor > 0, identity)
            end
            inspectedActors[actor] = true
        end
    end
end

local completed, visiting = {}, {}
local function inspectPrerequisites(questID)
    if completed[questID] then return end
    assert(not visiting[questID], "Cycle in the prerequisites of quest " .. questID)
    local rules = assert(eligibility[questID], "Missing eligibility for quest " .. questID)
    assert(details[questID], "Missing details for quest " .. questID)
    visiting[questID] = true
    for _, prior in ipairs(rules.prerequisites or {}) do inspectPrerequisites(prior) end
    for _, branch in ipairs(rules.previousAny or {}) do
        assert(branch.finished[1], "Empty prerequisite branch on quest " .. questID)
        for _, prior in ipairs(branch.finished) do inspectPrerequisites(prior) end
    end
    for _, prior in ipairs(details[questID].prerequisites or {}) do
        assert(details[prior.id], "Missing displayed prerequisite " .. prior.id .. " for quest " .. questID)
    end
    visiting[questID], completed[questID] = nil, true
end

local records, associations = 0, 0
for questID, data in pairs(reference) do
    inspectPrerequisites(questID)
    inspectRoutes(data.starts, questID)
    inspectRoutes(data.ends, questID)
    local rewards = {}
    for _, reward in ipairs(data.items or {}) do
        assert(reward.id > 0 and reward.count > 0 and reward.name ~= "", questID)
        local key = reward.id .. ":" .. tostring(reward.choice)
        assert(not rewards[key], "Duplicate item reward " .. key .. " in quest " .. questID)
        rewards[key] = true
    end
    assert(not data.money or data.money > 0, questID)
    assert(not data.cost or data.cost > 0, questID)
    assert(not data.xpBase or (data.questLevel > 0 and data.xpBase > 0), questID)
    for _, reward in ipairs(data.reputation or {}) do
        assert(reward.faction > 0 and reward.amount ~= 0 and reward.name ~= "", questID)
    end
    records = records + 1
end
for id in pairs(details) do assert(reference[id], "Missing reference for quest " .. id) end
for id in pairs(eligibility) do assert(reference[id], "Missing reference for quest " .. id) end

local byMap = {}
for _, instance in ipairs(journal.Instances) do
    local quests = {}
    byMap[instance.mapID] = quests
    for _, quest in ipairs(instance.quests) do
        assert(not quests[quest.id], instance.name .. " · duplicate quest " .. quest.id)
        assert(reference[quest.id], instance.name .. " · missing quest " .. quest.id)
        assert(quest.level == eligibility[quest.id].minLevel, instance.name .. " · inconsistent level for " .. quest.id)
        quests[quest.id] = true
        associations = associations + 1
    end
end

assert(reference[373].starts[1].kind == "item" and reference[373].starts[1].id == 2874)
assert(reference[373].ends[1].id == 1646 and reference[373].money == 700)
assert(reference[5464].starts[1].kind == "object" and reference[5464].starts[1].id == 176631)
assert(reference[5464].ends[1].id == 11036 and reference[5464].reputation[1].amount == 350)
assert(byMap[229][5102] and byMap[229][7761] and reference[7761].ends[1].id == 179880)
assert(byMap[230][7604] and reference[7604].starts[1].kind == "item" and reference[7604].ends[1].id == 12944)
assert(byMap[555][10094] and reference[10094].ends[1].id == 182947)
assert(byMap[547][11691] and reference[11691].events[1] == 1 and eligibility[11691].unverified)
assert(byMap[574][13017] and reference[13017].ends[1].id == 30531 and eligibility[13017].repeatability == "seasonal")
assert(eligibility[13017].unverified and eligibility[14488].unverified)
assert(eligibility[13190].repeatability == "daily" and reference[13190].xpBase == 33100)
assert(eligibility[5522].previousAny[1].finished[1] == 4734 and eligibility[5522].previousAny[2].finished[1] == 4735)

print(("Quêtes · %d fiches, %d associations et fermeture de toutes les branches de prérequis."):format(records, associations))
