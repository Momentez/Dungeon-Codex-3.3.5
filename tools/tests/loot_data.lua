-- Run from the repository root with Lua 5.1.
local function noop() end

function CreateFrame()
    return { RegisterEvent = noop, SetScript = noop }
end

function GetLocale() return "enUS" end
function GetItemInfo() return nil end
bit = { bor = function() return 7 end }

for path in io.lines("DungeonCodex.toc") do
    local file = path:gsub("\\", "/")
    if file:match("^Database/") or file:match("^Locales/") or file == "Core.lua" or file == "UI/LootFilters.lua" then
        assert(loadfile(file))("DungeonCodex")
    end
end

local journal = DungeonCodex
local lootFilters = journal.LootFilters
local instances = {}
local total, restricted, conditional = 0, 0, 0
local sourceKinds = {chest = true, event = true, skinning = true, trash = true}
local function validate(source, supported)
    local modesByItem = {}
    for _, row in ipairs(source.loot) do
        total = total + 1
        assert(row.id > 0 and row.id == math.floor(row.id), "Invalid loot ID")
        assert(journal.ItemMetadata.items[row.id], "Missing metadata for loot item " .. row.id)
        assert(not row.sourceKind or sourceKinds[row.sourceKind], "Unknown loot source type")
        assert(not row.temporary or row.sourceKind == "event", "Temporary loot must be attached to a scripted source")
        assert(#row.difficulties > 0, "Loot row has no difficulty")
        local knownModes = modesByItem[row.id] or {}
        for _, difficulty in ipairs(row.difficulties) do
            assert(supported[difficulty], ("Item %d has an unsupported mode %s"):format(row.id, difficulty))
            assert(not knownModes[difficulty], ("Item %d is duplicated for mode %s"):format(row.id, difficulty))
            knownModes[difficulty] = true
        end
        modesByItem[row.id] = knownModes
        if row.faction then
            restricted = restricted + 1
            assert(row.faction == "Alliance" or row.faction == "Horde", "Invalid loot faction")
        end
        if row.rewardedQuestID then
            conditional = conditional + 1
            assert(journal.QuestDetails[row.rewardedQuestID], "Loot requirement refers to an unknown quest")
        end
        if row.controlZoneID then
            assert(row.id == 43228 and row.controlZoneID == 501, "Unexpected loot zone requirement")
        end
    end
end

for _, instance in ipairs(journal.Instances) do
    instances[instance.mapID] = instance
    local instanceModes = {}
    for _, difficulty in ipairs(instance.difficulties) do instanceModes[difficulty] = true end
    validate(instance, instanceModes)
    for _, boss in ipairs(instance.bosses) do
        local modes = {}
        for _, difficulty in ipairs(boss.difficulties or instance.difficulties) do modes[difficulty] = true end
        validate(boss, modes)
    end
end

local function findItem(mapID, npcID, itemID)
    local instance = assert(instances[mapID], "Unknown map " .. mapID)
    local loot = not npcID and instance.loot
    for _, boss in ipairs(instance.bosses) do
        if boss.npcIDs[1] == npcID then loot = boss.loot end
    end
    for _, item in ipairs(assert(loot, "Unknown loot source " .. tostring(npcID))) do
        if item.id == itemID then return item end
    end
end

local function itemAt(mapID, npcID, itemID)
    return assert(findItem(mapID, npcID, itemID),
        ("Item %d is missing from source %s on map %d"):format(itemID, tostring(npcID), mapID))
end

local function checkFactionPair(mapID, npcID, difficulty, allianceID, hordeID)
    local alliance = itemAt(mapID, npcID, allianceID)
    local horde = itemAt(mapID, npcID, hordeID)
    assert(alliance.faction == "Alliance" and horde.faction == "Horde")
    assert(lootFilters.MatchesSource(alliance, difficulty, "Alliance"))
    assert(lootFilters.MatchesSource(horde, difficulty, "Horde"))
    assert(not lootFilters.MatchesSource(alliance, difficulty, "Horde"))
    assert(not lootFilters.MatchesSource(horde, difficulty, "Alliance"))
end

for _, mapID in ipairs({ 632, 658, 668 }) do
    checkFactionPair(mapID, nil, "h5", 50379, 50380)
    assert(not lootFilters.MatchesSource(itemAt(mapID, nil, 50379), "n5", "Alliance"))
end
checkFactionPair(33, 36296, "n5", 50320, 49641)
checkFactionPair(469, 11583, "n40", 19003, 19002)
checkFactionPair(544, 17257, "n25", 32385, 32386)
checkFactionPair(249, 10184, "n10", 49644, 49643)
checkFactionPair(649, 34797, "n25", 46958, 47255)
checkFactionPair(624, 31125, "n10", 43959, 44083)
checkFactionPair(624, 35013, "n10", 47750, 47775)
assert(not lootFilters.MatchesSource(itemAt(624, 35013, 47750), "n25", "Alliance"))

local function checkMode(mapID, npcID, included, excluded, ids)
    for _, id in ipairs(ids) do
        local row = itemAt(mapID, npcID, id)
        assert(lootFilters.MatchesSource(row, included, "Alliance"), "Missing loot mode for " .. id)
        assert(not lootFilters.MatchesSource(row, excluded, "Alliance"), "Extra loot mode for " .. id)
    end
end

for _, npcID in ipairs({ 35119, 34928 }) do
    checkMode(650, npcID, "n5", "h5", { 47176, 47177, 47178, 47181, 47185, 47213 })
    checkMode(650, npcID, "h5", "n5", { 47494, 47495, 47496, 47497, 47498, 47500 })
    local shard = itemAt(650, npcID, 43228)
    assert(shard.controlZoneID == 501 and journal:GetLocalizedZoneName(501) == "Wintergrasp")
    assert(journal:MatchesDifficulty(shard, "n5") and journal:MatchesDifficulty(shard, "h5"))
end
for _, npcID in ipairs({ 35572, 35119, 34928, 35451 }) do
    checkMode(650, npcID, "h5", "n5", { 44990 })
end
checkMode(650, 35451, "h5", "n5", { 43102 })
checkMode(603, 32871, "n25", "n10", { 45570, 45587, 45594, 45599, 45607, 45609, 45610, 45611,
    45612, 45613, 45615, 45616, 45617, 45619, 45620, 45665 })
checkMode(631, 36948, "n10", "n25", { 50340, 50787, 50788, 50789, 50790, 50791, 50792, 50793,
    50794, 50795, 50796, 50797 })
for _, id in ipairs({ 37753, 37754, 37755, 37763, 37764, 37773, 37774, 37775, 37783, 37785,
        37795, 37796, 37802, 37803, 37811, 37817, 37819, 37820, 43876 }) do
    assert(not findItem(574, 24200, id), "World loot attributed to Skarvald and Dalronn: " .. id)
end

for _, npcID in ipairs({ 10503, 11261, 14861 }) do
    local blood = itemAt(289, npcID, 13523)
    assert(blood.rewardedQuestID == 5384 and journal:GetQuestName(5384) == "Kirtonos the Herald")
    assert(lootFilters.MatchesSource(blood, "n5", "Alliance"))
    assert(lootFilters.MatchesSource(blood, "n5", "Horde"))
    assert(lootFilters.Resolve(blood).texture == "Interface\\Icons\\inv_potion_24")
end
for _, id in ipairs({ 45523, 45893 }) do
    local info = lootFilters.Resolve({ id = id })
    assert(info.pending and info.quality == 4 and info.slot == "INVTYPE_HEAD")
    assert(info.texture == "Interface\\Icons\\inv_helmet_100")
end

function GetItemInfo(id)
    if id == 45523 then return "Garona's Guise", nil, 4, 226, nil, nil, nil, nil, "INVTYPE_HEAD", "CachedTexture" end
end
assert(lootFilters.Resolve({ id = 45523 }).texture == "CachedTexture")

print(("Loot data validated: %d rows, %d faction restrictions, %d rewarded-quest requirements."):format(total, restricted, conditional))
