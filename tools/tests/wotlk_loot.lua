-- Run from the repository root with lua5.1 tools/tests/wotlk_loot.lua.
DungeonCodex = {}
dofile("Database/WotLK_Dungeons.lua")
dofile("Database/WotLK_DungeonBosses.lua")
dofile("Database/WotLK_RaidBosses.lua")
dofile("Database/WotLK_Reference.lua")

local ref = DungeonCodex.WotLKReference
local modes = {}
local function includes(mask, index)
    return math.floor(mask / 2 ^ (index - 1)) % 2 == 1
end

local function inspect(rows, allowed, context)
    local seen = {}
    for _, row in ipairs(rows or {}) do
        local id, mask = row[1], row[2]
        assert(ref.items[id], context .. " missing item " .. id)
        assert(mask > 0 and mask % 1 == 0 and mask < 2 ^ #allowed, context .. " invalid mode mask")
        seen[id] = seen[id] or {}
        for index, mode in ipairs(allowed) do
            if includes(mask, index) then
                assert(not seen[id][mode], context .. " duplicate item in " .. mode .. " " .. id)
                seen[id][mode] = row
            end
        end
    end
    return seen
end

local loot = {}
for _, instance in ipairs(DungeonCodex.WotLKInstances) do
    local mapID = instance.mapID
    modes[mapID] = instance.difficulties
    local records = { ordinary = inspect(ref.instanceLoot[mapID], instance.difficulties, "Map " .. mapID) }
    for _, boss in ipairs(DungeonCodex.BossData[mapID]) do
        local npc = boss.npcIDs[1]
        local encounter = assert(ref.encounters[mapID][npc])
        records[npc] = inspect(encounter.loot, instance.difficulties, boss.name)
        if boss.difficulties then
            local enabled = {}
            for _, mode in ipairs(boss.difficulties) do enabled[mode] = true end
            for _, itemModes in pairs(records[npc]) do
                for mode in pairs(itemModes) do
                    assert(enabled[mode], boss.name .. " has loot in unsupported mode " .. mode)
                end
            end
        end
    end
    loot[mapID] = records
end

local function find(mapID, npc, mode, item)
    local drop = loot[mapID][npc][item]
    return drop and drop[mode]
end

local function note(record, mode)
    return type(record[3]) == "table" and record[3][mode] or record[3]
end

local finalDungeonBoss = {
    [574] = 23954, [576] = 26723, [601] = 29120, [619] = 29311,
    [600] = 26632, [608] = 31134, [604] = 29306, [599] = 27978,
    [602] = 28923, [578] = 27656, [575] = 26861, [595] = 26533,
    [650] = 35451, [632] = 36502, [658] = 36658, [668] = 36954,
}
for mapID, npc in pairs(finalDungeonBoss) do
    assert(find(mapID, npc, "h5", 43102), "Heroic end boss Frozen Orb missing on " .. mapID)
    assert(not find(mapID, npc, "n5", 43102), "Normal dungeon inherited Frozen Orb on " .. mapID)
end
assert(not find(619, 30258, "h5", 43102))
assert(find(574, 23954, "n5", 33330)[3] == "Objet de quête")
assert(find(576, 26731, "h5", 21524)[3] == "Voile d’hiver")
assert(find(574, 23953, "h5", 44731)[3] == "De l’amour dans l’air")
assert(find(574, "ordinary", "n5", 33470).sourceKind == "trash")
assert(not find(574, 23953, "n5", 33470))
assert(ref.encounters[578][27656].sourceKind == "chest")
for _, id in ipairs({ 36918, 36921, 36924, 36927, 36930, 36933, 43953, 52676 }) do
    local row = assert(find(578, 27656, "h5", id))
    assert(row[3]:find("Recherche de donjon aléatoire héroïque", 1, true))
    assert(not find(578, 27656, "n5", id))
end
assert(not find(616, 28859, "n10", 43953))
assert(not find(616, 28859, "n25", 43953))
assert(find(616, 28859, "n10", 43952) and find(616, 28859, "n25", 43952))
assert(find(616, 28859, "n10", 44650) and find(616, 28859, "n25", 44651))

assert(table.concat(modes[603], ",") == "n10,n25")
assert(find(603, 32845, "n10", 45650) and not find(603, 32845, "n25", 45650))
assert(find(603, 32845, "n25", 45632) and not find(603, 32845, "n10", 45632))
assert(find(603, 32845, "n25", 45457)[3] == "Coffre rare préservé")
assert(not find(603, 33113, "n25", 45086)[3] and not find(603, 33113, "n25", 45110)[3])
assert(find(603, 33113, "n25", 45132)[3] == "Avec quatre tours")
assert(note(find(603, 33113, "n10", 45087), "n10") == "Au moins deux tours")
assert(find(603, 32867, "n10", 45455)[3] == "Brise-acier vaincu en dernier")
assert(not find(603, 32867, "n25", 45455))
assert(find(603, 32867, "n25", 45857)[3] == "Molgeim ou Brise-acier vaincu en dernier")
assert(find(603, 32906, "n10", 45788)[3] == "Avec trois anciens · Objet de quête")
assert(not find(603, 32906, "n25", 45788))
assert(find(603, 32906, "n25", 45814) and find(603, 32906, "n10", 46110)[3] == "Alchimie 425 requise")
assert(find(603, 33432, "n25", 45816)[3] == "Autodestruction activée · Objet de quête")
assert(find(603, 33288, "n25", 45897)[3]:find("Rugissement assourdissant", 1, true))
assert(not find(603, 33288, "n10", 45897))
assert(find(649, 34564, "h10", 47242)[3].h10 == "Coffre de tribut")
assert(not find(649, 34797, "n10", 47556) and find(649, 34797, "h25", 47556))
assert(find(631, 36853, "n10", 51026) and not find(631, 36853, "n25", 51026))
assert(find(631, 36853, "h25", 51027) and not find(631, 36853, "h10", 51027))
for _, mode in ipairs({ "n25", "h25" }) do
    assert(find(631, 36597, mode, 51315)[3] == "Deuillelombre équipée · Objet de quête")
end
assert(not find(631, 36597, "n10", 51315) and not find(631, 36597, "h10", 51315))

print("Wrath dungeon and raid loot modes, hard modes, containers and ordinary sources passed.")
