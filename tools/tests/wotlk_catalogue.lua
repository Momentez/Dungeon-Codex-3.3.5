-- Run from the repository root with lua5.1 tools/tests/wotlk_catalogue.lua.
DungeonCodex = {}
dofile("Database/WotLK_Dungeons.lua")
dofile("Database/WotLK_DungeonBosses.lua")
dofile("Database/WotLK_RaidBosses.lua")
dofile("Database/SpellModeVariants.lua")

local journal = DungeonCodex
local byMap, modeSpells = {}, {}
local count = { dungeon = 0, raid = 0 }
for _, instance in ipairs(journal.WotLKInstances) do
    local mapID = instance.mapID
    assert(not byMap[mapID], "Duplicate Wrath map " .. mapID)
    byMap[mapID] = instance
    count[instance.kind] = count[instance.kind] + 1
    if instance.kind == "dungeon" then
        local heroic = instance.levelsByDifficulty and instance.levelsByDifficulty.h5
        assert(heroic and heroic[1] == 80 and heroic[2] == 80, "Missing heroic level for " .. mapID)
    end
    local modes = {}
    for _, mode in ipairs(instance.difficulties) do modes[mode] = true end
    local abilities = {}
    for _, encounter in ipairs(journal.BossData[mapID]) do
        assert(#encounter.spells > 0, "No verified abilities for " .. encounter.name)
        local encounterModes = encounter.difficulties or instance.difficulties
        for _, mode in ipairs(encounterModes) do
            assert(modes[mode], "Unsupported encounter mode for " .. encounter.name)
        end
        for _, ability in ipairs(encounter.spells) do
            assert(type(ability.id) == "number" and ability.id > 0 and ability.id % 1 == 0)
            if not ability.difficulties then
                abilities[ability.id] = abilities[ability.id] or {}
                for _, mode in ipairs(encounterModes) do abilities[ability.id][mode] = true end
            end
        end
    end
    modeSpells[mapID] = abilities
end
assert(count.dungeon == 16 and count.raid == 9)

for mapID, mappedSpells in pairs(journal.SpellModeVariants) do
    assert(byMap[mapID], "Variant references an unknown map " .. mapID)
    for baseID, variants in pairs(mappedSpells) do
        local abilityModes = modeSpells[mapID][baseID]
        assert(abilityModes, "Variant references an absent or mode-specific ability " .. baseID)
        for mode, id in pairs(variants) do
            assert(abilityModes[mode], "Variant uses an unsupported map or encounter mode " .. mode)
            assert(type(id) == "number" and id > 0 and id % 1 == 0 and id ~= baseID)
        end
    end
end
local variants = journal.SpellModeVariants
assert(variants[574][42729].h5 == 59734 and not variants[574][42729].n5)
assert(variants[533][28783].n25 == 56090 and not variants[533][28783].n10)
assert(variants[631][70541].h25 == 73781 and variants[631][70541].n25 == 73779)
assert(variants[650][66043].h5 == 68311)

local function encounter(mapID, npcID)
    for _, boss in ipairs(journal.BossData[mapID]) do
        if boss.npcIDs[1] == npcID then return boss end
    end
    error("Missing Wrath encounter " .. npcID .. " on map " .. mapID)
end
assert(encounter(576, 26796).optional)
assert(encounter(600, 27483).optional)
assert(encounter(599, 27977).optional and encounter(599, 27975).optional)
assert(not encounter(599, 28070).optional and encounter(599, 28070).killSpellIDs[1] == 59046)
assert(encounter(668, 36954).killSpellIDs[1] == 72830)

local shadowTrap
for _, spell in ipairs(encounter(631, 36597).spells) do
    if spell.id == 73539 then shadowTrap = spell end
end
assert(shadowTrap and table.concat(shadowTrap.difficulties, ",") == "h10,h25")
print("Wrath catalogue, heroic levels, scripted credits and spell mode variants passed.")
