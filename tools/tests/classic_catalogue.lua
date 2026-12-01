-- Run from the repository root with Lua 5.1.
assert(_VERSION == "Lua 5.1")
DungeonCodex = { Instances = {} }
for line in io.lines("DungeonCodex.toc") do
    if line:match("^Database[\\/].*%.lua%s*$") then
        dofile((line:gsub("\\", "/"):gsub("%s+$", "")))
    end
end

local counts, spire = { dungeon = 0, raid = 0 }, nil
for _, instance in ipairs(DungeonCodex.Instances) do
    if instance.expansion == "classic" then
        counts[instance.kind] = counts[instance.kind] + 1
    end
    if instance.mapID == 229 then
        assert(not spire, "The Blackrock Spire wings share map 229")
        spire = instance
    end
end
assert(counts.dungeon == 19 and counts.raid == 5)
assert(spire and spire.id == "lower-blackrock-spire", "Keep the saved instance key")
assert(spire.kind == "dungeon" and spire.maxPlayers == 10)
assert(#spire.difficulties == 1 and spire.difficulties[1] == "n5", "Both wings share a Normal difficulty")
assert(spire.levels[1] == 57 and spire.levels[2] == 63)
assert(spire.wings[1].id == "lower" and spire.wings[1].lfgID == 32)
assert(spire.wings[1].levels[1] == 57 and spire.wings[1].levels[2] == 58 and spire.wings[1].groupSize == 5)
assert(spire.wings[2].id == "upper" and spire.wings[2].lfgID == 44)
assert(spire.wings[2].levels[1] == 57 and spire.wings[2].levels[2] == 63 and spire.wings[2].maxPlayers == 10)

local bosses, wingCounts = {}, { lower = 0, upper = 0 }
for _, boss in ipairs(spire.bosses) do
    for _, npcID in ipairs(boss.npcIDs) do
        assert(not bosses[npcID], "A creature should resolve to exactly one encounter")
        bosses[npcID] = boss
    end
    wingCounts[boss.wingID] = wingCounts[boss.wingID] + 1
end
assert(wingCounts.lower == 16 and wingCounts.upper == 8)
for _, id in ipairs({ 9816, 10264, 10429, 10430, 10363, 10509, 10899, 16042 }) do
    local boss = bosses[id]
    assert(boss and boss.wingID == "upper" and #boss.spells > 0 and #boss.loot > 0, id)
end
local rend = bosses[10429]
assert(rend == bosses[10339] and rend.encounterType == "event")
assert(#rend.killNPCIDs == 2 and rend.killNPCIDs[1] == 10429 and rend.killNPCIDs[2] == 10339)
assert(bosses[10509].encounterType == "rare" and bosses[10509].optional)
assert(bosses[10899].encounterType == "rare" and bosses[10899].optional)
assert(bosses[16042].encounterType == "summoned" and bosses[16042].optional)

local function lootByID(source, id)
    for _, item in ipairs(source.loot) do
        if item.id == id then
            assert(#item.difficulties == 1 and item.difficulties[1] == "n5", id)
            return item
        end
    end
end
assert(lootByID(bosses[10430], 12731).note == "Obtenu par dépeçage")
assert(lootByID(bosses[10430], 12709))
assert(lootByID(rend, 12871).note == "Butin de Gyth")
assert(lootByID(rend, 12590))
assert(lootByID(bosses[10899], 12834) and not lootByID(spire, 12834))
assert(lootByID(bosses[10363], 12592))
assert(lootByID(bosses[16042], 22335))
assert(lootByID(spire, 12607) and lootByID(spire, 12352))

local quests = {}
for _, quest in ipairs(spire.quests) do
    assert(not quests[quest.id], "Duplicate quest row for Blackrock Spire")
    quests[quest.id] = quest
end
assert(quests[4974].faction == "Horde")
assert(quests[5102].faction == "Alliance" and quests[5102].prerequisites[1].id == 5089)
assert(quests[4735].prerequisites[1].id == 4734)
assert(quests[5047].map.approximate and quests[8996].map.approximate)
assert(quests[7761].map and not quests[7761].map.approximate)
assert(quests[8995].prerequisites[1].id == 8994 and quests[8996].prerequisites[1].id == 8995)
assert(not quests[6502], "The Alliance legacy link has no active quest starter in the pinned source")

print("Classic catalogue: 24 shared Blackrock Spire encounters, Normal, loot sources and verified quest relations.")
