-- Run from the repository root with Lua 5.1.
DungeonCodex = { Instances = {} }
for path in io.lines("DungeonCodex.toc") do
    local file = path:gsub("\\", "/")
    if file:match("^Database/.+%.lua$") then dofile(file) end
end

local maps = {}
for _, instance in ipairs(DungeonCodex.Instances) do maps[instance.mapID] = instance end

local function lookup(mapID, npcID, itemID)
    local instance = assert(maps[mapID])
    local source = instance
    if npcID then
        source = nil
        for _, boss in ipairs(instance.bosses) do
            if boss.npcIDs[1] == npcID then source = boss end
        end
    end
    for _, loot in ipairs(assert(source).loot) do
        if loot.id == itemID then return loot end
    end
end

local function verify(mapID, npcID, itemID, modes, kind)
    local entry = assert(lookup(mapID, npcID, itemID), "Missing loot item " .. itemID)
    assert(table.concat(entry.difficulties, ",") == modes, "Wrong mode for " .. itemID)
    if kind then assert(entry.sourceKind == kind, "Wrong source kind for " .. itemID) end
    return entry
end

local heroicPools = {
    {269, 17881, {28188, 28189, 28190, 28192, 28193, 28206}},
    {545, 17798, {27475, 27510, 27804, 27805, 27806, 27874}},
    {552, 20912, {28413, 28414, 28415, 28416, 28418, 28419}},
    {553, 17977, {28348, 28349, 28350, 28367, 28370, 28371}},
    {554, 19220, {27899, 28275, 28278, 28285, 28286, 28288}},
}
for _, pool in ipairs(heroicPools) do
    for _, id in ipairs(pool[3]) do verify(pool[1], pool[2], id, "n5,h5") end
end

for id = 28248, 28252 do
    assert(not lookup(554, 19219, id), "Guardian cache was still attributed to Capacitus")
    assert(verify(554, nil, id, "n5,h5", "chest").note == "Vaincre les deux gardiens")
end
verify(554, nil, 29434, "h5", "chest")
verify(554, 19219, 29434, "h5")
verify(554, 19218, 30436, "n5,h5")
verify(554, 19710, 30437, "n5,h5")
assert(not lookup(554, 19218, 30437) and not lookup(554, 19710, 30436))
assert(verify(554, 19220, 21910, "h5").note)

verify(543, 17537, 24044, "n5", "chest")
verify(543, 17537, 27452, "h5", "chest")
verify(547, 25740, 35720, "n5,h5", "chest")
for _, id in ipairs({ 49426, 53641, 54536, 54806 }) do verify(547, 25740, id, "n5", "event") end
verify(556, 18473, 27991, "n5,h5", "chest")
for _, npc in ipairs({ 24723, 24744, 24560, 24664 }) do verify(585, npc, 35275, "h5") end
for _, id in ipairs({ 35294, 35295, 35296, 35298 }) do
    assert(verify(585, 24664, id, "n5,h5").note)
end

verify(540, nil, 31716, "h5", "event")
assert(not lookup(540, 16808, 31716))
verify(545, nil, 24487, "n5,h5", "event")
verify(546, nil, 24246, "n5,h5")
verify(552, nil, 24488, "n5,h5", "event")
verify(555, nil, 24514, "n5,h5", "event")
verify(555, nil, 30809, "n5,h5")
verify(553, nil, 22903, "n5,h5")
verify(553, nil, 23884, "n5,h5")
assert(not lookup(553, 17976, 22903) and not lookup(553, 17976, 23884))

verify(532, 16816, 28745, "n10", "chest")
assert(verify(532, 28194, 38658, "n10", "event").note)
assert(verify(532, 28194, 39769, "n10", "event").note)
verify(568, nil, 33480, "n10", "chest")
assert(not lookup(568, nil, 33809), "Pre-Wrath timed bear was added to the 3.3.5a list")
assert(verify(580, 25166, 34189, "n25").note == "Sur la dernière jumelle vaincue")
verify(580, 25315, 34334, "n25")
verify(564, 22917, 32837, "n25")
verify(564, 22917, 32838, "n25")

for _, id in ipairs({ 30311, 30312, 30313, 30314, 30316, 30317, 30318 }) do
    local weapon = verify(550, 19622, id, "n25", "event")
    assert(weapon.temporary and weapon.itemLevel > 0)
    assert(not lookup(548, 21212, id), "Temporary weapon was listed under Lady Vashj")
    assert(not lookup(550, nil, id), "Temporary weapon was listed as ordinary instance loot")
end
assert(not lookup(550, 19622, 30315), "The unrelated Draenethyst crystal became a temporary weapon")
assert(not verify(550, 19622, 32458, "n25").temporary)
assert(not lookup(550, 19514, 32458), "Ashes of Al'ar were attributed to Al'ar")

print("TBC loot: heroic pools, chest routes, timed and seasonal conditions, temporary items and mounts passed.")
