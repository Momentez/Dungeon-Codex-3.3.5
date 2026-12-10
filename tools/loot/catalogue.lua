-- Export the loaded addon's instance and loot scopes for the offline reconciler.
DungeonCodex = { Instances = {} }
for path in io.lines("DungeonCodex.toc") do
    if path:match("^Database[\\/]") then
        dofile((path:gsub("\\", "/")))
    end
end

local function separated(separator, ...)
    local fields = {}
    for index = 1, select("#", ...) do
        fields[index] = tostring(select(index, ...) or ""):gsub("[\t\r\n]", " ")
    end
    return table.concat(fields, separator)
end

local function emit(...)
    print(separated("\t", ...))
end

local function loot(rows)
    for _, row in ipairs(rows) do
        emit("item", row.id, table.concat(row.difficulties, ","), row.faction, row.rewardedQuestID,
            row.controlZoneID, row.itemLevel, row.sourceKind, row.temporary and "true")
    end
end

for _, instance in ipairs(DungeonCodex.Instances) do
    emit("map", instance.mapID, instance.id, instance.expansion, instance.kind, instance.name,
        table.concat(instance.difficulties, ","))
    loot(instance.loot)
    for _, boss in ipairs(instance.bosses) do
        local aliases = {}
        for id in pairs(boss.npcAliases or {}) do aliases[#aliases + 1] = id end
        table.sort(aliases)
        emit("boss", boss.npcIDs[1], boss.name, table.concat(boss.npcIDs, ","), table.concat(aliases, ","),
            table.concat(boss.difficulties or instance.difficulties, ","), boss.wingID, boss.kind, boss.variantGroup,
            table.concat(boss.killSpellIDs or {}, ","), table.concat(boss.killSourceSpellIDs or {}, ","))
        loot(boss.loot)
    end
end
