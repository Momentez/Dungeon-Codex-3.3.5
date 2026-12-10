-- Run from the repository root with Lua 5.1.
assert(_VERSION == "Lua 5.1")
DungeonCodex = { Instances = {} }
for line in io.lines("DungeonCodex.toc") do
    if line:match("^Database[\\/].*%.lua%s*$") then
        dofile((line:gsub("\\", "/"):gsub("%s+$", "")))
    end
end

local counts, spire = { dungeon = 0, raid = 0 }, nil
local classic = {}
for _, instance in ipairs(DungeonCodex.Instances) do
    if instance.expansion == "classic" then
        counts[instance.kind] = counts[instance.kind] + 1
        classic[instance.mapID] = instance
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

local loot = {}
local encounters = 0
local function indexLoot(mapID, npcID, source, difficulty)
    local byItem = {}
    loot[mapID][npcID] = byItem
    for _, entry in ipairs(source.loot) do
        assert(not byItem[entry.id], "Duplicate Classic loot on the same source")
        assert(#entry.difficulties == 1 and entry.difficulties[1] == difficulty,
            "Classic loot must stay in the native difficulty")
        byItem[entry.id] = entry
    end
end

for mapID, instance in pairs(classic) do
    local difficulty = instance.kind == "dungeon" and "n5"
        or (mapID == 309 or mapID == 509) and "n20" or "n40"
    assert(#instance.difficulties == 1 and instance.difficulties[1] == difficulty)
    loot[mapID] = {}
    indexLoot(mapID, 0, instance, difficulty)
    for _, boss in ipairs(instance.bosses) do
        indexLoot(mapID, boss.npcIDs[1], boss, difficulty)
        encounters = encounters + 1
    end
end

assert(encounters == 276)
assert(loot[33][0][1318].sourceKind == "trash" and not loot[33][3872][1318])
assert(loot[90][7800][7742] and loot[90][7800][9299].faction == "Horde")
assert(loot[90][0][9153].sourceKind == "chest" and loot[90][0][9153].faction == "Horde")
assert(loot[189][23682][54516].sourceKind == "event" and loot[189][23682][37012].sourceKind == "event")
assert(loot[189][23682][49121] and not loot[189][23682][49121].sourceKind)
assert(loot[230][16059][22047], "Theldren retains the corpse's quest item alongside the chest")
assert(loot[230][0][22205].sourceKind == "chest")
assert(loot[329][16101][22301].sourceKind == "chest" and loot[329][16101][21984])
assert(loot[429][11501][18475].sourceKind == "chest" and not loot[429][14326][18475])
assert(loot[429][14326][18450] and loot[429][14323][18450])
assert(loot[429][14506][18754] and loot[429][14506][18757] and not loot[429][0][18754])
assert(loot[409][11982][17012].sourceKind == "skinning" and loot[409][11502][21110])
assert(not loot[409][11502][13000] and not loot[469][11583][13000])
assert(loot[469][0][18562].sourceKind == "trash")
assert(loot[509][0][20858].sourceKind == "trash" and not loot[509][15341][20858])
assert(loot[509][15340][22203].note == "Gisement minable après la victoire")
assert(loot[531][15263][21229] and loot[531][15263][21232] and not loot[531][15727][21232])
assert(loot[531][15275][21237] and not loot[531][15727][20727])

print(("Classic catalogue: %d encounters, native modes, loot sources and verified quest relations."):format(encounters))
