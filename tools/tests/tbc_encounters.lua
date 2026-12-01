-- Run from the repository root with Lua 5.1.
DungeonCodex = {}
dofile("Database/TBC_Bosses.lua")
dofile("Database/TBC_RaidBosses.lua")
dofile("Database/Legacy_Reference.lua")
dofile("Database/Raid_Reference.lua")

local JD = DungeonCodex
local expected = {
    [269] = 3, [532] = 17, [534] = 5, [540] = 4, [542] = 3,
    [543] = 3, [544] = 1, [545] = 3, [546] = 4, [547] = 4,
    [548] = 6, [550] = 4, [552] = 4, [553] = 5, [554] = 5,
    [555] = 4, [556] = 3, [557] = 4, [558] = 2, [560] = 3,
    [564] = 9, [565] = 2, [568] = 6, [580] = 6, [585] = 4,
}
local indexed = {}
local encounterTypes = { event = true, rare = true, summoned = true }

local function checkModes(modes, available)
    if not modes then return end

    local seen = {}
    for _, mode in ipairs(modes) do
        assert(available[mode] and not seen[mode], "Unsupported or repeated mode " .. mode)
        seen[mode] = true
    end
    assert(next(seen), "Empty mode restriction")
end

local function checkCredit(targets, members)
    for _, target in ipairs(targets or {}) do
        assert(members[target], "Completion credit outside its encounter: " .. target)
    end
end

local maps, encounters, abilityRows, entranceCount = 0, 0, 0, 0
for _, reference in ipairs({ JD.LegacyReference, JD.RaidReference }) do
    for _, instance in ipairs(reference.instances) do
        if instance.expansion == "tbc" then
            local mapID = instance.mapID
            local group = assert(JD.BossData[mapID], "Missing TBC roster for " .. mapID)
            assert(not indexed[mapID] and #group == expected[mapID], "Unexpected TBC roster for " .. mapID)
            local byNPC = {}
            indexed[mapID] = byNPC
            local mode = (mapID == 532 or mapID == 568) and "n10" or "n25"
            if instance.kind == "dungeon" then
                assert(table.concat(instance.difficulties, ",") == "n5,h5")
                assert(instance.levelsByDifficulty.h5[1] == 70)
            else
                assert(instance.kind == "raid" and table.concat(instance.difficulties, ",") == mode)
            end
            assert(instance.levels[1] <= instance.levels[2])
            for _, entrance in ipairs(instance.entrances or { instance.entrance }) do
                assert(entrance.areaID > 0 and entrance.x >= 0 and entrance.x <= 1 and entrance.y >= 0 and entrance.y <= 1)
                entranceCount = entranceCount + 1
            end

            local available = {}
            for _, difficulty in ipairs(instance.difficulties) do available[difficulty] = true end
            for _, boss in ipairs(group) do
                assert(not boss.encounterType or encounterTypes[boss.encounterType])
                checkModes(boss.difficulties, available)
                local members, spells = {}, {}
                assert(boss.npcIDs[1] > 0 and #boss.spells > 0)
                for _, npcID in ipairs(boss.npcIDs) do
                    assert(npcID > 0 and not byNPC[npcID], "Duplicate NPC " .. npcID .. " on map " .. mapID)
                    byNPC[npcID] = { boss = boss, spells = spells }
                    members[npcID] = true
                end
                checkCredit(boss.killNPCIDs, members)
                for _, targets in pairs(boss.killNPCIDsByFaction or {}) do checkCredit(targets, members) end
                for _, ability in ipairs(boss.spells) do
                    assert(ability.id > 0 and not spells[ability.id], "Duplicate spell " .. ability.id .. " for " .. boss.npcIDs[1])
                    assert(ability.description and #ability.description > 0)
                    checkModes(ability.difficulties, available)
                    spells[ability.id] = ability
                    abilityRows = abilityRows + 1
                end
                encounters = encounters + 1
            end
            maps = maps + 1
        end
    end
end
assert(maps == 25 and encounters == 114 and entranceCount == 26)

local function verifySpell(map, npc, id, only)
    local ability = assert(indexed[map][npc].spells[id], "Expected spell " .. id .. " for NPC " .. npc)
    assert((ability.difficulties and table.concat(ability.difficulties, ",")) == only, "Wrong mode for " .. id)
end

verifySpell(269, 17879, 31472)
verifySpell(269, 17880, 31475)
verifySpell(554, 19220, 36992)
verifySpell(554, 19220, 36022)
verifySpell(554, 19220, 15453, "h5")
verifySpell(555, 18732, 38791, "h5")
verifySpell(555, 18708, 38797, "h5")
verifySpell(546, 17826, 39435)
local museles = indexed[546][17826].boss
assert(indexed[546][17827].boss == museles and museles.npcAliases[20165] == 17827)
assert(#museles.killNPCIDs == 1 and museles.killNPCIDs[1] == 17826)
assert(indexed[547][25740].boss.optional and indexed[547][25740].boss.encounterType == "event")
assert(indexed[556][23035].boss.optional and indexed[556][23035].boss.encounterType == "summoned")
assert(indexed[557][22930].boss.optional and indexed[557][22930].boss.encounterType == "summoned")

verifySpell(565, 19044, 36240)
verifySpell(565, 19044, 36297)
verifySpell(544, 17257, 44032)
verifySpell(548, 21212, 38145)
verifySpell(550, 19622, 36797)
verifySpell(564, 22917, 41917)
verifySpell(580, 25315, 45848)
verifySpell(534, 17968, 32057)
verifySpell(568, 23863, 43153)

local chess = indexed[532][16816]
verifySpell(532, 16816, 39345)
assert(not chess.spells[39339] and chess.boss.encounterType == "event")
assert(chess.boss.killNPCIDsByFaction.Alliance[1] == 21752 and chess.boss.killNPCIDsByFaction.Horde[1] == 21684)
for _, npc in ipairs({ 17521, 18168, 17534 }) do
    local boss = indexed[532][npc].boss
    assert(boss.variantGroup == "karazhan-opera" and boss.encounterType == "event" and not boss.optional)
end
for _, npc in ipairs({ 16179, 16180, 16181 }) do
    local boss = indexed[532][npc].boss
    assert(boss.variantGroup == "karazhan-basement" and boss.encounterType == "rare" and boss.optional)
end
assert(indexed[532][17225].boss.optional and indexed[532][17225].boss.encounterType == "summoned")
assert(not indexed[548][21217].boss.optional and indexed[548][21217].boss.encounterType == "summoned")
assert(indexed[532][28194].boss.optional and indexed[532][28194].boss.encounterType == "event")

print(("TBC encounters: %d maps, %d encounters, %d spell rows, %d entrances."):format(maps, encounters, abilityRows, entranceCount))
